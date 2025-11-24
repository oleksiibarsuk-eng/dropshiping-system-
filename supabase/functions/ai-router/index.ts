// Supabase Edge Function для маршрутизации AI запросов
// Оптимизирует использование моделей и кэширует результаты

import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

interface ModelRequest {
  task_type: string
  prompt: string
  model_preference?: string
  use_cache?: boolean
  temperature?: number
  max_tokens?: number
}

interface ModelResponse {
  model_used: string
  response: string
  tokens_used?: number
  cost?: number
  cached?: boolean
}

// Конфигурация моделей
const MODELS = {
  // Локальные модели (приоритет 1)
  local: {
    'codellama': { endpoint: 'http://localhost:11434/api/generate', cost: 0 },
    'deepseek-coder': { endpoint: 'http://localhost:11434/api/generate', cost: 0 },
    'llama3.1': { endpoint: 'http://localhost:11434/api/generate', cost: 0 },
  },
  // Дешевые облачные (приоритет 2)
  cheap: {
    'deepseek-coder-v3': { provider: 'deepseek', cost: 0.00014 },
    'deepseek-chat-v3': { provider: 'deepseek', cost: 0.00014 },
    'gpt-4o-mini': { provider: 'openai', cost: 0.00015 },
    'claude-haiku-3.5': { provider: 'anthropic', cost: 0.00025 },
  },
  // Дорогие качественные (приоритет 3)
  premium: {
    'gpt-5.1': { provider: 'openrouter', cost: 0.005 },
    'claude-opus-4.1': { provider: 'anthropic', cost: 0.015 },
  }
}

// Определение типа задачи и выбор модели
function selectModel(taskType: string, modelPreference?: string): { model: string, category: string } {
  // Если указана предпочтительная модель
  if (modelPreference) {
    for (const [category, models] of Object.entries(MODELS)) {
      if (models[modelPreference]) {
        return { model: modelPreference, category }
      }
    }
  }

  // ⭐ Автоматический выбор на основе типа задачи
  // Приоритет: Локальные модели (Ollama) → DeepSeek → Premium модели
  const taskModelMap: Record<string, { model: string, category: string }> = {
    'code_generation': { model: 'codellama', category: 'local' },
    'code_review': { model: 'claude-opus-4.1', category: 'premium' },
    'code_optimization': { model: 'codellama', category: 'local' }, // Ollama first, fallback to deepseek-coder-v3
    'text_generation': { model: 'llama3.1', category: 'local' },
    'simple_analysis': { model: 'llama3.1', category: 'local' }, // Ollama first, fallback to deepseek-chat-v3
    'complex_analysis': { model: 'deepseek-reasoner-v1', category: 'cheap' },
    'complex_reasoning': { model: 'deepseek-reasoner-v1', category: 'cheap' },
    'architecture': { model: 'gpt-5.1', category: 'premium' }, // Only for critical architecture changes
  }

  return taskModelMap[taskType] || { model: 'gpt-4o-mini', category: 'cheap' }
}

// Вызов локальной модели Ollama
async function callOllama(model: string, prompt: string, temperature = 0.7, maxTokens = 2000): Promise<string> {
  const response = await fetch('http://localhost:11434/api/generate', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      model,
      prompt,
      stream: false,
      options: {
        temperature,
        num_predict: maxTokens,
      }
    })
  })

  if (!response.ok) {
    throw new Error(`Ollama error: ${response.statusText}`)
  }

  const data = await response.json()
  return data.response
}

// Вызов OpenAI модели
async function callOpenAI(model: string, prompt: string, temperature = 0.7, maxTokens = 2000): Promise<string> {
  const apiKey = Deno.env.get('OPENAI_API_KEY')
  if (!apiKey) throw new Error('OPENAI_API_KEY not set')

  const response = await fetch('https://api.openai.com/v1/chat/completions', {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${apiKey}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      model,
      messages: [{ role: 'user', content: prompt }],
      temperature,
      max_tokens: maxTokens,
    })
  })

  if (!response.ok) {
    const error = await response.text()
    throw new Error(`OpenAI error: ${error}`)
  }

  const data = await response.json()
  return data.choices[0].message.content
}

// Вызов Anthropic Claude
async function callAnthropic(model: string, prompt: string, temperature = 0.7, maxTokens = 2000): Promise<string> {
  const apiKey = Deno.env.get('ANTHROPIC_API_KEY')
  if (!apiKey) throw new Error('ANTHROPIC_API_KEY not set')

  const modelMap: Record<string, string> = {
    'claude-opus-4.1': 'claude-3-opus-20240229',
    'claude-sonnet-4': 'claude-3-5-sonnet-20241022',
    'claude-haiku-3.5': 'claude-3-5-haiku-20241022',
  }

  const anthropicModel = modelMap[model] || 'claude-3-5-haiku-20241022'

  const response = await fetch('https://api.anthropic.com/v1/messages', {
    method: 'POST',
    headers: {
      'x-api-key': apiKey,
      'anthropic-version': '2023-06-01',
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      model: anthropicModel,
      max_tokens: maxTokens,
      temperature,
      messages: [{ role: 'user', content: prompt }],
    })
  })

  if (!response.ok) {
    const error = await response.text()
    throw new Error(`Anthropic error: ${error}`)
  }

  const data = await response.json()
  return data.content[0].text
}

// Вызов DeepSeek API
async function callDeepSeek(model: string, prompt: string, temperature = 0.7, maxTokens = 2000): Promise<string> {
  const apiKey = Deno.env.get('DEEPSEEK_API_KEY')
  if (!apiKey) throw new Error('DEEPSEEK_API_KEY not set')

  const modelMap: Record<string, string> = {
    'deepseek-coder-v3': 'deepseek-coder',
    'deepseek-chat-v3': 'deepseek-chat',
    'deepseek-reasoner-v1': 'deepseek-reasoner',
  }

  const deepseekModel = modelMap[model] || 'deepseek-chat'

  const response = await fetch('https://api.deepseek.com/v1/chat/completions', {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${apiKey}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      model: deepseekModel,
      messages: [{ role: 'user', content: prompt }],
      temperature,
      max_tokens: maxTokens,
    })
  })

  if (!response.ok) {
    const error = await response.text()
    throw new Error(`DeepSeek error: ${error}`)
  }

  const data = await response.json()
  return data.choices[0].message.content
}

// Вызов OpenRouter (для GPT-5.1)
async function callOpenRouter(model: string, prompt: string, temperature = 0.7, maxTokens = 2000): Promise<string> {
  const apiKey = Deno.env.get('OPENROUTER_API_KEY')
  if (!apiKey) throw new Error('OPENROUTER_API_KEY not set')

  const response = await fetch('https://openrouter.ai/api/v1/chat/completions', {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${apiKey}`,
      'HTTP-Referer': Deno.env.get('OPENROUTER_REFERRER') || 'https://github.com',
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      model: 'openai/gpt-5.1',
      messages: [{ role: 'user', content: prompt }],
      temperature,
      max_tokens: maxTokens,
    })
  })

  if (!response.ok) {
    const error = await response.text()
    throw new Error(`OpenRouter error: ${error}`)
  }

  const data = await response.json()
  return data.choices[0].message.content
}

// Кэширование результатов
async function getCachedResponse(supabase: any, promptHash: string): Promise<string | null> {
  const { data } = await supabase
    .from('ai_cache')
    .select('response')
    .eq('prompt_hash', promptHash)
    .single()

  return data?.response || null
}

async function cacheResponse(supabase: any, promptHash: string, response: string, model: string) {
  await supabase
    .from('ai_cache')
    .insert({
      prompt_hash: promptHash,
      response,
      model_used: model,
      created_at: new Date().toISOString(),
    })
}

serve(async (req) => {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const request: ModelRequest = await req.json()
    const { task_type, prompt, model_preference, use_cache = true, temperature = 0.7, max_tokens = 2000 } = request

    // Инициализация Supabase клиента
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!
    const supabaseKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
    const supabase = createClient(supabaseUrl, supabaseKey)

    // Проверка кэша
    if (use_cache) {
      const promptHash = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(prompt))
        .then(hash => Array.from(new Uint8Array(hash)).map(b => b.toString(16).padStart(2, '0')).join(''))
      
      const cached = await getCachedResponse(supabase, promptHash)
      if (cached) {
        return new Response(
          JSON.stringify({ response: cached, cached: true, model_used: 'cache' } as ModelResponse),
          { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }
    }

    // Выбор модели
    const { model, category } = selectModel(task_type, model_preference)
    const modelConfig = MODELS[category][model]

    let response: string
    let tokensUsed = 0
    let cost = 0

    try {
      // ⭐ Приоритет 1: Попытка использовать локальную модель (Ollama) - бесплатно
      if (category === 'local') {
        try {
          response = await callOllama(model, prompt, temperature, max_tokens)
          cost = 0
        } catch (ollamaError) {
          // Fallback to DeepSeek if Ollama unavailable
          console.log(`Ollama unavailable, falling back to DeepSeek: ${ollamaError.message}`)
          if (taskType.includes('code')) {
            model = 'deepseek-coder-v3'
            category = 'cheap'
          } else {
            model = 'deepseek-chat-v3'
            category = 'cheap'
          }
          const modelConfig = MODELS[category][model]
          response = await callDeepSeek(model, prompt, temperature, max_tokens)
          tokensUsed = Math.ceil(prompt.length / 4) + Math.ceil(response.length / 4)
          cost = (tokensUsed / 1000) * modelConfig.cost
        }
      } else if (modelConfig.provider === 'openai') {
        response = await callOpenAI(model, prompt, temperature, max_tokens)
        tokensUsed = Math.ceil(prompt.length / 4) + Math.ceil(response.length / 4)
        cost = (tokensUsed / 1000) * modelConfig.cost
      } else if (modelConfig.provider === 'anthropic') {
        response = await callAnthropic(model, prompt, temperature, max_tokens)
        tokensUsed = Math.ceil(prompt.length / 4) + Math.ceil(response.length / 4)
        cost = (tokensUsed / 1000) * modelConfig.cost
      } else if (modelConfig.provider === 'deepseek') {
        response = await callDeepSeek(model, prompt, temperature, max_tokens)
        tokensUsed = Math.ceil(prompt.length / 4) + Math.ceil(response.length / 4)
        cost = (tokensUsed / 1000) * modelConfig.cost
      } else if (modelConfig.provider === 'openrouter') {
        response = await callOpenRouter(model, prompt, temperature, max_tokens)
        tokensUsed = Math.ceil(prompt.length / 4) + Math.ceil(response.length / 4)
        cost = (tokensUsed / 1000) * modelConfig.cost
      } else {
        throw new Error(`Unknown provider for model ${model}`)
      }

      // Кэширование результата
      if (use_cache) {
        const promptHash = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(prompt))
          .then(hash => Array.from(new Uint8Array(hash)).map(b => b.toString(16).padStart(2, '0')).join(''))
        await cacheResponse(supabase, promptHash, response, model)
      }

      const result: ModelResponse = {
        model_used: model,
        response,
        tokens_used: tokensUsed,
        cost,
        cached: false,
      }

      return new Response(
        JSON.stringify(result),
        { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    } catch (error) {
      // Fallback на более дешевую модель при ошибке
      if (category !== 'cheap') {
        console.error(`Error with ${model}, trying fallback:`, error)
        const fallbackModel = 'gpt-4o-mini'
        response = await callOpenAI(fallbackModel, prompt, temperature, max_tokens)
        tokensUsed = Math.ceil(prompt.length / 4) + Math.ceil(response.length / 4)
        cost = (tokensUsed / 1000) * 0.00015

        return new Response(
          JSON.stringify({
            model_used: fallbackModel,
            response,
            tokens_used: tokensUsed,
            cost,
            cached: false,
            fallback: true,
          } as ModelResponse),
          { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }
      throw error
    }
  } catch (error) {
    return new Response(
      JSON.stringify({ error: error.message }),
      { 
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' } 
      }
    )
  }
})

