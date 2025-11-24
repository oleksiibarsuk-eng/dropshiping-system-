# AI Router - Supabase Edge Function

## Описание

Edge Function для автоматической маршрутизации AI запросов с оптимизацией стоимости и производительности.

## Приоритет выбора моделей

1. **Локальные модели (Ollama)** - бесплатно, отличное качество
   - `codellama` - для генерации и оптимизации кода
   - `deepseek-coder` - альтернатива для кода
   - `llama3.1` - для общего текста и анализа
   - `mistral` - для текста и анализа

2. **DeepSeek (облако)** - очень дешево ($0.00014-0.00055/1K)
   - `deepseek-coder-v3` - для кода
   - `deepseek-chat-v3` - для текста
   - `deepseek-reasoner-v1` - для сложных рассуждений

3. **Premium модели** - только для критичных задач
   - `gpt-5.1` - для архитектурных изменений
   - `claude-opus-4.1` - для глубокого ревью кода

## Развертывание

### 1. Установка Supabase CLI

```bash
# macOS
brew install supabase/tap/supabase

# или через npm
npm install -g supabase
```

### 2. Логин в Supabase

```bash
supabase login
```

### 3. Инициализация проекта (если еще не инициализирован)

```bash
supabase init
```

### 4. Связывание с проектом

```bash
supabase link --project-ref your-project-ref
```

### 5. Установка переменных окружения

Установите переменные окружения в Supabase Dashboard:
- Settings → Edge Functions → Secrets

Или через CLI:

```bash
supabase secrets set OPENAI_API_KEY=your-key
supabase secrets set ANTHROPIC_API_KEY=your-key
supabase secrets set DEEPSEEK_API_KEY=your-key
supabase secrets set OPENROUTER_API_KEY=your-key
supabase secrets set SUPABASE_URL=your-url
supabase secrets set SUPABASE_SERVICE_ROLE_KEY=your-key
```

### 6. Развертывание функции

```bash
supabase functions deploy ai-router
```

### 7. Проверка развертывания

```bash
supabase functions list
```

## Использование

### Пример запроса

```typescript
const response = await fetch('https://your-project.supabase.co/functions/v1/ai-router', {
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${supabaseServiceRoleKey}`,
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    task_type: 'code_optimization',
    prompt: 'Your prompt here',
    model_preference: null, // null = автоматический выбор
    use_cache: true,
    temperature: 0.2,
    max_tokens: 4000
  })
})

const data = await response.json()
// {
//   model_used: "codellama",
//   response: "...",
//   tokens_used: 1500,
//   cost: 0,
//   cached: false
// }
```

### Типы задач

- `code_generation` - генерация кода
- `code_optimization` - оптимизация кода
- `code_review` - ревью кода
- `text_generation` - генерация текста
- `simple_analysis` - простой анализ
- `complex_analysis` - сложный анализ
- `complex_reasoning` - сложные рассуждения
- `architecture` - архитектурные изменения

## Локальная разработка

### Запуск локально

```bash
supabase functions serve ai-router
```

### Тестирование локально

```bash
curl -X POST http://localhost:54321/functions/v1/ai-router \
  -H "Authorization: Bearer YOUR_ANON_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "code_optimization",
    "prompt": "Optimize this code: function test() { return 1; }",
    "use_cache": true
  }'
```

## Мониторинг

### Просмотр логов

```bash
supabase functions logs ai-router
```

### Просмотр метрик в Supabase

Используйте view `ai_usage_daily_summary` и `ai_model_cost_comparison`:

```sql
-- Ежедневная сводка
SELECT * FROM ai_usage_daily_summary
WHERE date >= CURRENT_DATE - INTERVAL '7 days';

-- Сравнение моделей
SELECT * FROM ai_model_cost_comparison;
```

## Troubleshooting

### Ollama недоступна

Если Ollama недоступна, функция автоматически переключится на DeepSeek.

### Ошибки API

Проверьте:
1. Правильность API ключей в secrets
2. Наличие средств на балансе провайдеров
3. Rate limits провайдеров

### Кэш не работает

Убедитесь что:
1. Таблица `ai_cache` создана в Supabase
2. RLS политики настроены правильно
3. Service role key имеет доступ

## См. также

- [AI_MODELS_OPTIMIZATION.md](../../docs/AI_MODELS_OPTIMIZATION.md)
- [CHECK_REPORT.md](../../docs/CHECK_REPORT.md)

