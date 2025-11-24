# Быстрый старт: Настройка AI Router

## 🚀 Быстрая установка (5 минут)

### 1. Создать таблицы в Supabase

Откройте Supabase Dashboard → SQL Editor и выполните:

```sql
-- Скопируйте содержимое файла:
-- supabase/migrations/001_create_ai_tables.sql
```

Или выполните файл напрямую через CLI:

```bash
supabase db push
```

### 2. Установить секреты

В Supabase Dashboard → Settings → Edge Functions → Secrets добавьте:

```
OPENAI_API_KEY=sk-...
ANTHROPIC_API_KEY=sk-ant-...
DEEPSEEK_API_KEY=sk-...
OPENROUTER_API_KEY=sk-or-...
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_ROLE_KEY=eyJ...
```

### 3. Развернуть функцию

```bash
# Установить Supabase CLI (если еще не установлен)
brew install supabase/tap/supabase

# Логин
supabase login

# Связать проект
supabase link --project-ref your-project-ref

# Развернуть
supabase functions deploy ai-router
```

### 4. Протестировать

```bash
# Установить переменные
export SUPABASE_URL=https://your-project.supabase.co
export SUPABASE_SERVICE_ROLE_KEY=your-key

# Запустить тесты
./scripts/test_ai_router.sh
```

## ✅ Готово!

Теперь AI Router готов к использованию. Функция автоматически:
- ⭐ Сначала попробует Ollama (бесплатно)
- ⭐ Затем DeepSeek (очень дешево)
- ⭐ Только для критичных задач - GPT-5.1/Claude Opus

## 📚 Подробная документация

- [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) - Полное руководство по развертыванию
- [supabase/functions/ai-router/README.md](../supabase/functions/ai-router/README.md) - Документация функции
- [AI_MODELS_OPTIMIZATION.md](AI_MODELS_OPTIMIZATION.md) - Стратегия оптимизации

---

**Время установки**: ~5 минут  
**Экономия**: 90-100% на AI запросах

