# 🎨 Интеграция Cursor AI в Workflow Дропшиппинга

## Обзор

Cursor AI интегрируется в систему автоматизации дропшиппинга как инструмент для:

1. Генерации и оптимизации промптов для агентов
2. Разработки и отладки n8n workflows
3. Автоматического рефакторинга кода агентов
4. Анализа ошибок и предложений исправлений

## 🔧 Настройка Cursor AI

### Шаг 1: Установка Cursor AI

```bash
# Загрузить Cursor AI
# https://cursor.sh/

# Открыть проект
cursor /Users/admin/Documents/drop\ new/dropshiping-system--2
```

### Шаг 2: Конфигурация AI Rules

Cursor автоматически загружает правила из папки `.cursor/rules/`:

- `project-standards.mdc` - стандарты проекта
- `documentation.mdc` - правила документирования
- `api-integrations.mdc` - стандарты API интеграций
- `n8n-workflows.mdc` - правила n8n workflows
- `ai-agents.mdc` - правила работы с AI агентами
- `database.mdc` - правила работы с базой данных

### Шаг 3: Активация Memory Bank

Cursor AI автоматически использует Memory Bank для контекста:

```bash
# Memory Bank файлы в
docs/rules/memory-bank/
├── brief.md          # Описание проекта
├── context.md        # Текущий контекст
├── architecture.md   # Архитектура
├── tech.md           # Технологии
└── product.md        # Продукт
```

## 🤖 Cursor AI как Агент в n8n Workflow

### Архитектура интеграции

```yaml
Cursor AI Agent:
  Роль: Разработка, оптимизация и отладка агентов
  Функции:
    - Генерация промптов для AI агентов
    - Оптимизация n8n workflows
    - Автоматический рефакторинг кода
    - Анализ логов и ошибок
    - Предложения улучшений

  Workflow интеграция:
    Триггер: Webhook от n8n
    Вход: Код агента, логи, ошибки
    Обработка: Cursor AI API
    Выход: Оптимизированный код, исправления
```

### n8n Workflow: Cursor AI Agent для оптимизации

```javascript
// Node 1: Webhook Trigger - Получение запроса на оптимизацию
{
  "method": "POST",
  "path": "cursor-ai-optimize",
  "responseMode": "onReceived"
}

// Пример payload:
{
  "agent_name": "Pricing-Agent",
  "code": "const calculatePrice = (cost) => { return cost * 1.45; }",
  "error_logs": ["Price calculation failed for product X"],
  "optimization_request": "Make pricing more dynamic based on competitor data"
}
```

```javascript
// Node 2: Подготовка контекста для Cursor AI
const agentCode = $json.code;
const errorLogs = $json.error_logs;
const agentName = $json.agent_name;
const request = $json.optimization_request;

// Загрузить Memory Bank для контекста
const memoryBank = await $http.request({
  url: 'https://api.github.com/repos/your-repo/contents/docs/rules/memory-bank',
  headers: { 'Authorization': 'token YOUR_GITHUB_TOKEN' }
});

const context = {
  agent: agentName,
  current_code: agentCode,
  errors: errorLogs,
  request: request,
  memory_bank: memoryBank.data,
  project_rules: [
    'Follow russian_language.md for responses',
    'Document all changes per work_documentation_rule.md',
    'Update memory-bank after significant changes'
  ]
};

return { json: context };
```

```javascript
// Node 3: Вызов Cursor AI API (через OpenAI-compatible endpoint)
// Cursor AI может быть вызван через API или локально

// Вариант A: Через OpenAI API (если Cursor поддерживает)
const response = await $http.request({
  url: 'https://api.openai.com/v1/chat/completions',
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${process.env.OPENAI_API_KEY}`,
    'Content-Type': 'application/json'
  },
  body: {
    model: 'gpt-5.1', // или 'deepseek-coder-v3' для экономии
    messages: [
      {
        role: 'system',
        content: `You are Cursor AI integrated into dropshipping automation system.

Memory Bank Context:
${JSON.stringify($json.memory_bank, null, 2)}

Project Rules:
${$json.project_rules.join('\n')}

Your task: Optimize the agent code based on the request and fix any errors.
Always follow the project rules and document changes.`
      },
      {
        role: 'user',
        content: `Agent: ${$json.agent}

Current Code:
\`\`\`javascript
${$json.current_code}
\`\`\`

Errors:
${$json.errors.join('\n')}

Optimization Request:
${$json.request}

Please provide:
1. Optimized code
2. Explanation of changes
3. Updated documentation
4. Test cases`
      }
    ],
    temperature: 0.7,
    max_tokens: 2000
  }
});

return { json: response.data.choices[0].message.content };
```

```javascript
// Node 4: Парсинг ответа Cursor AI
const aiResponse = $json;

// Парсинг ответа
const codeMatch = aiResponse.match(/```javascript\n([\s\S]*?)\n```/);
const optimizedCode = codeMatch ? codeMatch[1] : null;

const explanationMatch = aiResponse.match(/Explanation:([\s\S]*?)(?=Updated Documentation:|Test Cases:|$)/);
const explanation = explanationMatch ? explanationMatch[1].trim() : '';

const documentationMatch = aiResponse.match(/Updated Documentation:([\s\S]*?)(?=Test Cases:|$)/);
const documentation = documentationMatch ? documentationMatch[1].trim() : '';

const testCasesMatch = aiResponse.match(/Test Cases:([\s\S]*?)$/);
const testCases = testCasesMatch ? testCasesMatch[1].trim() : '';

return {
  json: {
    optimized_code: optimizedCode,
    explanation: explanation,
    documentation: documentation,
    test_cases: testCases,
    timestamp: new Date().toISOString()
  }
};
```

```javascript
// Node 5: Создание Git Commit (автоматическое сохранение изменений)
const commitMessage = `feat: ${$json.agent} optimization by Cursor AI

${$json.explanation}

Changes:
- Optimized pricing algorithm
- Added competitor price monitoring
- Improved error handling

Generated by: Cursor AI Agent
Timestamp: ${$json.timestamp}`;

await $http.request({
  url: 'https://api.github.com/repos/your-repo/contents/agents/pricing-agent.js',
  method: 'PUT',
  headers: {
    'Authorization': 'token YOUR_GITHUB_TOKEN',
    'Content-Type': 'application/json'
  },
  body: {
    message: commitMessage,
    content: Buffer.from($json.optimized_code).toString('base64'),
    sha: 'CURRENT_FILE_SHA' // получить через GET запрос сначала
  }
});
```

```javascript
// Node 6: Обновление Memory Bank
const memoryBankUpdate = {
  file: 'docs/rules/memory-bank/context.md',
  content: `## Recent Changes (${new Date().toLocaleDateString('ru-RU')})

### ${$json.agent} Optimization
**By**: Cursor AI Agent
**Date**: ${$json.timestamp}

**Changes**:
${$json.explanation}

**Impact**:
- Improved performance
- Better error handling
- More dynamic pricing logic

**Next Steps**:
- Test in staging environment
- Monitor for 24 hours
- Deploy to production if stable

---

${EXISTING_CONTEXT_CONTENT}
`
};

await updateMemoryBank(memoryBankUpdate);
```

```javascript
// Node 7: Отправка уведомления через Telegram
const message = `
🤖 Cursor AI Agent завершил оптимизацию!

**Агент**: ${$json.agent}
**Время**: ${new Date($json.timestamp).toLocaleString('ru-RU')}

**Изменения**:
${$json.explanation}

**Документация**:
${$json.documentation}

**Тест-кейсы**:
${$json.test_cases}

✅ Код обновлен в репозитории
📝 Memory Bank обновлен

Проверить изменения: https://github.com/your-repo/commit/latest
`;

await $telegram.sendMessage({
  chat_id: process.env.TELEGRAM_CHAT_ID,
  text: message,
  parse_mode: 'Markdown',
  reply_markup: {
    inline_keyboard: [
      [
        {text: "✅ Одобрить", callback_data: `approve_${$json.timestamp}`},
        {text: "❌ Отклонить", callback_data: `reject_${$json.timestamp}`},
        {text: "📝 Изменить", callback_data: `modify_${$json.timestamp}`}
      ]
    ]
  }
});
```

## 🔄 Автоматические Workflow с Cursor AI

### 1. Ежедневная Оптимизация Промптов

```yaml
Schedule: Cron: 0 2 * * * (ежедневно в 2:00)

Workflow:
  1. Анализ логов за последние 24 часа
  2. Выявление неэффективных промптов
  3. Вызов Cursor AI для оптимизации
  4. A/B тестирование новых vs старых промптов
  5. Автоматическое внедрение если улучшение > 15%
```

### 2. Мониторинг Ошибок и Автофикс

```yaml
Trigger: Webhook on Error (от любого агента)

Workflow:
  1. Получение error logs + stack trace
  2. Cursor AI анализирует ошибку
  3. Генерация фикса
  4. Автоматическое тестирование
  5. Создание PR с исправлением
  6. Алерт в Telegram для одобрения
```

### 3. Генерация Новых Агентов

```yaml
Trigger: Manual (через Telegram команду)

Команда: /create_agent [agent_name] [description]

Workflow:
  1. Cursor AI получает описание нового агента
  2. Генерирует код на основе существующих паттернов
  3. Создает промпты
  4. Генерирует тесты
  5. Создает документацию
  6. Отправляет на ревью через Telegram
```

## Интеграция с проектом

### Использование Cursor Rules

Проект использует Cursor Rules в папке `.cursor/rules/`:

- **project-standards.mdc** - общие стандарты проекта (всегда применяются)
- **documentation.mdc** - правила документирования (применяются к markdown файлам)
- **api-integrations.mdc** - стандарты API интеграций (применяются к workflows и скриптам)
- **n8n-workflows.mdc** - правила n8n workflows (применяются к JSON файлам workflows)
- **ai-agents.mdc** - правила AI агентов и промптов (применяются к промптам)
- **database.mdc** - правила базы данных и Supabase (применяются к SQL и документации БД)

### Работа с Memory Bank

Memory Bank хранится в `docs/rules/memory-bank/` и используется для:

- Сохранения контекста проекта
- Отслеживания архитектурных решений
- Документирования технических деталей
- Хранения информации о продукте

### Автоматизация через n8n

Workflow для интеграции Cursor AI можно экспортировать из n8n и сохранить в `n8n-workflows/cursor-ai-optimizer.json`.

## 🔌 Cursor API для аналитики

Cursor предоставляет API для получения аналитических данных о команде и использовании.

### Настройка API ключа

1. Получите API ключ в настройках Cursor (Settings → API)
2. Сохраните ключ в хранилище секретов (1Password/Bitwarden)
3. Используйте переменную окружения `CURSOR_API_KEY`

### Использование ETag для кэширования

Cursor API поддерживает ETag для оптимизации запросов и снижения нагрузки:

```bash
# Первоначальный запрос
curl -X GET "https://api.cursor.com/analytics/team/dau" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -D headers.txt

# Ответ включает: ETag: "abc123xyz"

# Последующий запрос с ETag
curl -X GET "https://api.cursor.com/analytics/team/dau" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -H "If-None-Match: \"abc123xyz\""

# Возвращает 304 Not Modified, если данные не изменились
```

### Скрипт для работы с Cursor API

В проекте есть готовый скрипт `scripts/cursor_api_client.js` для работы с Cursor API:

```bash
# Базовое использование
node scripts/cursor_api_client.js \
  --endpoint analytics/team/dau \
  --api-key YOUR_API_KEY

# С указанием файла кэша
node scripts/cursor_api_client.js \
  --endpoint analytics/team/dau \
  --api-key YOUR_API_KEY \
  --cache-file .cache/cursor.json

# Без кэширования
node scripts/cursor_api_client.js \
  --endpoint analytics/team/dau \
  --api-key YOUR_API_KEY \
  --no-cache
```

### Интеграция в n8n Workflow

Пример использования Cursor API в n8n workflow:

```javascript
// Node: HTTP Request к Cursor API
const endpoint = 'analytics/team/dau';
const apiKey = process.env.CURSOR_API_KEY;

// Загрузить сохраненный ETag из предыдущего запроса
const cache = $json.cache || {};
const etag = cache[endpoint]?.etag;

const headers = {
  'Authorization': `Bearer ${apiKey}`,
  'Content-Type': 'application/json'
};

// Добавить If-None-Match, если есть ETag
if (etag) {
  headers['If-None-Match'] = `"${etag}"`;
}

const response = await $http.request({
  method: 'GET',
  url: `https://api.cursor.com/${endpoint}`,
  headers: headers,
  returnFullResponse: true
});

// Обработка ответа
if (response.statusCode === 304) {
  // Данные не изменились - использовать кэш
  return {
    json: {
      cached: true,
      data: cache[endpoint].data,
      message: '304 Not Modified - данные не изменились'
    }
  };
}

// Сохранить новый ETag и данные
const newEtag = response.headers['etag']?.replace(/^"|"$/g, '');
const data = response.body;

return {
  json: {
    cached: false,
    data: data,
    etag: newEtag,
    cache: {
      ...cache,
      [endpoint]: {
        etag: newEtag,
        data: data,
        lastModified: new Date().toISOString()
      }
    }
  }
};
```

### Доступные endpoints

- `analytics/team/dau` - Daily Active Users команды
- `analytics/team/mau` - Monthly Active Users команды
- `analytics/team/usage` - Статистика использования команды

> **Примечание**: Полный список endpoints доступен в документации Cursor API

### Лучшие практики

1. **Всегда используйте ETag** для аналитических endpoints
2. **Кэшируйте ETag** между запросами (в файле, БД или переменных workflow)
3. **Обрабатывайте 304 Not Modified** - используйте кэшированные данные
4. **Логируйте запросы** в Supabase для мониторинга
5. **Не храните API ключи** в коде - используйте переменные окружения

## См. также

- [SETUP_CURSOR_CLOUD_AGENTS_API.md](SETUP_CURSOR_CLOUD_AGENTS_API.md) - Настройка Cloud Agents API
- [SETUP_CURSOR_CLOUD.md](SETUP_CURSOR_CLOUD.md) - Настройка Cursor Cloud
- [AGENTS.md](../AGENTS.md) - Документация по AI агентам
- [KB_TECH_DOCS.md](KB_TECH_DOCS.md) - Техническая документация
- [SETUP_OPENAI.md](SETUP_OPENAI.md) - Настройка OpenAI API
- [SETUP_CODEX.md](SETUP_CODEX.md) - Настройка Codex в Cursor
- [SETUP_N8N.md](SETUP_N8N.md) - Настройка n8n
