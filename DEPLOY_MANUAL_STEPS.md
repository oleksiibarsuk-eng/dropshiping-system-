# 🚀 Ручное развертывание AI Router - Готовые файлы

## ✅ Файлы готовы к развертыванию

Все необходимые файлы находятся в проекте:

1. **SQL миграция**: `supabase/migrations/001_create_ai_tables.sql`
2. **Edge Function**: `supabase/functions/ai-router/index.ts`
3. **Тестовый скрипт**: `scripts/test_ai_router.sh`

---

## 📋 Шаг 1: Создание таблиц (2 минуты)

### Инструкция:

1. Откройте [Supabase Dashboard](https://supabase.com/dashboard) → Ваш проект
2. Перейдите в **SQL Editor** (левое меню)
3. Нажмите **New query**
4. Откройте файл `supabase/migrations/001_create_ai_tables.sql` в этом проекте
5. Скопируйте **весь** SQL код (Ctrl+A, Ctrl+C)
6. Вставьте в SQL Editor
7. Нажмите **Run** (или Ctrl+Enter)

### Проверка:

Выполните в SQL Editor:
```sql
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_name IN ('ai_cache', 'ai_usage_metrics');
```

Должны появиться 2 таблицы.

---

## 🔐 Шаг 2: Настройка секретов (3 минуты)

1. В Dashboard перейдите в **Settings** (шестеренка внизу слева)
2. Выберите **Edge Functions** → **Secrets**
3. Добавьте каждый секрет по отдельности (кнопка **Add new secret**):

| Имя секрета | Значение | Где найти |
|------------|----------|-----------|
| `OPENAI_API_KEY` | `sk-...` | [OpenAI Dashboard](https://platform.openai.com/api-keys) |
| `DEEPSEEK_API_KEY` | `sk-...` | [DeepSeek Dashboard](https://platform.deepseek.com/api_keys) |
| `ANTHROPIC_API_KEY` | `sk-ant-...` | [Anthropic Console](https://console.anthropic.com/settings/keys) |
| `OPENROUTER_API_KEY` | `sk-or-...` | [OpenRouter Dashboard](https://openrouter.ai/keys) |
| `SUPABASE_URL` | `https://xxxxx.supabase.co` | Dashboard → Settings → API → Project URL |
| `SUPABASE_SERVICE_ROLE_KEY` | `eyJ...` | Dashboard → Settings → API → service_role key |

> ⚠️ **Важно**: Service Role Key - это секретный ключ, не путайте с `anon` key!

---

## 📦 Шаг 3: Развертывание Edge Function (5 минут)

### Через Dashboard:

1. В Dashboard перейдите в **Edge Functions** (левое меню)
2. Нажмите **Create a new function**
3. **Function name**: `ai-router`
4. Откройте файл `supabase/functions/ai-router/index.ts` в этом проекте
5. Скопируйте **весь** код (Ctrl+A, Ctrl+C)
6. Вставьте в редактор кода в Dashboard
7. Нажмите **Deploy**

✅ **Проверка**: В списке функций должна появиться `ai-router` со статусом **Active**

---

## 🧪 Шаг 4: Тестирование (2 минуты)

### Установите переменные окружения:

```bash
export SUPABASE_URL=https://your-project.supabase.co
export SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
```

### Запустите тесты:

```bash
chmod +x scripts/test_ai_router.sh
./scripts/test_ai_router.sh
```

### Или протестируйте вручную:

```bash
curl -X POST "https://your-project.supabase.co/functions/v1/ai-router" \
  -H "Authorization: Bearer YOUR_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "simple_analysis",
    "prompt": "What is 2+2?",
    "use_cache": true
  }'
```

**Ожидаемый ответ:**
```json
{
  "model_used": "llama3.1",
  "response": "2+2 equals 4",
  "tokens_used": 10,
  "cost": 0,
  "cached": false
}
```

---

## ✅ Проверка успешности

### 1. Проверка функции
Dashboard → Edge Functions → `ai-router` должна быть **Active**

### 2. Проверка таблиц
В SQL Editor:
```sql
SELECT * FROM ai_usage_metrics ORDER BY created_at DESC LIMIT 5;
```

### 3. Проверка метрик
```sql
SELECT * FROM ai_usage_daily_summary WHERE date = CURRENT_DATE;
```

---

## 📁 Расположение файлов

- SQL миграция: `supabase/migrations/001_create_ai_tables.sql`
- Edge Function: `supabase/functions/ai-router/index.ts`
- Тестовый скрипт: `scripts/test_ai_router.sh`

---

## 🤖 Использование моделей после развертывания

### Пример 1: Автоматический выбор (рекомендуется)

```bash
curl -X POST "https://your-project.supabase.co/functions/v1/ai-router" \
  -H "Authorization: Bearer YOUR_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "simple_analysis",
    "prompt": "Что такое дропшиппинг?",
    "use_cache": true
  }'
```

Система автоматически выберет:
- Сначала попробует `llama3.1` (Ollama, бесплатно)
- Если недоступно → `deepseek-chat-v3` (дешево)

### Пример 2: Явное указание модели

```bash
curl -X POST "https://your-project.supabase.co/functions/v1/ai-router" \
  -H "Authorization: Bearer YOUR_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "architecture",
    "prompt": "Спроектируй архитектуру системы",
    "model_preference": "gpt-5.1",
    "use_cache": false
  }'
```

### Пример 3: Оптимизация кода

```bash
curl -X POST "https://your-project.supabase.co/functions/v1/ai-router" \
  -H "Authorization: Bearer YOUR_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "code_optimization",
    "prompt": "Оптимизируй этот Python код: [код]",
    "temperature": 0.2,
    "max_tokens": 4000
  }'
```

**Автоматический выбор**: `codellama` (Ollama) → `deepseek-coder-v3` → `gpt-5.1`

### Доступные типы задач

- `simple_analysis` - простой анализ текста
- `code_generation` - генерация кода
- `code_optimization` - оптимизация кода
- `code_review` - ревью кода (использует Claude Opus)
- `text_generation` - генерация текста
- `complex_analysis` - сложный анализ
- `complex_reasoning` - сложные рассуждения
- `architecture` - архитектурные задачи (только GPT-5.1)

📖 **Полная документация**: [docs/AI_MODELS_OPTIMIZATION.md](docs/AI_MODELS_OPTIMIZATION.md)

---

**Время развертывания**: ~10-15 минут  
**Версия**: 1.0.0  
**Обновлено**: 2025-01-27

