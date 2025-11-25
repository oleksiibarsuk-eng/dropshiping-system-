# Стратегия использования AI моделей

**Дата создания**: 2025-01-20  
**Версия**: 2.0

## Обзор

Проект использует многоуровневую стратегию выбора AI моделей для оптимизации стоимости и качества:

1. **Локальные модели (Ollama)** - приоритет 1 (бесплатно)
2. **DeepSeek** - приоритет 2 (очень дешево)
3. **Gemini** - приоритет 3 (для проверки качества)
4. **GPT-5.1** - приоритет 4 (для сложных задач)

---

## Модели и их использование

### Локальные модели (Ollama) - Приоритет 1

**Когда использовать**: Всегда сначала пробовать локальные модели

| Модель | Использование | Стоимость |
|--------|---------------|-----------|
| `codellama` | Генерация и оптимизация кода | Бесплатно |
| `llama3.1` | Генерация текста, планирование | Бесплатно |
| `deepseek-coder` | Код (локальная версия) | Бесплатно |
| `mistral` | Общие задачи | Бесплатно |

**Преимущества**:
- Полностью бесплатно
- Работает офлайн
- Нет ограничений по rate limits
- Быстрый отклик

**Недостатки**:
- Требует установки Ollama
- Может быть менее точным для сложных задач
- Ограниченный контекст

**Fallback**: Если Ollama недоступна → DeepSeek

---

### DeepSeek - Приоритет 2

**Когда использовать**: Когда Ollama недоступна или недостаточна

| Модель | Использование | Стоимость |
|--------|---------------|-----------|
| `deepseek-chat-v3` | Генерация контента, текста | $0.00014/1K |
| `deepseek-coder-v3` | Генерация и оптимизация кода | $0.00014/1K |
| `deepseek-reasoner-v1` | Сложный анализ и рассуждения | $0.00055/1K |

**Преимущества**:
- Очень дешево (в 18 раз дешевле GPT-4o)
- Хорошее качество для большинства задач
- Быстрый отклик
- Поддержка длинного контекста (16K tokens)

**Недостатки**:
- Может быть менее креативным чем GPT-5.1
- Ограниченная поддержка мультимодальности

**Использование**:
- Генерация листингов товаров
- Оптимизация кода
- Планирование продуктов
- Простой анализ данных

---

### Gemini 2.0 Flash - Приоритет 3 (Проверка)

**Когда использовать**: Для проверки качества и альтернативного анализа

| Модель | Использование | Стоимость |
|--------|---------------|-----------|
| `gemini-2.0-flash` | Проверка качества, валидация | $0.000075/1K |
| `gemini-2.0-flash-thinking` | Сложная проверка и анализ | $0.000075/1K |

**Преимущества**:
- Самая дешевая облачная модель
- Хорошо подходит для проверки
- Быстрый отклик
- Альтернативный взгляд на задачу

**Использование**:
- Проверка качества сгенерированного контента
- Валидация результатов
- Альтернативный анализ
- Quality checks

**Стратегия**: Использовать периодически для проверки результатов других моделей

---

### GPT-5.1 - Приоритет 4 (Премиум)

**Когда использовать**: Только для критически важных задач

| Модель | Использование | Стоимость |
|--------|---------------|-----------|
| `gpt-5.1` | Архитектура, стратегический анализ | $0.005/1K |

**Преимущества**:
- Высокое качество
- Лучшее понимание контекста
- Креативность
- Поддержка сложных рассуждений

**Недостатки**:
- Дорого (в 35 раз дороже DeepSeek)
- Медленнее чем DeepSeek
- Rate limits

**Использование**:
- Архитектурные решения
- Стратегический анализ
- Критические решения
- Сложные задачи, где качество критично

**Стратегия**: Использовать только когда необходимо максимальное качество

---

## Автоматический выбор модели

AI Router автоматически выбирает модель на основе типа задачи:

```typescript
// Приоритет выбора:
1. Локальные модели (Ollama) - если доступны
2. DeepSeek - если Ollama недоступна
3. Gemini - для проверки (периодически)
4. GPT-5.1 - только для критических задач
```

### Маппинг задач на модели

| Тип задачи | Первичная модель | Fallback |
|-----------|------------------|----------|
| `code_generation` | `codellama` (Ollama) | `deepseek-coder-v3` |
| `code_optimization` | `codellama` (Ollama) | `deepseek-coder-v3` |
| `text_generation` | `llama3.1` (Ollama) | `deepseek-chat-v3` |
| `content_generation` | `deepseek-chat-v3` | `gpt-4o-mini` |
| `listing_generation` | `deepseek-chat-v3` | `gpt-4o-mini` |
| `product_planning` | `llama3.1` (Ollama) | `deepseek-chat-v3` |
| `complex_analysis` | `deepseek-reasoner-v1` | `gpt-5.1` |
| `architecture` | `gpt-5.1` | `claude-opus-4.1` |
| `strategic_analysis` | `gpt-5.1` | `deepseek-reasoner-v1` |
| `verification` | `gemini-2.0-flash` | `gpt-4o-mini` |
| `quality_check` | `gemini-2.0-flash` | `gpt-4o-mini` |

---

## Примеры использования

### Пример 1: Генерация кода

```bash
# Автоматический выбор: codellama (Ollama) → deepseek-coder-v3 (fallback)
curl -X POST https://your-project.supabase.co/functions/v1/ai-router \
  -H "Authorization: Bearer $SUPABASE_ANON_KEY" \
  -d '{
    "task_type": "code_generation",
    "prompt": "Создай функцию для парсинга JSON"
  }'
```

### Пример 2: Генерация листинга товара

```bash
# Автоматический выбор: deepseek-chat-v3
curl -X POST https://your-project.supabase.co/functions/v1/ai-router \
  -H "Authorization: Bearer $SUPABASE_ANON_KEY" \
  -d '{
    "task_type": "listing_generation",
    "prompt": "Создай описание товара для eBay"
  }'
```

### Пример 3: Архитектурное решение

```bash
# Автоматический выбор: gpt-5.1 (премиум)
curl -X POST https://your-project.supabase.co/functions/v1/ai-router \
  -H "Authorization: Bearer $SUPABASE_ANON_KEY" \
  -d '{
    "task_type": "architecture",
    "prompt": "Спроектируй архитектуру для системы обработки заказов"
  }'
```

### Пример 4: Проверка качества

```bash
# Автоматический выбор: gemini-2.0-flash
curl -X POST https://your-project.supabase.co/functions/v1/ai-router \
  -H "Authorization: Bearer $SUPABASE_ANON_KEY" \
  -d '{
    "task_type": "quality_check",
    "prompt": "Проверь качество этого текста: ..."
  }'
```

---

## Экономия средств

### Сравнение стоимости

| Задача | Старая модель (GPT-4o) | Новая модель | Экономия |
|--------|----------------------|--------------|----------|
| Генерация кода (1000 tokens) | $0.005 | Ollama (бесплатно) | 100% |
| Генерация листинга (2000 tokens) | $0.01 | DeepSeek ($0.00028) | 97% |
| Оптимизация кода (1500 tokens) | $0.0075 | DeepSeek ($0.00021) | 97% |
| Проверка качества (500 tokens) | $0.0025 | Gemini ($0.0000375) | 98.5% |
| Архитектура (3000 tokens) | $0.015 | GPT-5.1 ($0.015) | 0% (но лучше качество) |

### Ожидаемая экономия

- **Ежедневно**: ~$5-10 (при активном использовании)
- **Ежемесячно**: ~$150-300
- **Ежегодно**: ~$1800-3600

---

## Настройка

### Переменные окружения

```bash
# Ollama (локально, опционально)
OLLAMA_HOST=http://localhost:11434

# DeepSeek
DEEPSEEK_API_KEY=sk-...

# Google Gemini
GOOGLE_API_KEY=...

# OpenRouter (для GPT-5.1)
OPENROUTER_API_KEY=sk-...
OPENROUTER_REFERRER=https://github.com/your-repo

# OpenAI (fallback)
OPENAI_API_KEY=sk-...
```

### Приоритет моделей в конфигурации

Файл: `config/ai-models-config.json`

```json
{
  "task_model_mapping": {
    "code_generation": "ollama-codellama",
    "content_generation": "deepseek-chat-v3",
    "architecture": "gpt-5.1",
    "verification": "gemini-2.0-flash"
  }
}
```

---

## Мониторинг и метрики

Все запросы логируются в Supabase таблицу `ai_usage_metrics`:

- Модель использована
- Количество токенов
- Стоимость
- Тип задачи
- Успешность выполнения
- Время выполнения

### Просмотр метрик

```sql
-- Топ моделей по использованию
SELECT model_used, COUNT(*) as requests, SUM(cost) as total_cost
FROM ai_usage_metrics
WHERE created_at > NOW() - INTERVAL '7 days'
GROUP BY model_used
ORDER BY requests DESC;

-- Экономия по сравнению с GPT-4o
SELECT 
  SUM(CASE WHEN model_used LIKE 'deepseek%' THEN cost ELSE 0 END) as deepseek_cost,
  SUM(CASE WHEN model_used LIKE 'deepseek%' THEN tokens_used * 0.005 / 1000 ELSE 0 END) as gpt4o_cost,
  SUM(CASE WHEN model_used LIKE 'deepseek%' THEN tokens_used * 0.005 / 1000 - cost ELSE 0 END) as savings
FROM ai_usage_metrics
WHERE created_at > NOW() - INTERVAL '7 days';
```

---

## Рекомендации

1. **Всегда используйте AI Router** - не вызывайте модели напрямую
2. **Установите Ollama локально** - для максимальной экономии
3. **Используйте Gemini для проверки** - периодически проверяйте результаты
4. **GPT-5.1 только для критических задач** - не используйте для рутинных задач
5. **Мониторьте метрики** - отслеживайте использование и стоимость

---

## См. также

- `docs/AI_MODELS_OPTIMIZATION.md` - Детальная оптимизация
- `docs/WORKFLOW_MODEL_MIGRATION.md` - Миграция workflows
- `config/ai-models-config.json` - Конфигурация моделей
- `supabase/functions/ai-router/index.ts` - Код AI Router

---

**Последнее обновление**: 2025-01-20

