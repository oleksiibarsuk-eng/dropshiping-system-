# Оптимизация использования AI моделей

## Обзор

Документ описывает стратегию оптимизации использования AI моделей для экономии средств и повышения производительности системы дропшиппинга.

## Стратегия выбора моделей

### GPT-3.5-turbo (дешевая модель)
**Использование:**
- Планирование и генерация простых запросов
- Анализ структурированных данных
- Простая классификация
- Извлечение информации из текста

**Параметры:**
- `temperature`: 0.3-0.5 (для детерминированных задач)
- `maxTokens`: 500-800 (ограничение для экономии)
- **Стоимость**: ~$0.0005 за 1K tokens

**Примеры использования:**
- Планирование поиска продуктов (product-sourcing.json)
- Анализ дизайн-системы (figma-design-sync.json)
- Простая валидация данных

### GPT-4-turbo-preview (дорогая модель)
**Использование:**
- Генерация контента (листинги, описания)
- Сложная оптимизация кода
- Креативные задачи
- Критически важные решения

**Параметры:**
- `temperature`: 0.7 (для креативности)
- `maxTokens`: 1000-2500 (в зависимости от задачи)
- **Стоимость**: ~$0.01 за 1K tokens

**Примеры использования:**
- Генерация SEO-оптимизированных листингов (product-sourcing.json)
- Оптимизация кода агентов (cursor-ai-optimizer.json)

## Оптимизация промптов

### Принципы оптимизации

1. **Краткость**: Удаляйте лишние слова, используйте сокращения
2. **Структура**: Используйте четкую структуру для лучшего понимания
3. **Примеры**: Включайте минимальные примеры только когда необходимо
4. **Формат**: Указывайте точный формат ответа (JSON, список, и т.д.)

### Примеры оптимизации

**До (длинный промпт):**
```
You are a dropshipping product analyst powered by Cursor AI.

Task: Find profitable camera products from AutoDS suppliers.

Rules:
- Focus on brands: Sony, Canon, Fuji, Panasonic, Ricoh
- Avoid cheap brands (Nikon D3xxx series, generic Chinese)
- Target price range: 300-800 EUR
- Margin must be minimum 25%

Return ONLY a JSON array of search queries with metadata:
[
  {
    "query": "Sony A6400 mirrorless camera",
    "expected_price_range": [600, 700],
    "target_margin": 30,
    "priority": "high"
  }
]
```

**После (оптимизированный промпт):**
```
Dropshipping product analyst. Generate JSON array of search queries.

Rules:
- Brands: Sony, Canon, Fuji, Panasonic, Ricoh
- Avoid: Nikon D3xxx, generic Chinese
- Price: 300-800 EUR
- Margin: min 25%

Return ONLY JSON:
[{"query":"Sony A6400","expected_price_range":[600,700],"target_margin":30,"priority":"high"}]
```

**Экономия токенов**: ~40% (с ~200 до ~120 токенов)

## Порядок вызовов моделей

### Принцип: Сначала простые проверки, потом AI

1. **Валидация данных** (без AI)
   - Проверка формата
   - Базовые фильтры
   - Валидация бизнес-правил

2. **Простая AI обработка** (GPT-3.5)
   - Планирование
   - Классификация
   - Извлечение данных

3. **Сложная AI обработка** (GPT-4)
   - Генерация контента
   - Креативные задачи
   - Критически важные решения

### Пример workflow оптимизации

**Product Sourcing Workflow:**
```
1. Webhook Trigger
   ↓
2. Валидация входных данных (Function Node) - БЕЗ AI
   ↓
3. GPT-3.5: Планирование поиска (дешево)
   ↓
4. AutoDS API: Поиск продуктов
   ↓
5. Фильтрация по марже (Function Node) - БЕЗ AI
   ↓
6. GPT-4: Генерация листингов (дорого, но необходимо)
   ↓
7. Уведомление
```

## Настройки моделей

### GPT-3.5-turbo
```json
{
  "model": "gpt-3.5-turbo",
  "options": {
    "temperature": 0.3,
    "maxTokens": 500
  }
}
```

### GPT-4-turbo-preview
```json
{
  "model": "gpt-4-turbo-preview",
  "options": {
    "temperature": 0.7,
    "maxTokens": 1000
  }
}
```

## Кэширование результатов

### Когда использовать кэширование

1. **Повторяющиеся запросы**: Если один и тот же запрос может быть выполнен несколько раз
2. **Стабильные данные**: Если данные не меняются часто
3. **Дорогие операции**: GPT-4 вызовы, которые можно кэшировать

### Реализация кэширования

```javascript
// Пример кэширования в n8n Function Node
const cacheKey = `ai_${hash($json.input)}`;
const cached = await $supabase
  .from('ai_cache')
  .select('result')
  .eq('cache_key', cacheKey)
  .single();

if (cached) {
  return { json: cached.result };
}

// Вызов AI
const aiResult = await $openai.chat.completions.create(...);

// Сохранение в кэш
await $supabase
  .from('ai_cache')
  .insert({
    cache_key: cacheKey,
    result: aiResult,
    expires_at: new Date(Date.now() + 24 * 60 * 60 * 1000) // 24 часа
  });

return { json: aiResult };
```

## Мониторинг использования

### Метрики для отслеживания

1. **Количество токенов** на запрос
2. **Стоимость** каждого workflow
3. **Время выполнения** AI запросов
4. **Успешность** выполнения (rate of errors)

### Логирование в Supabase

```sql
CREATE TABLE ai_usage_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  workflow_name TEXT NOT NULL,
  model TEXT NOT NULL,
  input_tokens INTEGER,
  output_tokens INTEGER,
  cost DECIMAL(10, 4),
  execution_time_ms INTEGER,
  created_at TIMESTAMP DEFAULT NOW()
);
```

## Оценка экономии

### До оптимизации

**Product Sourcing Workflow:**
- Планирование (GPT-4): ~$0.05
- Генерация листинга (GPT-4): ~$0.10
- **Итого**: ~$0.15 на продукт

**Figma Design Sync:**
- Анализ (GPT-4): ~$0.08
- **Итого**: ~$0.08 на синхронизацию

### После оптимизации

**Product Sourcing Workflow:**
- Планирование (GPT-3.5): ~$0.002
- Генерация листинга (GPT-4): ~$0.08 (оптимизированный промпт)
- **Итого**: ~$0.082 на продукт

**Экономия**: ~45% ($0.15 → $0.082)

**Figma Design Sync:**
- Анализ (GPT-3.5): ~$0.004
- **Итого**: ~$0.004 на синхронизацию

**Экономия**: ~95% ($0.08 → $0.004)

## Рекомендации

1. **Всегда начинайте с GPT-3.5** для простых задач
2. **Используйте GPT-4 только когда необходимо** качество или креативность
3. **Оптимизируйте промпты** - удаляйте лишние слова
4. **Устанавливайте maxTokens** для ограничения расходов
5. **Кэшируйте результаты** повторяющихся запросов
6. **Мониторьте использование** через Supabase логи
7. **Тестируйте промпты** перед продакшеном

## Обновление workflows

Все workflows были обновлены согласно этой стратегии:

- ✅ `product-sourcing.json` - GPT-3.5 для планирования, GPT-4 для генерации
- ✅ `figma-design-sync.json` - GPT-3.5 для анализа
- ✅ `cursor-ai-optimizer.json` - GPT-4 с оптимизированным промптом

## См. также

- [SETUP_OPENAI.md](SETUP_OPENAI.md) - Настройка OpenAI API
- [CURSOR_AI_INTEGRATION.md](CURSOR_AI_INTEGRATION.md) - Интеграция Cursor AI
- [KB_TECH_DOCS.md](KB_TECH_DOCS.md) - Техническая документация


