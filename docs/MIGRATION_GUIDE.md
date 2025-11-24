# Руководство по миграции на оптимизированные AI модели

## Обзор

Это руководство поможет вам мигрировать существующие workflows на оптимизированные AI модели согласно стратегии из [AI_MODELS_OPTIMIZATION.md](AI_MODELS_OPTIMIZATION.md).

## 🎯 Цели миграции

- **Экономия**: 60-100% на стоимости AI запросов
- **Производительность**: Быстрее ответы от оптимизированных моделей
- **Гибкость**: Автоматический выбор модели на основе задачи

## 📋 Чек-лист миграции

### Шаг 1: Анализ текущих workflows

- [ ] Определить все workflows, использующие AI модели
- [ ] Записать текущие модели и их использование
- [ ] Измерить текущие затраты (если возможно)
- [ ] Определить тип каждой задачи (простая/сложная)

### Шаг 2: Выбор оптимальных моделей

Используйте таблицу из [AI_MODELS_OPTIMIZATION.md](AI_MODELS_OPTIMIZATION.md):

| Тип задачи | Рекомендуемая модель | Альтернатива | Экономия |
|------------|---------------------|--------------|----------|
| Планирование, генерация текста | DeepSeek Chat V3 | gpt-4o-mini | ~93% |
| Генерация кода | DeepSeek Coder V3 | Ollama Codellama | ~98.6% |
| Оптимизация кода | DeepSeek Coder V3 | gpt-4o | ~95% |
| Сложные рассуждения | DeepSeek Reasoner V1 | gpt-5.1 | ~89% |
| Ревью кода | Claude Opus 4.1 | Claude Sonnet 4 | - |
| Архитектура | gpt-5.1 | gpt-4o | ~50% |

### Шаг 3: Обновление workflows

#### Вариант A: Прямое использование моделей в n8n

**Для простых задач (DeepSeek Chat V3):**

```json
{
  "parameters": {
    "url": "https://api.deepseek.com/v1/chat/completions",
    "authentication": "genericCredentialType",
    "genericAuthType": "httpHeaderAuth",
    "sendHeaders": true,
    "headerParameters": {
      "parameters": [
        {
          "name": "Authorization",
          "value": "Bearer {{ $env.DEEPSEEK_API_KEY }}"
        }
      ]
    },
    "sendBody": true,
    "specifyBody": "json",
    "jsonBody": "={\n  \"model\": \"deepseek-chat\",\n  \"messages\": [\n    {\n      \"role\": \"user\",\n      \"content\": \"{{ $json.prompt }}\"\n    }\n  ],\n  \"temperature\": 0.7,\n  \"max_tokens\": 2000\n}"
  }
}
```

**Для генерации кода (DeepSeek Coder V3):**

```json
{
  "jsonBody": "={\n  \"model\": \"deepseek-coder\",\n  \"messages\": [\n    {\n      \"role\": \"user\",\n      \"content\": \"{{ $json.code_prompt }}\"\n    }\n  ],\n  \"temperature\": 0.2,\n  \"max_tokens\": 4000\n}"
}
```

#### Вариант B: Использование Supabase Edge Function (рекомендуется)

Используйте workflow из `n8n-workflows/ai-model-router-example.json`:

1. Импортируйте workflow в n8n
2. Настройте переменные окружения:
   - `SUPABASE_URL`
   - `SUPABASE_SERVICE_ROLE_KEY`
3. Замените прямые вызовы AI на вызовы через router

**Преимущества:**
- Автоматический выбор модели
- Кэширование результатов
- Fallback механизм
- Централизованное логирование

### Шаг 4: Настройка API ключей

Добавьте необходимые API ключи в Bitwarden:

```bash
# DeepSeek API Key
bw create item --organizationid <org-id> \
  --template login \
  --name "DeepSeek API" \
  --notes "API Key for DeepSeek models" \
  --custom-field "API_KEY=<your-key>"

# OpenRouter API Key (для GPT-5.1)
bw create item --organizationid <org-id> \
  --template login \
  --name "OpenRouter API" \
  --notes "API Key for GPT-5.1 via OpenRouter" \
  --custom-field "API_KEY=<your-key>"
```

Синхронизируйте с .env:

```bash
./scripts/sync_env.sh
```

### Шаг 5: Тестирование

1. **Протестируйте каждый workflow:**
   - Проверьте качество результатов
   - Сравните с предыдущими результатами
   - Убедитесь, что формат ответов совместим

2. **Измерьте экономию:**
   - Запишите стоимость до миграции
   - Запишите стоимость после миграции
   - Рассчитайте процент экономии

3. **Проверьте производительность:**
   - Измерьте время ответа
   - Проверьте rate limits
   - Убедитесь в стабильности

### Шаг 6: Мониторинг

Настройте мониторинг использования:

1. **Создайте таблицу в Supabase:**

```sql
CREATE TABLE ai_usage_metrics (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  model_used TEXT NOT NULL,
  tokens_used INTEGER,
  cost DECIMAL(10, 6),
  cached BOOLEAN DEFAULT false,
  task_type TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_ai_usage_metrics_created_at ON ai_usage_metrics(created_at);
CREATE INDEX idx_ai_usage_metrics_model ON ai_usage_metrics(model_used);
```

2. **Настройте дашборд:**
   - Ежедневные затраты по моделям
   - Процент использования кэша
   - Топ задач по стоимости

## 📊 Примеры миграции

### Пример 1: Product Sourcing Workflow

**До:**
- Модель: `gpt-4-turbo-preview`
- Стоимость: $0.01/1K tokens
- За 50 товаров: ~$3-5

**После:**
- Модель: `deepseek-chat-v3` или `gpt-4o-mini`
- Стоимость: $0.00014-0.00015/1K tokens
- За 50 товаров: ~$0.9-1.5
- **Экономия: ~70%**

**Изменения:**
1. Замените `gpt-4-turbo-preview` на `deepseek-chat-v3` в Planner node
2. Замените `gpt-4-turbo-preview` на `deepseek-chat-v3` в Listing Generator node
3. Обновите temperature: 0.7-0.8
4. Обновите maxTokens: 1500-2000

### Пример 2: Cursor AI Optimizer

**До:**
- Модель: `gpt-4-turbo-preview`
- Стоимость: $0.01/1K tokens

**После:**
- Модель: `deepseek-coder-v3` (для оптимизации кода)
- Стоимость: $0.00014/1K tokens
- **Экономия: ~98.6%**

**Альтернатива:**
- Модель: `gpt-5.1` (для архитектурных изменений)
- Стоимость: $0.005/1K tokens
- **Экономия: ~50%**

**Изменения:**
1. Используйте Supabase Edge Function для автоматического выбора
2. Или замените напрямую на `deepseek-coder-v3` для оптимизации кода
3. Используйте `gpt-5.1` только для архитектурных изменений

### Пример 3: Figma Design Sync

**До:**
- Модель: `gpt-4-turbo-preview`
- Стоимость: ~$0.1 за анализ

**После:**
- Модель: `deepseek-chat-v3` или `gpt-4o-mini`
- Стоимость: ~$0.01 за анализ
- **Экономия: ~90%**

**С локальными моделями:**
- Модель: `ollama-llama3.1` или `ollama-mistral`
- Стоимость: $0.0
- **Экономия: 100%**

## 🔧 Настройка локальных моделей (Ollama)

Для максимальной экономии настройте локальные модели:

```bash
# Установка Ollama
./scripts/setup_ollama.sh

# Проверка работы
ollama run llama3.1 "Hello, test"
ollama run codellama "def hello():"
```

Используйте локальные модели для:
- Некритичных задач
- Разработки и тестирования
- Офлайн работы

## ⚠️ Важные замечания

1. **Качество результатов:**
   - DeepSeek Coder V3 отлично подходит для кода
   - Для критичных задач используйте GPT-5.1 или Claude Opus
   - Всегда тестируйте перед полной миграцией

2. **Rate Limits:**
   - DeepSeek: проверьте лимиты на вашем плане
   - Локальные модели: без ограничений
   - Используйте кэширование для повторяющихся запросов

3. **Fallback механизм:**
   - Всегда настраивайте fallback на более дорогую модель
   - Используйте Supabase Edge Function для автоматического fallback

## 📈 Ожидаемые результаты

После полной миграции:

- **Экономия**: 60-100% в зависимости от использования локальных моделей
- **Производительность**: Быстрее ответы от оптимизированных моделей
- **Гибкость**: Автоматический выбор оптимальной модели

## 🔗 См. также

- [AI_MODELS_OPTIMIZATION.md](AI_MODELS_OPTIMIZATION.md) - Стратегия оптимизации
- [config/ai-models-config.json](../config/ai-models-config.json) - Конфигурация моделей
- [n8n-workflows/ai-model-router-example.json](../n8n-workflows/ai-model-router-example.json) - Пример workflow

---

**Версия**: 1.0.0  
**Обновлено**: 2025-01-27

