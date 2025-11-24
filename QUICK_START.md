# 🚀 Быстрый старт: AI Router Setup

## ✅ Что уже готово

- ✅ Конфигурация моделей настроена (Ollama → DeepSeek → GPT-5.1)
- ✅ Supabase Edge Function создана (`supabase/functions/ai-router/index.ts`)
- ✅ SQL миграция для таблиц (`supabase/migrations/001_create_ai_tables.sql`)
- ✅ Скрипт тестирования (`scripts/test_ai_router.sh`)
- ✅ Документация создана

## 📋 Чек-лист развертывания

### Шаг 1: Создать таблицы в Supabase (2 минуты)

**Вариант A: Через Dashboard**
1. Откройте Supabase Dashboard → SQL Editor
2. Скопируйте содержимое `supabase/migrations/001_create_ai_tables.sql`
3. Выполните запрос

**Вариант B: Через CLI**
```bash
supabase db push
```

### Шаг 2: Установить секреты (3 минуты)

В Supabase Dashboard → Settings → Edge Functions → Secrets:

```
OPENAI_API_KEY=sk-...
ANTHROPIC_API_KEY=sk-ant-...
DEEPSEEK_API_KEY=sk-...
OPENROUTER_API_KEY=sk-or-...
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_ROLE_KEY=eyJ...
```

### Шаг 3: Развернуть функцию (2 минуты)

```bash
# Установить CLI (если нужно)
brew install supabase/tap/supabase

# Логин
supabase login

# Связать проект
supabase link --project-ref your-project-ref

# Развернуть
supabase functions deploy ai-router
```

### Шаг 4: Протестировать (1 минута)

```bash
export SUPABASE_URL=https://your-project.supabase.co
export SUPABASE_SERVICE_ROLE_KEY=your-key
./scripts/test_ai_router.sh
```

## 🎯 Готово!

Теперь AI Router работает и автоматически выбирает оптимальную модель:
- ⭐ Ollama (бесплатно) → DeepSeek (дешево) → GPT-5.1 (критичные задачи)

## 📚 Документация

- [DEPLOYMENT_GUIDE.md](docs/DEPLOYMENT_GUIDE.md) - Полное руководство
- [SETUP_AI_ROUTER.md](docs/SETUP_AI_ROUTER.md) - Быстрый старт
- [CHECK_REPORT.md](docs/CHECK_REPORT.md) - Отчет о проверке

---

**Время установки**: ~8 минут  
**Экономия**: 90-100% на AI запросах

