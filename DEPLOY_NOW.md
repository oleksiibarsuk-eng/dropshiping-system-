# 🚀 Развертывание AI Router - Пошаговая инструкция

## ⚡ Быстрые шаги

### 1️⃣ Создание таблиц (2 минуты)

1. Откройте [Supabase Dashboard](https://supabase.com/dashboard) → Ваш проект
2. Перейдите в **SQL Editor** (левое меню)
3. Нажмите **New query**
4. Откройте файл `supabase/migrations/001_create_ai_tables.sql` в этом проекте
5. Скопируйте **весь** SQL код (Ctrl+A, Ctrl+C)
6. Вставьте в SQL Editor
7. Нажмите **Run** (или Ctrl+Enter)

✅ **Проверка**: Выполните в SQL Editor:
```sql
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_name IN ('ai_cache', 'ai_usage_metrics');
```
Должны появиться 2 таблицы.

---

### 2️⃣ Настройка секретов (3 минуты)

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

### 3️⃣ Развертывание Edge Function (5 минут)

#### Вариант A: Через Dashboard (рекомендуется)

1. В Dashboard перейдите в **Edge Functions** (левое меню)
2. Нажмите **Create a new function**
3. **Function name**: `ai-router`
4. Откройте файл `supabase/functions/ai-router/index.ts` в этом проекте
5. Скопируйте **весь** код (Ctrl+A, Ctrl+C)
6. Вставьте в редактор кода в Dashboard
7. Нажмите **Deploy**

✅ **Проверка**: В списке функций должна появиться `ai-router` со статусом **Active**

#### Вариант B: Через CLI (если установлен Supabase CLI)

```bash
# Установка CLI (если нужно)
brew install supabase/tap/supabase

# Логин и развертывание
supabase login
supabase link --project-ref YOUR_PROJECT_REF
supabase functions deploy ai-router
```

---

### 4️⃣ Тестирование (2 минуты)

#### Установите переменные окружения:

```bash
export SUPABASE_URL=https://your-project.supabase.co
export SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
```

#### Запустите тесты:

```bash
chmod +x scripts/test_ai_router.sh
./scripts/test_ai_router.sh
```

#### Или протестируйте вручную:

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

## 🎯 Что дальше?

После успешного развертывания:

1. ✅ Система автоматически выбирает оптимальную модель:
   - **Ollama** (бесплатно) → **DeepSeek** (дешево) → **Premium** (GPT-5.1, Claude)
2. ✅ Все запросы логируются в `ai_usage_metrics`
3. ✅ Ответы кэшируются в `ai_cache` для экономии
4. ✅ Интегрируйте в n8n workflows (см. `n8n-workflows/ai-model-router-example.json`)

## 🤖 Использование моделей

### Быстрый старт

**Автоматический выбор модели** (рекомендуется):
```json
{
  "task_type": "simple_analysis",
  "prompt": "Ваш запрос",
  "use_cache": true
}
```

**Ручной выбор модели**:
```json
{
  "task_type": "code_optimization",
  "prompt": "Оптимизируй код",
  "model_preference": "gpt-5.1",
  "use_cache": false
}
```

### Рекомендации по выбору модели

| Задача | Рекомендуемая модель | Альтернатива |
|--------|---------------------|--------------|
| Простой анализ | `llama3.1` (Ollama) | `deepseek-chat-v3` |
| Генерация кода | `codellama` (Ollama) | `deepseek-coder-v3` |
| Оптимизация кода | `codellama` → `deepseek-coder-v3` | `gpt-5.1` (критично) |
| Ревью кода | `claude-opus-4.1` | - |
| Архитектура | `gpt-5.1` | - |
| Генерация текста | `llama3.1` | `deepseek-chat-v3` |

### Примеры использования

**1. Простой анализ (бесплатно через Ollama)**:
```bash
curl -X POST "https://your-project.supabase.co/functions/v1/ai-router" \
  -H "Authorization: Bearer YOUR_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{"task_type": "simple_analysis", "prompt": "Что такое дропшиппинг?"}'
```

**2. Оптимизация кода (дешево через DeepSeek)**:
```bash
curl -X POST "https://your-project.supabase.co/functions/v1/ai-router" \
  -H "Authorization: Bearer YOUR_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "code_optimization",
    "prompt": "Оптимизируй: function slow() { ... }"
  }'
```

**3. Архитектурные задачи (GPT-5.1)**:
```bash
curl -X POST "https://your-project.supabase.co/functions/v1/ai-router" \
  -H "Authorization: Bearer YOUR_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "architecture",
    "prompt": "Спроектируй микросервисную архитектуру",
    "model_preference": "gpt-5.1"
  }'
```

📖 **Подробная документация**: [docs/AI_MODELS_OPTIMIZATION.md](docs/AI_MODELS_OPTIMIZATION.md)

---

## 🔗 Полезные ссылки

- [DEPLOYMENT_STATUS.md](DEPLOYMENT_STATUS.md) - Полный статус развертывания
- [QUICK_DEPLOY.md](QUICK_DEPLOY.md) - Альтернативная инструкция
- [docs/AI_MODELS_OPTIMIZATION.md](docs/AI_MODELS_OPTIMIZATION.md) - Стратегия оптимизации

---

**Время развертывания**: ~10-15 минут  
**Версия**: 1.0.0  
**Обновлено**: 2025-01-27

