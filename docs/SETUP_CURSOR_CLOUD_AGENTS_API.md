# ☁️ Настройка Cursor Cloud Agents API

## Обзор

Cursor Cloud Agents API позволяет программно запускать и управлять облачными агентами, которые работают с вашими репозиториями.

**Основные возможности:**
- Запуск новых облачных агентов
- Получение статуса агентов
- Просмотр истории разговоров с агентами
- Добавление follow-up инструкций
- Удаление агентов
- Получение списка доступных моделей
- Получение списка GitHub репозиториев

## 1. Получение API ключа

### Шаг 1: Вход в Cursor Dashboard

1. Откройте [Cursor Dashboard](https://cursor.com/settings)
2. Войдите в свой аккаунт
3. Перейдите в раздел **"API Keys"** или **"Settings → API"**

### Шаг 2: Создание API ключа

1. Нажмите **"Create API Key"** или **"Generate New Key"**
2. Укажите название ключа (например: "Production API Key")
3. Скопируйте созданный ключ (он будет показан только один раз!)

### Шаг 3: Сохранение ключа в хранилище секретов

⚠️ **Важно**: Никогда не коммитьте API ключи в репозиторий!

```bash
# Сохранение в Bitwarden (рекомендуется)
bw create item \
  --organizationid YOUR_ORG_ID \
  --collectionid YOUR_COLLECTION_ID \
  --template login \
  --name "Cursor Cloud Agents API Key" \
  --username "api-key" \
  --password "YOUR_API_KEY" \
  --url "https://cursor.com/settings"

# Или используйте скрипт
./scripts/save_cursor_api_key_to_bitwarden.sh
```

### Шаг 4: Настройка переменной окружения

```bash
# Добавьте в .env файл (не коммитьте!)
export CURSOR_CLOUD_AGENTS_API_KEY="YOUR_API_KEY"

# Или загрузите из Bitwarden
export CURSOR_CLOUD_AGENTS_API_KEY=$(bw get password "Cursor Cloud Agents API Key")
```

## 2. Аутентификация

Cloud Agents API использует **Basic Authentication** (не Bearer token!).

### Формат аутентификации

```bash
# Basic Auth формат: -u API_KEY:
curl --request GET \
  --url https://api.cursor.com/v0/agents \
  -u YOUR_API_KEY:
```

**Важно**: После API ключа идет двоеточие `:`, но пароль пустой.

### В скриптах

```javascript
// Node.js пример
const apiKey = process.env.CURSOR_CLOUD_AGENTS_API_KEY;
const auth = Buffer.from(`${apiKey}:`).toString('base64');

const response = await fetch('https://api.cursor.com/v0/agents', {
  headers: {
    'Authorization': `Basic ${auth}`
  }
});
```

## 3. Основные эндпоинты

### 3.1. Список агентов

Получить список всех облачных агентов:

```bash
curl --request GET \
  --url https://api.cursor.com/v0/agents \
  -u YOUR_API_KEY:
```

**Параметры запроса:**
- `limit` (optional, number) - Количество агентов для возврата. По умолчанию: 20, Максимум: 100
- `cursor` (optional, string) - Курсор пагинации из предыдущего ответа

**Пример ответа:**

```json
{
  "agents": [
    {
      "id": "bc_abc123",
      "name": "Add README Documentation",
      "status": "FINISHED",
      "source": {
        "repository": "https://github.com/your-org/your-repo",
        "ref": "main"
      },
      "target": {
        "branchName": "cursor/add-readme-1234",
        "url": "https://cursor.com/agents?id=bc_abc123",
        "prUrl": "https://github.com/your-org/your-repo/pull/1234",
        "autoCreatePr": false,
        "openAsCursorGithubApp": false,
        "skipReviewerRequest": false
      },
      "summary": "Added README.md with installation instructions and usage examples",
      "createdAt": "2024-01-15T10:30:00Z"
    }
  ],
  "nextCursor": "bc_ghi789"
}
```

### 3.2. Статус агента

Получить текущий статус и результаты агента:

```bash
curl --request GET \
  --url https://api.cursor.com/v0/agents/bc_abc123 \
  -u YOUR_API_KEY:
```

**Параметры пути:**
- `id` (required, string) - Уникальный идентификатор агента (например: `bc_abc123`)

**Возможные статусы:**
- `CREATING` - Агент создается
- `RUNNING` - Агент работает
- `FINISHED` - Агент завершил работу
- `FAILED` - Агент завершился с ошибкой
- `CANCELLED` - Агент был отменен

**Пример ответа:**

```json
{
  "id": "bc_abc123",
  "name": "Add README Documentation",
  "status": "FINISHED",
  "source": {
    "repository": "https://github.com/your-org/your-repo",
    "ref": "main"
  },
  "target": {
    "branchName": "cursor/add-readme-1234",
    "url": "https://cursor.com/agents?id=bc_abc123",
    "prUrl": "https://github.com/your-org/your-repo/pull/1234",
    "autoCreatePr": false,
    "openAsCursorGithubApp": false,
    "skipReviewerRequest": false
  },
  "summary": "Added README.md with installation instructions and usage examples",
  "createdAt": "2024-01-15T10:30:00Z"
}
```

### 3.3. История разговора агента

Получить историю разговора с агентом:

```bash
curl --request GET \
  --url https://api.cursor.com/v0/agents/bc_abc123/conversation \
  -u YOUR_API_KEY:
```

**Пример ответа:**

```json
{
  "id": "bc_abc123",
  "messages": [
    {
      "id": "msg_001",
      "type": "user_message",
      "text": "Add a README.md file with installation instructions"
    },
    {
      "id": "msg_002",
      "type": "assistant_message",
      "text": "I'll help you create a comprehensive README.md file..."
    }
  ]
}
```

### 3.4. Запуск нового агента

Запустить нового облачного агента:

```bash
curl --request POST \
  --url https://api.cursor.com/v0/agents \
  -u YOUR_API_KEY: \
  --header 'Content-Type: application/json' \
  --data '{
    "prompt": {
      "text": "Add a README.md file with installation instructions"
    },
    "source": {
      "repository": "https://github.com/your-org/your-repo",
      "ref": "main"
    },
    "target": {
      "autoCreatePr": true,
      "branchName": "feature/add-readme"
    }
  }'
```

**Параметры запроса:**
- `prompt.text` (required, string) - Текст инструкции для агента
- `prompt.images` (optional, array) - Массив изображений (максимум 5)
- `source.repository` (required, string) - URL репозитория GitHub
- `source.ref` (required, string) - Ветка или тег (например: `main`, `develop`)
- `target.branchName` (optional, string) - Имя ветки для создания изменений
- `target.autoCreatePr` (optional, boolean) - Автоматически создать Pull Request
- `model` (optional, string) - Модель для использования (см. `/v0/models`)

### 3.5. Добавление follow-up инструкции

Добавить дополнительную инструкцию к существующему агенту:

```bash
curl --request POST \
  --url https://api.cursor.com/v0/agents/bc_abc123/followup \
  -u YOUR_API_KEY: \
  --header 'Content-Type: application/json' \
  --data '{
    "prompt": {
      "text": "Also add a section about troubleshooting"
    }
  }'
```

### 3.6. Удаление агента

Удалить облачного агента (действие необратимо):

```bash
curl --request DELETE \
  --url https://api.cursor.com/v0/agents/bc_abc123 \
  -u YOUR_API_KEY:
```

### 3.7. Информация об API ключе

Получить информацию об используемом API ключе:

```bash
curl --request GET \
  --url https://api.cursor.com/v0/me \
  -u YOUR_API_KEY:
```

**Пример ответа:**

```json
{
  "apiKeyName": "Production API Key",
  "createdAt": "2024-01-15T10:30:00Z",
  "userEmail": "developer@example.com"
}
```

### 3.8. Список доступных моделей

Получить список рекомендуемых моделей для облачных агентов:

```bash
curl --request GET \
  --url https://api.cursor.com/v0/models \
  -u YOUR_API_KEY:
```

**Пример ответа:**

```json
{
  "models": [
    "claude-4-sonnet-thinking",
    "o3",
    "claude-4-opus-thinking"
  ]
}
```

### 3.9. Список GitHub репозиториев

⚠️ **Внимание**: Этот эндпоинт имеет очень строгие лимиты:
- **1 запрос / пользователь / минута**
- **30 запросов / пользователь / час**
- Запрос может занимать десятки секунд для пользователей с большим количеством репозиториев

```bash
curl --request GET \
  --url https://api.cursor.com/v0/repositories \
  -u YOUR_API_KEY:
```

**Пример ответа:**

```json
{
  "repositories": [
    {
      "owner": "your-org",
      "name": "your-repo",
      "repository": "https://github.com/your-org/your-repo"
    }
  ]
}
```

## 4. Использование скрипта

В проекте есть скрипт `scripts/cursor_cloud_agents_api.js` для работы с Cloud Agents API:

### Получить список агентов

```bash
node scripts/cursor_cloud_agents_api.js \
  --action list \
  --api-key YOUR_API_KEY
```

### Получить статус агента

```bash
node scripts/cursor_cloud_agents_api.js \
  --action status \
  --agent-id bc_abc123 \
  --api-key YOUR_API_KEY
```

### Запустить нового агента

```bash
node scripts/cursor_cloud_agents_api.js \
  --action create \
  --api-key YOUR_API_KEY \
  --repository https://github.com/your-org/your-repo \
  --ref main \
  --prompt "Add README.md with installation instructions" \
  --branch-name feature/add-readme \
  --auto-create-pr
```

### Получить историю разговора

```bash
node scripts/cursor_cloud_agents_api.js \
  --action conversation \
  --agent-id bc_abc123 \
  --api-key YOUR_API_KEY
```

### Добавить follow-up

```bash
node scripts/cursor_cloud_agents_api.js \
  --action followup \
  --agent-id bc_abc123 \
  --api-key YOUR_API_KEY \
  --prompt "Also add troubleshooting section"
```

### Удалить агента

```bash
node scripts/cursor_cloud_agents_api.js \
  --action delete \
  --agent-id bc_abc123 \
  --api-key YOUR_API_KEY
```

## 5. Интеграция в n8n Workflow

### Пример: Мониторинг статуса агента

```javascript
// n8n HTTP Request node
const agentId = $json.agentId;
const apiKey = process.env.CURSOR_CLOUD_AGENTS_API_KEY;

return {
  method: 'GET',
  url: `https://api.cursor.com/v0/agents/${agentId}`,
  authentication: {
    type: 'basicAuth',
    properties: {
      user: apiKey,
      password: ''
    }
  }
};
```

### Пример: Запуск агента при событии

```javascript
// n8n HTTP Request node для запуска агента
const repository = $json.repository;
const prompt = $json.prompt;
const apiKey = process.env.CURSOR_CLOUD_AGENTS_API_KEY;

return {
  method: 'POST',
  url: 'https://api.cursor.com/v0/agents',
  authentication: {
    type: 'basicAuth',
    properties: {
      user: apiKey,
      password: ''
    }
  },
  body: {
    prompt: {
      text: prompt
    },
    source: {
      repository: repository,
      ref: 'main'
    },
    target: {
      autoCreatePr: true,
      branchName: `cursor/auto-${Date.now()}`
    }
  },
  options: {
    headers: {
      'Content-Type': 'application/json'
    }
  }
};
```

## 6. Rate Limits и Best Practices

### Rate Limits

- **Стандартные эндпоинты**: Обычно 60 запросов/минуту
- **`/v0/repositories`**: 1 запрос/минуту, 30 запросов/час
- При превышении лимита возвращается `429 Too Many Requests`

### Best Practices

1. **Кэширование**: Кэшируйте результаты запросов статуса агентов
2. **Retry с exponential backoff**: При 429 ошибках используйте экспоненциальную задержку
3. **Polling**: Для мониторинга статуса используйте интервал не менее 5 секунд
4. **Обработка ошибок**: Всегда обрабатывайте ошибки и логируйте их в Supabase

### Пример обработки rate limits

```javascript
async function makeRequestWithRetry(url, options, maxRetries = 3) {
  for (let i = 0; i < maxRetries; i++) {
    try {
      const response = await fetch(url, options);
      
      if (response.status === 429) {
        const retryAfter = parseInt(response.headers.get('Retry-After') || '60');
        const delay = Math.min(retryAfter * 1000 * Math.pow(2, i), 300000); // Макс 5 минут
        console.log(`Rate limit exceeded, waiting ${delay}ms...`);
        await new Promise(resolve => setTimeout(resolve, delay));
        continue;
      }
      
      return response;
    } catch (error) {
      if (i === maxRetries - 1) throw error;
      await new Promise(resolve => setTimeout(resolve, 1000 * Math.pow(2, i)));
    }
  }
}
```

## 7. Безопасность

### Хранение API ключей

⚠️ **Никогда не коммитьте API ключи в репозиторий!**

1. Используйте переменные окружения
2. Храните ключи в Bitwarden/1Password
3. Используйте `.env` файлы (добавлены в `.gitignore`)
4. Не логируйте API ключи

### Проверка перед коммитом

```bash
# Проверка на наличие API ключей в коде
git diff --cached | grep -i "cursor.*api.*key" || echo "OK"
```

## 8. Устранение проблем

### Ошибка 401 Unauthorized

**Причина**: Неверный API ключ или неправильный формат аутентификации

**Решение**:
1. Проверьте правильность API ключа
2. Убедитесь, что используете Basic Auth (не Bearer)
3. Формат: `Authorization: Basic BASE64(API_KEY:)`

### Ошибка 404 Not Found

**Причина**: Агент не найден или был удален

**Решение**:
1. Проверьте правильность ID агента
2. Убедитесь, что агент не был удален

### Ошибка 429 Too Many Requests

**Причина**: Превышен лимит запросов

**Решение**:
1. Увеличьте интервал между запросами
2. Используйте кэширование
3. Реализуйте retry с exponential backoff

### Агент не запускается

**Причина**: Неверные параметры запроса

**Решение**:
1. Проверьте формат URL репозитория
2. Убедитесь, что ветка существует
3. Проверьте права доступа к репозиторию

## 9. Примеры использования

### Мониторинг статуса агента

```bash
#!/bin/bash
# scripts/monitor_agent.sh

AGENT_ID="bc_abc123"
API_KEY=$(bw get password "Cursor Cloud Agents API Key")

while true; do
  STATUS=$(node scripts/cursor_cloud_agents_api.js \
    --action status \
    --agent-id "$AGENT_ID" \
    --api-key "$API_KEY" \
    --format json | jq -r '.status')
  
  echo "Agent status: $STATUS"
  
  if [ "$STATUS" = "FINISHED" ] || [ "$STATUS" = "FAILED" ]; then
    echo "Agent completed with status: $STATUS"
    break
  fi
  
  sleep 10
done
```

### Автоматический запуск агента для рефакторинга

```bash
#!/bin/bash
# scripts/auto_refactor.sh

REPO="https://github.com/your-org/your-repo"
PROMPT="Refactor authentication module to use dependency injection"
API_KEY=$(bw get password "Cursor Cloud Agents API Key")

AGENT_ID=$(node scripts/cursor_cloud_agents_api.js \
  --action create \
  --api-key "$API_KEY" \
  --repository "$REPO" \
  --ref main \
  --prompt "$PROMPT" \
  --branch-name "refactor/auth-di" \
  --auto-create-pr \
  --format json | jq -r '.id')

echo "Agent started: $AGENT_ID"
echo "Monitor at: https://cursor.com/agents?id=$AGENT_ID"
```

## См. также

- [SETUP_CURSOR_CLOUD.md](SETUP_CURSOR_CLOUD.md) - Настройка Cursor Cloud
- [CURSOR_AI_INTEGRATION.md](CURSOR_AI_INTEGRATION.md) - Интеграция Cursor AI
- [SECRETS_MANAGEMENT.md](SECRETS_MANAGEMENT.md) - Управление секретами
- [api-integrations.mdc](../.cursor/rules/api-integrations.mdc) - Стандарты API интеграций

## Полезные ссылки

- [Cursor Cloud Agents API Documentation](https://cursor.com/docs/cloud-agent/api/endpoints)
- [Cursor Dashboard](https://cursor.com/settings)
- [OpenAPI Specification](https://cursor.com/docs-static/cloud-agents-openapi.yaml)

