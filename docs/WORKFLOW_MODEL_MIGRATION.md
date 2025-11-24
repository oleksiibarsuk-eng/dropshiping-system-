# Миграция Workflows на Оптимизированные Модели

## Обзор

Этот документ описывает, как мигрировать существующие n8n workflows на использование оптимизированных AI моделей согласно стратегии из [AI_MODELS_OPTIMIZATION.md](AI_MODELS_OPTIMIZATION.md).

## 🎯 Приоритеты выбора моделей

1. **Локальные модели (Ollama)** - $0.0 (100% экономия)
2. **DeepSeek** - $0.00014-0.00055/1K (самые дешевые облачные)
3. **GPT-4o-mini / Claude Haiku** - $0.00015-0.00025/1K (дешевые облачные)
4. **GPT-4o / Claude Sonnet** - $0.0025-0.003/1K (средние)
5. **GPT-5.1 / Claude Opus** - $0.005-0.015/1K (премиум)

## 📋 Миграция по типам задач

### 1. Простые задачи (планирование, генерация текста)

**Текущая модель**: `gpt-4-turbo-preview` или `gpt-4o-mini`

**Рекомендуемая миграция**:

#### Вариант A: Локальные модели (бесплатно)
```json
{
  "url": "http://localhost:11434/api/generate",
  "method": "POST",
  "body": {
    "model": "llama3.1",
    "prompt": "Your prompt here",
    "stream": false
  }
}
```

#### Вариант B: DeepSeek Chat V3 (дешевле чем GPT-4o-mini)
```json
{
  "url": "https://api.deepseek.com/v1/chat/completions",
  "headers": {
    "Authorization": "Bearer YOUR_DEEPSEEK_API_KEY"
  },
  "body": {
    "model": "deepseek-chat",
    "messages": [{"role": "user", "content": "Your prompt"}]
  }
}
```

#### Вариант C: Через Supabase Edge Function (автоматический выбор)
```json
{
  "url": "YOUR_SUPABASE_URL/functions/v1/ai-router",
  "body": {
    "task_type": "simple_analysis",
    "prompt": "Your prompt",
    "model_preference": "deepseek-chat-v3"
  }
}
```

### 2. Генерация и оптимизация кода

**Текущая модель**: `gpt-4-turbo-preview` или `gpt-4o`

**Рекомендуемая миграция**:

#### Вариант A: DeepSeek Coder V3 (в 18 раз дешевле GPT-4o)
```json
{
  "url": "https://api.deepseek.com/v1/chat/completions",
  "headers": {
    "Authorization": "Bearer YOUR_DEEPSEEK_API_KEY"
  },
  "body": {
    "model": "deepseek-coder",
    "messages": [{"role": "user", "content": "Your code prompt"}],
    "temperature": 0.2,
    "max_tokens": 4000
  }
}
```

#### Вариант B: Локальные модели (Ollama)
```json
{
  "url": "http://localhost:11434/api/generate",
  "body": {
    "model": "codellama",
    "prompt": "Your code prompt",
    "options": {
      "temperature": 0.2,
      "num_predict": 4000
    }
  }
}
```

#### Вариант C: GPT-5.1 (для архитектурных изменений)
```json
{
  "url": "https://openrouter.ai/api/v1/chat/completions",
  "headers": {
    "Authorization": "Bearer YOUR_OPENROUTER_API_KEY"
  },
  "body": {
    "model": "openai/gpt-5.1",
    "messages": [{"role": "user", "content": "Your prompt"}],
    "temperature": 0.2
  }
}
```

### 3. Сложные рассуждения и анализ

**Текущая модель**: `gpt-4-turbo-preview`

**Рекомендуемая миграция**:

#### Вариант A: DeepSeek Reasoner V1
```json
{
  "url": "https://api.deepseek.com/v1/chat/completions",
  "body": {
    "model": "deepseek-reasoner",
    "messages": [{"role": "user", "content": "Your prompt"}]
  }
}
```

#### Вариант B: Claude Opus 4.1 (для глубокого ревью)
```json
{
  "url": "https://api.anthropic.com/v1/messages",
  "headers": {
    "x-api-key": "YOUR_ANTHROPIC_API_KEY",
    "anthropic-version": "2023-06-01"
  },
  "body": {
    "model": "claude-3-opus-20240229",
    "messages": [{"role": "user", "content": "Your prompt"}]
  }
}
```

## 🔄 Примеры миграции

### Пример 1: Product Sourcing Workflow

**До**:
```json
{
  "model": "gpt-4-turbo-preview",
  "options": {
    "temperature": 0.7,
    "maxTokens": 2000
  }
}
```

**После (вариант 1 - локально)**:
```json
{
  "url": "http://localhost:11434/api/generate",
  "body": {
    "model": "llama3.1",
    "prompt": "{{ $json.prompt }}",
    "options": {
      "temperature": 0.7,
      "num_predict": 2000
    }
  }
}
```

**После (вариант 2 - DeepSeek)**:
```json
{
  "url": "https://api.deepseek.com/v1/chat/completions",
  "headers": {
    "Authorization": "Bearer {{ $env.DEEPSEEK_API_KEY }}"
  },
  "body": {
    "model": "deepseek-chat",
    "messages": [{"role": "user", "content": "{{ $json.prompt }}"}],
    "temperature": 0.7,
    "max_tokens": 2000
  }
}
```

### Пример 2: Code Optimizer Workflow

**До**:
```json
{
  "model": "gpt-4-turbo-preview",
  "options": {
    "temperature": 0.2,
    "maxTokens": 4000
  }
}
```

**После (DeepSeek Coder V3)**:
```json
{
  "url": "https://api.deepseek.com/v1/chat/completions",
  "headers": {
    "Authorization": "Bearer {{ $env.DEEPSEEK_API_KEY }}"
  },
  "body": {
    "model": "deepseek-coder",
    "messages": [{"role": "user", "content": "{{ $json.prompt }}"}],
    "temperature": 0.2,
    "max_tokens": 4000
  }
}
```

**Экономия**: ~98.6% (с $0.01 до $0.00014 за 1K токенов)

## 🛠️ Использование Supabase Edge Function

Для автоматической маршрутизации и кэширования используйте Supabase Edge Function:

```json
{
  "url": "{{ $env.SUPABASE_URL }}/functions/v1/ai-router",
  "headers": {
    "Authorization": "Bearer {{ $env.SUPABASE_SERVICE_ROLE_KEY }}",
    "Content-Type": "application/json"
  },
  "body": {
    "task_type": "code_optimization",
    "prompt": "Your prompt here",
    "model_preference": "deepseek-coder-v3",
    "use_cache": true,
    "temperature": 0.2,
    "max_tokens": 4000
  }
}
```

**Преимущества**:
- ✅ Автоматический выбор оптимальной модели
- ✅ Кэширование результатов
- ✅ Fallback механизм
- ✅ Логирование использования

## 📊 Сравнение стоимости

| Задача | Старая модель | Новая модель | Экономия |
|--------|---------------|--------------|----------|
| Product Sourcing (50 товаров) | GPT-4 Turbo ($3-5) | DeepSeek Chat ($0.9-1.5) | ~70% |
| Code Optimization | GPT-4 Turbo ($0.5-1) | DeepSeek Coder ($0.025-0.05) | ~95% |
| Code Optimization (локально) | GPT-4 Turbo ($0.5-1) | Ollama Codellama ($0) | 100% |
| Complex Reasoning | GPT-4 Turbo ($1-2) | DeepSeek Reasoner ($0.1-0.2) | ~90% |

## ✅ Чек-лист миграции

- [ ] Определён тип задачи
- [ ] Выбрана оптимальная модель (локальная → DeepSeek → дешевая облачная → премиум)
- [ ] Обновлён workflow JSON
- [ ] Настроены параметры (temperature, maxTokens)
- [ ] Добавлены API ключи в n8n Credentials
- [ ] Протестирован workflow
- [ ] Проверено качество результатов
- [ ] Измерена экономия
- [ ] Обновлена документация

## 🔗 См. также

- [AI_MODELS_OPTIMIZATION.md](AI_MODELS_OPTIMIZATION.md) - Стратегия оптимизации моделей
- [config/ai-models-config.json](../config/ai-models-config.json) - Конфигурация моделей
- [n8n-workflows/ai-model-router-example.json](../n8n-workflows/ai-model-router-example.json) - Пример workflow с маршрутизацией

---

**Версия**: 1.0.0  
**Обновлено**: 2025-01-27

