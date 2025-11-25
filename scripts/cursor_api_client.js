/**
 * Cursor API Client с поддержкой ETag кэширования
 * 
 * Использование:
 *   node cursor_api_client.js --endpoint analytics/team/dau --api-key YOUR_API_KEY
 * 
 * Опции:
 *   --endpoint    - API endpoint (например: analytics/team/dau)
 *   --api-key     - Cursor API ключ
 *   --cache-file  - Файл для хранения ETag (по умолчанию: .cursor-api-cache.json)
 *   --no-cache    - Отключить кэширование
 */

const https = require('https');
const fs = require('fs');
const path = require('path');

// Парсинг аргументов командной строки
function parseArgs() {
  const args = process.argv.slice(2);
  const config = {
    endpoint: null,
    apiKey: null,
    cacheFile: '.cursor-api-cache.json',
    useCache: true
  };

  for (let i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--endpoint':
        config.endpoint = args[++i];
        break;
      case '--api-key':
        config.apiKey = args[++i];
        break;
      case '--cache-file':
        config.cacheFile = args[++i];
        break;
      case '--no-cache':
        config.useCache = false;
        break;
      case '--help':
      case '-h':
        console.log(`
Cursor API Client с поддержкой ETag кэширования

Использование:
  node cursor_api_client.js [опции]

Опции:
  --endpoint <path>     API endpoint (например: analytics/team/dau)
  --api-key <key>       Cursor API ключ
  --cache-file <file>   Файл для хранения ETag (по умолчанию: .cursor-api-cache.json)
  --no-cache            Отключить кэширование
  --help, -h            Показать эту справку

Примеры:
  node cursor_api_client.js --endpoint analytics/team/dau --api-key YOUR_API_KEY
  node cursor_api_client.js --endpoint analytics/team/dau --api-key YOUR_API_KEY --cache-file .cache/cursor.json
        `);
        process.exit(0);
        break;
    }
  }

  if (!config.endpoint || !config.apiKey) {
    console.error('Ошибка: требуется --endpoint и --api-key');
    console.error('Используйте --help для справки');
    process.exit(1);
  }

  return config;
}

// Загрузка кэша ETag из файла
function loadCache(cacheFile) {
  try {
    if (fs.existsSync(cacheFile)) {
      const data = fs.readFileSync(cacheFile, 'utf8');
      return JSON.parse(data);
    }
  } catch (error) {
    console.warn(`Предупреждение: не удалось загрузить кэш из ${cacheFile}:`, error.message);
  }
  return {};
}

// Сохранение ETag в кэш
function saveCache(cacheFile, endpoint, etag) {
  try {
    const cache = loadCache(cacheFile);
    cache[endpoint] = {
      etag: etag,
      lastModified: new Date().toISOString()
    };
    
    // Создаем директорию, если её нет
    const dir = path.dirname(cacheFile);
    if (dir && !fs.existsSync(dir)) {
      fs.mkdirSync(dir, { recursive: true });
    }
    
    fs.writeFileSync(cacheFile, JSON.stringify(cache, null, 2), 'utf8');
  } catch (error) {
    console.warn(`Предупреждение: не удалось сохранить кэш в ${cacheFile}:`, error.message);
  }
}

// Выполнение HTTP запроса
function makeRequest(endpoint, apiKey, etag = null) {
  return new Promise((resolve, reject) => {
    const url = `https://api.cursor.com/${endpoint}`;
    const urlObj = new URL(url);
    
    const options = {
      hostname: urlObj.hostname,
      path: urlObj.pathname + urlObj.search,
      method: 'GET',
      headers: {
        'Authorization': `Bearer ${apiKey}`,
        'User-Agent': 'Cursor-API-Client/1.0'
      }
    };

    // Добавляем If-None-Match заголовок, если есть ETag
    if (etag) {
      options.headers['If-None-Match'] = `"${etag}"`;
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

        // Обработка 304 Not Modified
        if (res.statusCode === 304) {
          result.cached = true;
          result.message = 'Данные не изменились (304 Not Modified)';
          resolve(result);
          return;
        }

        // Обработка успешного ответа
        if (res.statusCode >= 200 && res.statusCode < 300) {
          try {
            result.data = JSON.parse(data);
          } catch (e) {
            result.data = data;
          }
        } else {
          result.error = data;
        }

        resolve(result);
      });
    });

    req.on('error', (error) => {
      reject(error);
    });

    req.end();
  });
}

// Основная функция
async function main() {
  const config = parseArgs();
  
  console.log(`📡 Запрос к Cursor API: ${config.endpoint}`);
  console.log(`💾 Кэш: ${config.useCache ? config.cacheFile : 'отключен'}\n`);

  let etag = null;
  
  // Загружаем ETag из кэша, если кэширование включено
  if (config.useCache) {
    const cache = loadCache(config.cacheFile);
    if (cache[config.endpoint]) {
      etag = cache[config.endpoint].etag;
      const lastModified = cache[config.endpoint].lastModified;
      console.log(`📋 Найден ETag в кэше: ${etag}`);
      console.log(`🕐 Последнее обновление: ${lastModified}\n`);
    }
  }

  try {
    const response = await makeRequest(config.endpoint, config.apiKey, etag);

    // Обработка ответа
    if (response.statusCode === 304) {
      console.log('✅ 304 Not Modified - данные не изменились');
      console.log('💡 Используются кэшированные данные\n');
      return;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      console.log(`✅ Успешный ответ (${response.statusCode})`);
      
      // Сохраняем новый ETag, если он есть
      const newEtag = response.headers['etag'];
      if (newEtag && config.useCache) {
        // Убираем кавычки из ETag, если они есть
        const cleanEtag = newEtag.replace(/^"|"$/g, '');
        saveCache(config.cacheFile, config.endpoint, cleanEtag);
        console.log(`💾 Сохранен новый ETag: ${cleanEtag}`);
      }

      // Выводим данные
      console.log('\n📊 Данные:');
      console.log(JSON.stringify(response.data, null, 2));
    } else {
      console.error(`❌ Ошибка (${response.statusCode}):`);
      console.error(response.error || 'Неизвестная ошибка');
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

module.exports = { makeRequest, loadCache, saveCache };

