/**
 * Cursor Cloud Agents API Client
 * 
 * Поддержка всех операций Cloud Agents API:
 * - Список агентов
 * - Статус агента
 * - История разговора
 * - Запуск нового агента
 * - Добавление follow-up
 * - Удаление агента
 * - Информация об API ключе
 * - Список моделей
 * - Список репозиториев
 * 
 * Использование:
 *   node cursor_cloud_agents_api.js --action list --api-key YOUR_API_KEY
 *   node cursor_cloud_agents_api.js --action status --agent-id bc_abc123 --api-key YOUR_API_KEY
 *   node cursor_cloud_agents_api.js --action create --api-key YOUR_API_KEY --repository https://github.com/... --prompt "Add README"
 */

const https = require('https');
const { URL } = require('url');

// Базовый URL API
const API_BASE_URL = 'https://api.cursor.com';

// Парсинг аргументов командной строки
function parseArgs() {
  const args = process.argv.slice(2);
  const config = {
    action: null,
    apiKey: null,
    agentId: null,
    repository: null,
    ref: 'main',
    prompt: null,
    branchName: null,
    autoCreatePr: false,
    model: null,
    limit: null,
    cursor: null,
    format: 'pretty' // 'pretty' или 'json'
  };

  for (let i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--action':
        config.action = args[++i];
        break;
      case '--api-key':
        config.apiKey = args[++i];
        break;
      case '--agent-id':
        config.agentId = args[++i];
        break;
      case '--repository':
        config.repository = args[++i];
        break;
      case '--ref':
        config.ref = args[++i];
        break;
      case '--prompt':
        config.prompt = args[++i];
        break;
      case '--branch-name':
        config.branchName = args[++i];
        break;
      case '--auto-create-pr':
        config.autoCreatePr = true;
        break;
      case '--model':
        config.model = args[++i];
        break;
      case '--limit':
        config.limit = parseInt(args[++i]);
        break;
      case '--cursor':
        config.cursor = args[++i];
        break;
      case '--format':
        config.format = args[++i];
        break;
      case '--help':
      case '-h':
        showHelp();
        process.exit(0);
        break;
    }
  }

  // Валидация обязательных параметров
  if (!config.apiKey) {
    console.error('❌ Ошибка: требуется --api-key');
    console.error('Используйте --help для справки');
    process.exit(1);
  }

  if (!config.action) {
    console.error('❌ Ошибка: требуется --action');
    console.error('Используйте --help для справки');
    process.exit(1);
  }

  // Валидация специфичных для действия параметров
  if (['status', 'conversation', 'followup', 'delete'].includes(config.action) && !config.agentId) {
    console.error(`❌ Ошибка: для действия '${config.action}' требуется --agent-id`);
    process.exit(1);
  }

  if (config.action === 'create') {
    if (!config.repository) {
      console.error('❌ Ошибка: для создания агента требуется --repository');
      process.exit(1);
    }
    if (!config.prompt) {
      console.error('❌ Ошибка: для создания агента требуется --prompt');
      process.exit(1);
    }
  }

  return config;
}

// Показать справку
function showHelp() {
  console.log(`
Cursor Cloud Agents API Client

Использование:
  node cursor_cloud_agents_api.js [опции]

Действия (--action):
  list          - Получить список агентов
  status        - Получить статус агента (требуется --agent-id)
  conversation  - Получить историю разговора (требуется --agent-id)
  create        - Запустить нового агента (требуется --repository, --prompt)
  followup      - Добавить follow-up инструкцию (требуется --agent-id, --prompt)
  delete        - Удалить агента (требуется --agent-id)
  me            - Получить информацию об API ключе
  models        - Получить список доступных моделей
  repositories  - Получить список GitHub репозиториев

Общие опции:
  --api-key <key>        Cursor Cloud Agents API ключ (обязательно)
  --format <format>      Формат вывода: 'pretty' (по умолчанию) или 'json'

Опции для list:
  --limit <number>       Количество агентов (по умолчанию: 20, макс: 100)
  --cursor <string>       Курсор пагинации

Опции для create:
  --repository <url>      URL GitHub репозитория (обязательно)
  --ref <branch>          Ветка или тег (по умолчанию: main)
  --prompt <text>         Инструкция для агента (обязательно)
  --branch-name <name>    Имя ветки для изменений
  --auto-create-pr        Автоматически создать Pull Request
  --model <name>          Модель для использования

Опции для followup:
  --prompt <text>         Follow-up инструкция (обязательно)

Примеры:
  # Список агентов
  node cursor_cloud_agents_api.js --action list --api-key YOUR_API_KEY

  # Статус агента
  node cursor_cloud_agents_api.js --action status --agent-id bc_abc123 --api-key YOUR_API_KEY

  # Запуск нового агента
  node cursor_cloud_agents_api.js --action create \\
    --api-key YOUR_API_KEY \\
    --repository https://github.com/your-org/your-repo \\
    --ref main \\
    --prompt "Add README.md with installation instructions" \\
    --branch-name feature/add-readme \\
    --auto-create-pr

  # Добавить follow-up
  node cursor_cloud_agents_api.js --action followup \\
    --agent-id bc_abc123 \\
    --api-key YOUR_API_KEY \\
    --prompt "Also add troubleshooting section"

  # JSON формат вывода
  node cursor_cloud_agents_api.js --action status \\
    --agent-id bc_abc123 \\
    --api-key YOUR_API_KEY \\
    --format json
  `);
}

// Создание Basic Auth заголовка
function createBasicAuth(apiKey) {
  // Basic Auth: base64(API_KEY:)
  const authString = `${apiKey}:`;
  return Buffer.from(authString).toString('base64');
}

// Выполнение HTTP запроса
function makeRequest(method, endpoint, apiKey, body = null, queryParams = {}) {
  return new Promise((resolve, reject) => {
    const url = new URL(`${API_BASE_URL}${endpoint}`);
    
    // Добавляем query параметры
    Object.entries(queryParams).forEach(([key, value]) => {
      if (value !== null && value !== undefined) {
        url.searchParams.append(key, value);
      }
    });

    const auth = createBasicAuth(apiKey);
    
    const options = {
      hostname: url.hostname,
      path: url.pathname + url.search,
      method: method,
      headers: {
        'Authorization': `Basic ${auth}`,
        'User-Agent': 'Cursor-Cloud-Agents-API-Client/1.0'
      }
    };

    // Добавляем Content-Type для POST/PUT запросов
    if (body && (method === 'POST' || method === 'PUT')) {
      options.headers['Content-Type'] = 'application/json';
    }

    const req = https.request(options, (res) => {
      let data = '';

      res.on('data', (chunk) => {
        data += chunk;
      });

      res.on('end', () => {
        const result = {
          statusCode: res.statusCode,
          headers: res.headers,
          data: null
        };

        // Парсим JSON ответ
        if (data) {
          try {
            result.data = JSON.parse(data);
          } catch (e) {
            result.data = data;
          }
        }

        // Обработка ошибок
        if (res.statusCode >= 400) {
          result.error = result.data;
        }

        resolve(result);
      });
    });

    req.on('error', (error) => {
      reject(error);
    });

    // Отправляем body для POST/PUT запросов
    if (body) {
      req.write(JSON.stringify(body));
    }

    req.end();
  });
}

// Обработка ответа
function handleResponse(response, format = 'pretty') {
  if (response.statusCode >= 200 && response.statusCode < 300) {
    if (format === 'json') {
      console.log(JSON.stringify(response.data, null, 2));
    } else {
      console.log(`✅ Успешный ответ (${response.statusCode})`);
      console.log('\n📊 Данные:');
      console.log(JSON.stringify(response.data, null, 2));
    }
    return response.data;
  } else {
    console.error(`❌ Ошибка (${response.statusCode}):`);
    if (format === 'json') {
      console.error(JSON.stringify(response.error || 'Неизвестная ошибка', null, 2));
    } else {
      console.error(response.error || 'Неизвестная ошибка');
    }
    process.exit(1);
  }
}

// Основная функция
async function main() {
  const config = parseArgs();

  try {
    let response;

    switch (config.action) {
      case 'list':
        console.log('📋 Получение списка агентов...\n');
        const queryParams = {};
        if (config.limit) queryParams.limit = config.limit;
        if (config.cursor) queryParams.cursor = config.cursor;
        response = await makeRequest('GET', '/v0/agents', config.apiKey, null, queryParams);
        handleResponse(response, config.format);
        break;

      case 'status':
        console.log(`📊 Получение статуса агента ${config.agentId}...\n`);
        response = await makeRequest('GET', `/v0/agents/${config.agentId}`, config.apiKey);
        handleResponse(response, config.format);
        break;

      case 'conversation':
        console.log(`💬 Получение истории разговора агента ${config.agentId}...\n`);
        response = await makeRequest('GET', `/v0/agents/${config.agentId}/conversation`, config.apiKey);
        handleResponse(response, config.format);
        break;

      case 'create':
        console.log('🚀 Запуск нового агента...\n');
        const createBody = {
          prompt: {
            text: config.prompt
          },
          source: {
            repository: config.repository,
            ref: config.ref
          },
          target: {}
        };

        if (config.branchName) {
          createBody.target.branchName = config.branchName;
        }
        if (config.autoCreatePr) {
          createBody.target.autoCreatePr = true;
        }
        if (config.model) {
          createBody.model = config.model;
        }

        response = await makeRequest('POST', '/v0/agents', config.apiKey, createBody);
        handleResponse(response, config.format);
        break;

      case 'followup':
        console.log(`➕ Добавление follow-up инструкции к агенту ${config.agentId}...\n`);
        if (!config.prompt) {
          console.error('❌ Ошибка: требуется --prompt для follow-up');
          process.exit(1);
        }
        const followupBody = {
          prompt: {
            text: config.prompt
          }
        };
        response = await makeRequest('POST', `/v0/agents/${config.agentId}/followup`, config.apiKey, followupBody);
        handleResponse(response, config.format);
        break;

      case 'delete':
        console.log(`🗑️  Удаление агента ${config.agentId}...\n`);
        response = await makeRequest('DELETE', `/v0/agents/${config.agentId}`, config.apiKey);
        handleResponse(response, config.format);
        break;

      case 'me':
        console.log('👤 Получение информации об API ключе...\n');
        response = await makeRequest('GET', '/v0/me', config.apiKey);
        handleResponse(response, config.format);
        break;

      case 'models':
        console.log('🤖 Получение списка доступных моделей...\n');
        response = await makeRequest('GET', '/v0/models', config.apiKey);
        handleResponse(response, config.format);
        break;

      case 'repositories':
        console.log('📦 Получение списка GitHub репозиториев...\n');
        console.log('⚠️  Внимание: этот эндпоинт имеет строгие лимиты (1 запрос/минуту)\n');
        response = await makeRequest('GET', '/v0/repositories', config.apiKey);
        handleResponse(response, config.format);
        break;

      default:
        console.error(`❌ Неизвестное действие: ${config.action}`);
        console.error('Используйте --help для справки');
        process.exit(1);
    }
  } catch (error) {
    console.error('❌ Ошибка при выполнении запроса:');
    console.error(error.message);
    process.exit(1);
  }
}

// Запуск
if (require.main === module) {
  main();
}

module.exports = { makeRequest, createBasicAuth };

