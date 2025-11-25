# 🚀 Быстрое развертывание AI Router

## Вариант 1: Автоматическое развертывание (рекомендуется)

```bash
./scripts/deploy_ai_router.sh
```

Скрипт автоматически:
1. ✅ Проверит установку Supabase CLI
2. ✅ Создаст таблицы в Supabase
3. ✅ Настроит секреты (API ключи)
4. ✅ Развернет Edge Function
5. ✅ Проверит успешность развертывания

## Вариант 2: Ручное развертывание

### Шаг 1: Создание таблиц

**Через Supabase Dashboard:**
1. Откройте [Supabase Dashboard](https://supabase.com/dashboard) → Ваш проект
2. Перейдите в **SQL Editor**
3. Создайте новый запрос
4. Скопируйте содержимое `supabase/migrations/001_create_ai_tables.sql`
5. Выполните запрос (Run)

**Через Supabase CLI:**
```bash
supabase db push
```

### Шаг 2: Настройка секретов

**Через Supabase Dashboard:**
1. Settings → Edge Functions → Secrets
2. Добавьте следующие секреты:

```
OPENAI_API_KEY=sk-...
DEEPSEEK_API_KEY=sk-...
ANTHROPIC_API_KEY=sk-ant-...
OPENROUTER_API_KEY=sk-or-...
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_ROLE_KEY=eyJ...
```

**Через Supabase CLI:**
```bash
supabase secrets set OPENAI_API_KEY=your-key
supabase secrets set DEEPSEEK_API_KEY=your-key
supabase secrets set ANTHROPIC_API_KEY=your-key
supabase secrets set OPENROUTER_API_KEY=your-key
supabase secrets set SUPABASE_URL=https://your-project.supabase.co
supabase secrets set SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
```

> **Где найти Service Role Key?**  
> Dashboard → Settings → API → service_role key

### Шаг 3: Развертывание Edge Function

```bash
# 1. Установка Supabase CLI (если еще не установлен)
brew install supabase/tap/supabase
# или
npm install -g supabase

# 2. Логин
supabase login

# 3. Связывание с проектом (если еще не связано)
supabase link --project-ref YOUR_PROJECT_REF

# 4. Развертывание функции
supabase functions deploy ai-router
```

### Шаг 4: Тестирование

```bash
# Установите переменные окружения
export SUPABASE_URL=https://your-project.supabase.co
export SUPABASE_SERVICE_ROLE_KEY=your-service-role-key

# Запустите тесты
./scripts/test_ai_router.sh
```

## ✅ Проверка успешности развертывания

### 1. Проверка функции
```bash
supabase functions list
```
Должна появиться функция `ai-router` со статусом `ACTIVE`.

### 2. Проверка таблиц
В Supabase SQL Editor выполните:
```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_name IN ('ai_cache', 'ai_usage_metrics');
```

### 3. Тестовый запрос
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

Ожидаемый ответ:
```json
{
  "model_used": "llama3.1",
  "response": "2+2 equals 4",
  "tokens_used": 10,
  "cost": 0,
  "cached": false
}
```

## 📊 Мониторинг

### Просмотр метрик
В Supabase SQL Editor:
```sql
-- Ежедневная сводка
SELECT * FROM ai_usage_daily_summary 
WHERE date >= CURRENT_DATE - INTERVAL '7 days'
ORDER BY date DESC;

-- Сравнение моделей
SELECT * FROM ai_model_cost_comparison;
```

### Просмотр логов
```bash
# Логи в реальном времени
supabase functions logs ai-router --follow

# Последние 100 логов
supabase functions logs ai-router --limit 100
```

## 🤖 Использование моделей

### Автоматический выбор модели

AI Router автоматически выбирает оптимальную модель на основе типа задачи:

```bash
curl -X POST "https://your-project.supabase.co/functions/v1/ai-router" \
  -H "Authorization: Bearer YOUR_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "simple_analysis",
    "prompt": "Проанализируй этот текст",
    "use_cache": true
  }'
```

**Приоритет выбора**:
1. **Ollama** (локально, бесплатно) - для простых задач
2. **DeepSeek** (дешево) - если Ollama недоступен
3. **GPT-5.1/Claude Opus** (премиум) - только для критических задач

### Ручной выбор модели

Укажите предпочтительную модель:

```json
{
  "task_type": "code_optimization",
  "prompt": "Оптимизируй этот код",
  "model_preference": "gpt-5.1",
  "use_cache": true
}
```

### Доступные модели

| Модель | Провайдер | Стоимость | Использование |
|--------|----------|-----------|---------------|
| `llama3.1` | Ollama (локально) | $0 | Простые задачи, анализ текста |
| `codellama` | Ollama (локально) | $0 | Генерация и оптимизация кода |
| `deepseek-chat-v3` | DeepSeek | $0.00014/1K | Дешевая альтернатива GPT-4o |
| `deepseek-coder-v3` | DeepSeek | $0.00014/1K | Оптимизация кода (в 18 раз дешевле GPT-4o) |
| `gpt-4o-mini` | OpenAI | $0.00015/1K | Простые задачи, парсинг |
| `gpt-4o` | OpenAI | $0.005/1K | Общие задачи, генерация контента |
| `gpt-5.1` | OpenRouter | $0.005/1K | Критические архитектурные задачи |
| `claude-opus-4.1` | Anthropic | $0.015/1K | Глубокий анализ и ревью кода |

### Типы задач

- `simple_analysis` - простой анализ (Ollama → DeepSeek)
- `code_generation` - генерация кода (Ollama Codellama → DeepSeek Coder)
- `code_optimization` - оптимизация кода (Ollama → DeepSeek → GPT-5.1)
- `code_review` - ревью кода (Claude Opus)
- `text_generation` - генерация текста (Ollama → DeepSeek)
- `complex_analysis` - сложный анализ (DeepSeek Reasoner)
- `architecture` - архитектурные изменения (GPT-5.1)

📖 **Подробнее**: [docs/AI_MODELS_OPTIMIZATION.md](docs/AI_MODELS_OPTIMIZATION.md)

---

## 🔗 См. также

- [DEPLOYMENT_GUIDE.md](docs/DEPLOYMENT_GUIDE.md) - Подробное руководство
- [AI_MODELS_OPTIMIZATION.md](docs/AI_MODELS_OPTIMIZATION.md) - Стратегия оптимизации
- [supabase/functions/ai-router/README.md](supabase/functions/ai-router/README.md) - Документация функции

---

**Версия**: 1.0.0  
**Обновлено**: 2025-01-27

