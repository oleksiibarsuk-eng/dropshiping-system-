# 🚀 Быстрое развертывание AI Router

## Вариант 1: Ручное развертывание через Dashboard (рекомендуется для первого раза)

### Шаг 1: Создание таблиц в Supabase

1. Откройте [Supabase Dashboard](https://supabase.com/dashboard) → Ваш проект
2. Перейдите в **SQL Editor**
3. Создайте новый запрос
4. Скопируйте и выполните содержимое файла `supabase/migrations/001_create_ai_tables.sql`
5. Нажмите **Run**

✅ **Проверка**: Выполните запрос:
```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_name IN ('ai_cache', 'ai_usage_metrics');
```
Должны появиться обе таблицы.

### Шаг 2: Настройка секретов (API ключи)

1. В Supabase Dashboard перейдите в **Settings** → **Edge Functions** → **Secrets**
2. Добавьте следующие секреты:

```
OPENAI_API_KEY=sk-...
DEEPSEEK_API_KEY=sk-...
ANTHROPIC_API_KEY=sk-ant-...
OPENROUTER_API_KEY=sk-or-...
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_ROLE_KEY=eyJ...
```

> **Где найти Service Role Key?**  
> Dashboard → Settings → API → service_role key (скопируйте секретный ключ)

### Шаг 3: Развертывание Edge Function

#### Вариант A: Через Supabase Dashboard

1. В Dashboard перейдите в **Edge Functions**
2. Нажмите **Create a new function**
3. Название: `ai-router`
4. Скопируйте содержимое файла `supabase/functions/ai-router/index.ts`
5. Вставьте в редактор
6. Нажмите **Deploy**

#### Вариант B: Через Supabase CLI (если установлен)

```bash
# 1. Установка CLI (если еще не установлен)
brew install supabase/tap/supabase
# или
npm install -g supabase

# 2. Логин
supabase login

# 3. Связывание с проектом
supabase link --project-ref YOUR_PROJECT_REF

# 4. Развертывание
supabase functions deploy ai-router
```

### Шаг 4: Тестирование

#### Установите переменные окружения:

```bash
export SUPABASE_URL=https://your-project.supabase.co
export SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
```

#### Запустите тесты:

```bash
./scripts/test_ai_router.sh
```

Или вручную:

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

## ✅ Проверка успешности развертывания

### 1. Проверка функции
В Dashboard → Edge Functions должна быть функция `ai-router` со статусом `ACTIVE`.

### 2. Проверка таблиц
```sql
SELECT * FROM ai_usage_metrics ORDER BY created_at DESC LIMIT 5;
```

### 3. Проверка метрик
```sql
SELECT * FROM ai_usage_daily_summary WHERE date = CURRENT_DATE;
```

## 📊 Мониторинг

### Просмотр метрик использования
```sql
-- Ежедневная сводка
SELECT * FROM ai_usage_daily_summary 
WHERE date >= CURRENT_DATE - INTERVAL '7 days'
ORDER BY date DESC;

-- Сравнение моделей
SELECT * FROM ai_model_cost_comparison;
```

### Просмотр логов
В Dashboard → Edge Functions → ai-router → Logs

## 🔗 См. также

- [DEPLOY_AI_ROUTER.md](DEPLOY_AI_ROUTER.md) - Подробное руководство
- [docs/DEPLOYMENT_GUIDE.md](docs/DEPLOYMENT_GUIDE.md) - Полная документация
- [supabase/functions/ai-router/README.md](supabase/functions/ai-router/README.md) - Документация функции

---

**Версия**: 1.0.0  
**Обновлено**: 2025-01-27

