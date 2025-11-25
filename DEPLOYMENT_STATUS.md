# 📋 Статус развертывания AI Router

## ✅ Выполнено

### 1. Созданы все необходимые файлы

- ✅ **SQL миграция**: `supabase/migrations/001_create_ai_tables.sql`
  - Таблицы: `ai_cache`, `ai_usage_metrics`
  - Индексы, RLS политики, представления для мониторинга

- ✅ **Edge Function**: `supabase/functions/ai-router/index.ts`
  - Маршрутизация моделей (Ollama → DeepSeek → Premium)
  - Кэширование ответов
  - Логирование метрик
  - Fallback механизм

- ✅ **Скрипты развертывания**:
  - `scripts/deploy_ai_router.sh` - автоматическое развертывание
  - `scripts/test_ai_router.sh` - тестирование функции

- ✅ **Документация**:
  - `DEPLOY_AI_ROUTER.md` - руководство по развертыванию
  - `QUICK_DEPLOY.md` - быстрый старт
  - `docs/DEPLOYMENT_GUIDE.md` - подробная документация

### 2. Настроена стратегия оптимизации

- ✅ Приоритет: **Ollama (локально, бесплатно)** → **DeepSeek (дешево)** → **Premium (GPT-5.1, Claude)**
- ✅ Автоматический выбор модели на основе типа задачи
- ✅ Кэширование для снижения затрат
- ✅ Логирование всех запросов для аналитики

## 🔄 Требуется выполнить

### Шаг 1: Создание таблиц в Supabase

**Через Supabase Dashboard:**

1. Откройте [Supabase Dashboard](https://supabase.com/dashboard)
2. Выберите ваш проект
3. Перейдите в **SQL Editor**
4. Создайте новый запрос
5. Скопируйте содержимое файла `supabase/migrations/001_create_ai_tables.sql`
6. Выполните запрос (нажмите **Run**)

**Проверка:**
```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_name IN ('ai_cache', 'ai_usage_metrics');
```

### Шаг 2: Настройка секретов (API ключи)

**В Supabase Dashboard:**

1. Перейдите в **Settings** → **Edge Functions** → **Secrets**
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

**Вариант A: Через Dashboard (рекомендуется)**

1. В Dashboard перейдите в **Edge Functions**
2. Нажмите **Create a new function**
3. Название: `ai-router`
4. Скопируйте содержимое `supabase/functions/ai-router/index.ts`
5. Вставьте в редактор кода
6. Нажмите **Deploy**

**Вариант B: Через CLI (если установлен)**

```bash
# Установка CLI (если нужно)
brew install supabase/tap/supabase
# или
npm install -g supabase

# Логин и развертывание
supabase login
supabase link --project-ref YOUR_PROJECT_REF
supabase functions deploy ai-router
```

### Шаг 4: Тестирование маршрутизации

**Установите переменные окружения:**

```bash
export SUPABASE_URL=https://your-project.supabase.co
export SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
```

**Запустите тесты:**

```bash
./scripts/test_ai_router.sh
```

**Или вручную:**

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

**Ожидаемый результат:**

- Для `simple_analysis` → модель `llama3.1` (Ollama, бесплатно) или `deepseek-chat-v3` (если Ollama недоступен)
- Для `code_optimization` → модель `codellama` (Ollama) или `deepseek-coder-v3` (fallback)
- Кэширование работает при повторных запросах
- Метрики записываются в таблицу `ai_usage_metrics`

## 📊 Проверка успешности

### 1. Проверка функции

В Dashboard → Edge Functions должна быть функция `ai-router` со статусом `ACTIVE`.

### 2. Проверка метрик

```sql
-- Последние запросы
SELECT * FROM ai_usage_metrics 
ORDER BY created_at DESC 
LIMIT 10;

-- Ежедневная сводка
SELECT * FROM ai_usage_daily_summary 
WHERE date = CURRENT_DATE;

-- Сравнение моделей
SELECT * FROM ai_model_cost_comparison;
```

### 3. Проверка кэша

```sql
SELECT * FROM ai_cache 
ORDER BY created_at DESC 
LIMIT 5;
```

## 🎯 Приоритет моделей

Система автоматически выбирает модель в следующем порядке:

1. **Ollama (локально)** - бесплатно, приоритет для:
   - `code_generation` → `codellama`
   - `code_optimization` → `codellama`
   - `simple_analysis` → `llama3.1`
   - `text_generation` → `llama3.1`

2. **DeepSeek (дешево)** - fallback если Ollama недоступен:
   - `code_*` → `deepseek-coder-v3`
   - `simple_analysis` → `deepseek-chat-v3`
   - `complex_reasoning` → `deepseek-reasoner-v1`

3. **Premium модели** - только для критических задач:
   - `architecture` → `gpt-5.1`
   - `code_review` → `claude-opus-4.1`

## 🤖 Инструкции по использованию моделей

### Базовое использование

**Автоматический выбор** (рекомендуется):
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

### Доступные модели и их использование

| Модель | Категория | Стоимость | Когда использовать |
|--------|-----------|-----------|-------------------|
| `llama3.1` | Локальная (Ollama) | $0 | Простой анализ, генерация текста |
| `codellama` | Локальная (Ollama) | $0 | Генерация и оптимизация кода |
| `deepseek-chat-v3` | Дешевая | $0.00014/1K | Альтернатива GPT-4o для текста |
| `deepseek-coder-v3` | Дешевая | $0.00014/1K | Оптимизация кода (в 18 раз дешевле) |
| `deepseek-reasoner-v1` | Дешевая | $0.00055/1K | Сложные рассуждения |
| `gpt-4o-mini` | Дешевая | $0.00015/1K | Простые задачи, парсинг |
| `gpt-4o` | Средняя | $0.005/1K | Общие задачи, генерация контента |
| `gpt-5.1` | Премиум | $0.005/1K | Критические архитектурные задачи |
| `claude-opus-4.1` | Премиум | $0.015/1K | Глубокий анализ и ревью кода |

### Примеры использования

**1. Простой анализ (бесплатно)**:
```bash
curl -X POST "https://your-project.supabase.co/functions/v1/ai-router" \
  -H "Authorization: Bearer YOUR_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "simple_analysis",
    "prompt": "Проанализируй этот текст о дропшиппинге"
  }'
```

**2. Генерация кода (бесплатно через Ollama)**:
```bash
curl -X POST "https://your-project.supabase.co/functions/v1/ai-router" \
  -H "Authorization: Bearer YOUR_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "code_generation",
    "prompt": "Создай функцию для парсинга JSON",
    "temperature": 0.2
  }'
```

**3. Оптимизация кода (дешево через DeepSeek)**:
```bash
curl -X POST "https://your-project.supabase.co/functions/v1/ai-router" \
  -H "Authorization: Bearer YOUR_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "code_optimization",
    "prompt": "Оптимизируй этот код для производительности",
    "max_tokens": 4000
  }'
```

**4. Архитектурные задачи (GPT-5.1)**:
```bash
curl -X POST "https://your-project.supabase.co/functions/v1/ai-router" \
  -H "Authorization: Bearer YOUR_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "architecture",
    "prompt": "Спроектируй архитектуру системы автоматизации",
    "model_preference": "gpt-5.1"
  }'
```

**5. Ревью кода (Claude Opus)**:
```bash
curl -X POST "https://your-project.supabase.co/functions/v1/ai-router" \
  -H "Authorization: Bearer YOUR_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "code_review",
    "prompt": "Проверь этот код на ошибки и улучшения"
  }'
```

### Типы задач

- `simple_analysis` - простой анализ текста (Ollama → DeepSeek)
- `code_generation` - генерация кода (Ollama Codellama → DeepSeek Coder)
- `code_optimization` - оптимизация кода (Ollama → DeepSeek → GPT-5.1)
- `code_review` - ревью кода (Claude Opus 4.1)
- `text_generation` - генерация текста (Ollama → DeepSeek)
- `complex_analysis` - сложный анализ (DeepSeek Reasoner)
- `complex_reasoning` - сложные рассуждения (DeepSeek Reasoner)
- `architecture` - архитектурные задачи (GPT-5.1)

📖 **Подробная документация**: [docs/AI_MODELS_OPTIMIZATION.md](docs/AI_MODELS_OPTIMIZATION.md)

## 🔗 Полезные ссылки

- [QUICK_DEPLOY.md](QUICK_DEPLOY.md) - быстрый старт
- [DEPLOY_AI_ROUTER.md](DEPLOY_AI_ROUTER.md) - руководство по развертыванию
- [docs/DEPLOYMENT_GUIDE.md](docs/DEPLOYMENT_GUIDE.md) - подробная документация
- [docs/AI_MODELS_OPTIMIZATION.md](docs/AI_MODELS_OPTIMIZATION.md) - стратегия оптимизации
- [supabase/functions/ai-router/README.md](supabase/functions/ai-router/README.md) - документация функции

---

**Статус**: Готово к развертыванию  
**Дата**: 2025-01-27  
**Версия**: 1.0.0

