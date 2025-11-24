# Руководство по развертыванию AI Router

## Обзор

Это руководство поможет вам развернуть AI Router Edge Function в Supabase и настроить все необходимые компоненты.

## 📋 Предварительные требования

1. ✅ Аккаунт Supabase
2. ✅ Supabase CLI установлен
3. ✅ API ключи для всех провайдеров:
   - OpenAI (для GPT-5.1 через OpenRouter)
   - Anthropic (для Claude)
   - DeepSeek
   - OpenRouter (для GPT-5.1)

## 🚀 Шаг 1: Создание таблиц в Supabase

### Вариант A: Через Supabase Dashboard

1. Откройте Supabase Dashboard → SQL Editor
2. Создайте новый запрос
3. Скопируйте содержимое `supabase/migrations/001_create_ai_tables.sql`
4. Выполните запрос

### Вариант B: Через Supabase CLI

```bash
# Подключитесь к проекту
supabase link --project-ref your-project-ref

# Примените миграцию
supabase db push
```

### Проверка создания таблиц

Выполните в SQL Editor:

```sql
-- Проверка таблиц
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_name IN ('ai_cache', 'ai_usage_metrics');

-- Проверка views
SELECT table_name 
FROM information_schema.views 
WHERE table_schema = 'public' 
  AND table_name IN ('ai_usage_daily_summary', 'ai_model_cost_comparison');
```

## 🔧 Шаг 2: Настройка переменных окружения

### Через Supabase Dashboard

1. Откройте **Settings** → **Edge Functions** → **Secrets**
2. Добавьте следующие секреты:

```
OPENAI_API_KEY=sk-...
ANTHROPIC_API_KEY=sk-ant-...
DEEPSEEK_API_KEY=sk-...
OPENROUTER_API_KEY=sk-or-...
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_ROLE_KEY=eyJ...
```

### Через Supabase CLI

```bash
# Установка секретов
supabase secrets set OPENAI_API_KEY=your-key
supabase secrets set ANTHROPIC_API_KEY=your-key
supabase secrets set DEEPSEEK_API_KEY=your-key
supabase secrets set OPENROUTER_API_KEY=your-key
supabase secrets set SUPABASE_URL=https://your-project.supabase.co
supabase secrets set SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
```

**Важно**: `SUPABASE_URL` и `SUPABASE_SERVICE_ROLE_KEY` можно получить в Dashboard → Settings → API

## 📦 Шаг 3: Развертывание Edge Function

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
cd /path/to/your/project
supabase init
```

### 4. Связывание с проектом

```bash
supabase link --project-ref your-project-ref
```

Project ref можно найти в URL вашего проекта: `https://xxxxx.supabase.co` → `xxxxx` это project ref.

### 5. Развертывание функции

```bash
supabase functions deploy ai-router
```

### 6. Проверка развертывания

```bash
supabase functions list
```

Должна появиться функция `ai-router` со статусом `ACTIVE`.

## 🧪 Шаг 4: Тестирование

### Вариант A: Через скрипт

```bash
# Установите переменные окружения
export SUPABASE_URL=https://your-project.supabase.co
export SUPABASE_SERVICE_ROLE_KEY=your-service-role-key

# Запустите тесты
./scripts/test_ai_router.sh
```

### Вариант B: Через curl

```bash
curl -X POST "https://your-project.supabase.co/functions/v1/ai-router" \
  -H "Authorization: Bearer YOUR_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "code_optimization",
    "prompt": "Optimize this code: function test() { return 1; }",
    "use_cache": true,
    "temperature": 0.2,
    "max_tokens": 500
  }'
```

### Ожидаемый ответ

```json
{
  "model_used": "codellama",
  "response": "Optimized code...",
  "tokens_used": 150,
  "cost": 0,
  "cached": false
}
```

## 📊 Шаг 5: Мониторинг и аналитика

### Просмотр метрик в Supabase

Откройте SQL Editor и выполните:

```sql
-- Ежедневная сводка за последние 7 дней
SELECT * FROM ai_usage_daily_summary
WHERE date >= CURRENT_DATE - INTERVAL '7 days'
ORDER BY date DESC, total_cost DESC;

-- Сравнение моделей
SELECT * FROM ai_model_cost_comparison
ORDER BY total_cost DESC;

-- Последние запросы
SELECT 
  model_used,
  task_type,
  cost,
  cached,
  created_at
FROM ai_usage_metrics
ORDER BY created_at DESC
LIMIT 20;
```

### Просмотр логов Edge Function

```bash
# Логи в реальном времени
supabase functions logs ai-router --follow

# Последние 100 логов
supabase functions logs ai-router --limit 100
```

## 🔍 Troubleshooting

### Проблема: "Function not found"

**Решение:**
- Убедитесь что функция развернута: `supabase functions list`
- Проверьте правильность URL: `https://your-project.supabase.co/functions/v1/ai-router`

### Проблема: "Unauthorized"

**Решение:**
- Проверьте правильность `SUPABASE_SERVICE_ROLE_KEY`
- Убедитесь что используете Service Role Key, а не Anon Key

### Проблема: "Ollama connection failed"

**Решение:**
- Это нормально, если Ollama не запущена локально
- Функция автоматически переключится на DeepSeek
- Для использования Ollama нужно настроить доступ к локальному серверу (через ngrok или VPN)

### Проблема: "Table does not exist"

**Решение:**
- Убедитесь что миграция применена: выполните `supabase/migrations/001_create_ai_tables.sql`
- Проверьте что таблицы созданы: `SELECT * FROM ai_cache LIMIT 1;`

### Проблема: "API key not set"

**Решение:**
- Проверьте что все секреты установлены: `supabase secrets list`
- Убедитесь что используете правильные имена секретов

## 🎯 Интеграция с n8n

После развертывания используйте функцию в n8n workflows:

1. Создайте HTTP Request node
2. URL: `https://your-project.supabase.co/functions/v1/ai-router`
3. Method: POST
4. Headers:
   - `Authorization: Bearer {{ $env.SUPABASE_SERVICE_ROLE_KEY }}`
   - `Content-Type: application/json`
5. Body (JSON):
```json
{
  "task_type": "code_optimization",
  "prompt": "{{ $json.prompt }}",
  "use_cache": true,
  "temperature": 0.2,
  "max_tokens": 4000
}
```

## 📈 Оптимизация

### Настройка кэширования

По умолчанию кэш хранится 30 дней. Измените в миграции:

```sql
ALTER TABLE ai_cache 
ALTER COLUMN expires_at 
SET DEFAULT (NOW() + INTERVAL '7 days'); -- или другой период
```

### Очистка старых записей

```sql
-- Очистка истекшего кэша
SELECT clean_expired_ai_cache();

-- Очистка старых метрик (старше 90 дней)
DELETE FROM ai_usage_metrics 
WHERE created_at < NOW() - INTERVAL '90 days';
```

## 🔗 См. также

- [AI_MODELS_OPTIMIZATION.md](AI_MODELS_OPTIMIZATION.md) - Стратегия оптимизации
- [CHECK_REPORT.md](CHECK_REPORT.md) - Отчет о проверке
- [supabase/functions/ai-router/README.md](../supabase/functions/ai-router/README.md) - Документация функции

---

**Версия**: 1.0.0  
**Обновлено**: 2025-01-27

