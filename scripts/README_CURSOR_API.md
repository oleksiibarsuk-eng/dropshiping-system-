# Cursor API Client

Скрипт для работы с Cursor API с поддержкой ETag кэширования.

## Установка

Скрипт использует стандартные Node.js модули, дополнительные зависимости не требуются.

## Использование

### Базовое использование

```bash
node scripts/cursor_api_client.js \
  --endpoint analytics/team/dau \
  --api-key YOUR_API_KEY
```

### С указанием файла кэша

```bash
node scripts/cursor_api_client.js \
  --endpoint analytics/team/dau \
  --api-key YOUR_API_KEY \
  --cache-file .cache/cursor.json
```

### Без кэширования

```bash
node scripts/cursor_api_client.js \
  --endpoint analytics/team/dau \
  --api-key YOUR_API_KEY \
  --no-cache
```

## Опции

- `--endpoint <path>` - API endpoint (например: `analytics/team/dau`)
- `--api-key <key>` - Cursor API ключ
- `--cache-file <file>` - Файл для хранения ETag (по умолчанию: `.cursor-api-cache.json`)
- `--no-cache` - Отключить кэширование
- `--help, -h` - Показать справку

## Как работает ETag кэширование

1. **Первый запрос**: Отправляется обычный GET запрос, сервер возвращает данные и ETag в заголовке
2. **Сохранение ETag**: Скрипт сохраняет ETag в файл кэша
3. **Последующие запросы**: Скрипт добавляет заголовок `If-None-Match` с сохраненным ETag
4. **304 Not Modified**: Если данные не изменились, сервер возвращает 304, скрипт использует кэш

## Примеры ответов

### Успешный ответ с новыми данными

```
✅ Успешный ответ (200)
💾 Сохранен новый ETag: abc123xyz

📊 Данные:
{
  "dau": 150,
  "date": "2025-01-27"
}
```

### 304 Not Modified (данные не изменились)

```
✅ 304 Not Modified - данные не изменились
💡 Используются кэшированные данные
```

## Структура файла кэша

```json
{
  "analytics/team/dau": {
    "etag": "abc123xyz",
    "lastModified": "2025-01-27T10:30:00.000Z"
  }
}
```

## Безопасность

⚠️ **Важно**: Файл кэша `.cursor-api-cache.json` добавлен в `.gitignore` и не должен коммититься в репозиторий.

API ключ передается через параметр командной строки. Для production использования рекомендуется:

1. Использовать переменные окружения
2. Хранить API ключи в 1Password/Bitwarden
3. Не логировать API ключи

## Интеграция в n8n

Скрипт можно использовать в n8n через Execute Command node:

```javascript
// n8n Execute Command node
const endpoint = $json.endpoint || 'analytics/team/dau';
const apiKey = process.env.CURSOR_API_KEY;
const cacheFile = '.cache/cursor-api.json';

return {
  command: 'node',
  arguments: [
    'scripts/cursor_api_client.js',
    '--endpoint', endpoint,
    '--api-key', apiKey,
    '--cache-file', cacheFile
  ]
};
```

## См. также

- [CURSOR_AI_INTEGRATION.md](../docs/CURSOR_AI_INTEGRATION.md) - Полная документация по интеграции Cursor AI
- [api-integrations.mdc](../.cursor/rules/api-integrations.mdc) - Стандарты API интеграций

