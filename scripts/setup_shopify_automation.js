#!/usr/bin/env node
/**
 * Автоматизированная настройка Shopify через браузер Chrome
 * Использует Puppeteer для автоматизации процесса
 */

const puppeteer = require('puppeteer');
const readline = require('readline');
const fs = require('fs');
const path = require('path');

// Цвета для консоли
const colors = {
  reset: '\x1b[0m',
  green: '\x1b[32m',
  yellow: '\x1b[33m',
  red: '\x1b[31m',
  blue: '\x1b[34m',
  cyan: '\x1b[36m'
};

function log(message, color = 'reset') {
  console.log(`${colors[color]}${message}${colors.reset}`);
}

function logStep(step, message) {
  log(`\n▶ Шаг ${step}: ${message}`, 'green');
}

function logInfo(message) {
  log(`ℹ ${message}`, 'blue');
}

function logWarning(message) {
  log(`⚠ ${message}`, 'yellow');
}

function logSuccess(message) {
  log(`✅ ${message}`, 'green');
}

function logError(message) {
  log(`❌ ${message}`, 'red');
}

// Создаем интерфейс для чтения ввода
const rl = readline.createInterface({
  input: process.stdin,
  output: process.stdout
});

function question(query) {
  return new Promise(resolve => rl.question(query, resolve));
}

// Функция ожидания
function wait(ms) {
  return new Promise(resolve => setTimeout(resolve, ms));
}

// Основная функция автоматизации
async function setupShopify() {
  log('\n🚀 Автоматизированная настройка Shopify через браузер', 'cyan');
  log('======================================================\n', 'cyan');

  // Запрашиваем данные
  logInfo('Для автоматизации нужны следующие данные:');
  const email = await question('Email для регистрации: ');
  const password = await question('Пароль (будет использован для создания аккаунта): ');
  const storeName = await question('Название магазина (например: mydropshipping): ');
  const currency = await question('Валюта (USD/EUR) [USD]: ') || 'USD';

  logWarning('\nВНИМАНИЕ:');
  logWarning('1. Некоторые шаги могут потребовать ручного вмешательства (верификация email, выбор тарифа)');
  logWarning('2. API токены показываются только один раз - скрипт попытается их сохранить автоматически');
  logWarning('3. Браузер будет открыт в видимом режиме для контроля процесса\n');

  const confirm = await question('Продолжить? (y/n): ');
  if (confirm.toLowerCase() !== 'y') {
    logInfo('Отменено пользователем');
    rl.close();
    return;
  }

  // Запускаем браузер
  logStep(1, 'Запуск браузера Chrome');
  const browser = await puppeteer.launch({
    headless: false,
    defaultViewport: { width: 1280, height: 720 },
    args: ['--start-maximized']
  });

  try {
    const page = await browser.newPage();
    
    // Шаг 2: Регистрация
    logStep(2, 'Регистрация на Shopify');
    logInfo('Открываем страницу регистрации...');
    
    await page.goto('https://www.shopify.com/signup', {
      waitUntil: 'networkidle2',
      timeout: 30000
    });

    await wait(2000);

    // Заполняем форму регистрации
    logInfo('Заполняем форму регистрации...');
    
    try {
      // Ищем поле email
      await page.waitForSelector('input[name="email"], input[type="email"], #email', { timeout: 5000 });
      await page.type('input[name="email"], input[type="email"], #email', email, { delay: 100 });
      
      // Ищем поле пароля
      await page.waitForSelector('input[name="password"], input[type="password"], #password', { timeout: 5000 });
      await page.type('input[name="password"], input[type="password"], #password', password, { delay: 100 });
      
      // Ищем кнопку отправки
      await page.waitForSelector('button[type="submit"], button:contains("Start free trial")', { timeout: 5000 });
      await page.click('button[type="submit"], button:contains("Start free trial")');
      
      logSuccess('Форма регистрации отправлена');
      logWarning('Проверьте email для подтверждения аккаунта');
      
      // Ждем подтверждения от пользователя
      await question('\nНажмите Enter после подтверждения email и входа в админ-панель...');
      
    } catch (error) {
      logWarning('Автоматическое заполнение формы не удалось');
      logInfo('Пожалуйста, заполните форму регистрации вручную');
      await question('\nНажмите Enter после завершения регистрации и входа в админ-панель...');
    }

    // Шаг 3: Заполнение деталей магазина
    logStep(3, 'Заполнение деталей магазина');
    
    // Переходим в настройки магазина
    const currentUrl = page.url();
    if (!currentUrl.includes('admin.shopify.com')) {
      logInfo('Переходим в админ-панель...');
      await page.goto('https://admin.shopify.com', { waitUntil: 'networkidle2' });
    }

    await wait(2000);

    // Ищем форму настройки магазина
    try {
      logInfo('Ищем форму настройки магазина...');
      
      // Пытаемся найти поля для названия магазина
      const storeNameSelectors = [
        'input[name="store_name"]',
        'input[placeholder*="store"]',
        'input[placeholder*="name"]',
        '#store_name'
      ];
      
      let storeNameField = null;
      for (const selector of storeNameSelectors) {
        try {
          await page.waitForSelector(selector, { timeout: 2000 });
          storeNameField = selector;
          break;
        } catch (e) {
          continue;
        }
      }
      
      if (storeNameField) {
        await page.type(storeNameField, storeName, { delay: 100 });
        logSuccess('Название магазина заполнено');
      }
      
      // Выбираем валюту
      const currencySelectors = [
        'select[name="currency"]',
        'select#currency',
        '[data-currency-select]'
      ];
      
      for (const selector of currencySelectors) {
        try {
          await page.waitForSelector(selector, { timeout: 2000 });
          await page.select(selector, currency);
          logSuccess(`Валюта установлена: ${currency}`);
          break;
        } catch (e) {
          continue;
        }
      }
      
      // Ищем кнопку сохранения
      const saveButtons = [
        'button[type="submit"]',
        'button:contains("Save")',
        'button:contains("Continue")',
        '[data-save-button]'
      ];
      
      for (const selector of saveButtons) {
        try {
          const button = await page.$(selector);
          if (button) {
            await button.click();
            logSuccess('Настройки сохранены');
            await wait(2000);
            break;
          }
        } catch (e) {
          continue;
        }
      }
      
    } catch (error) {
      logWarning('Автоматическое заполнение деталей магазина не удалось');
      logInfo('Пожалуйста, заполните детали магазина вручную');
      await question('\nНажмите Enter после завершения настройки магазина...');
    }

    // Шаг 4: Создание API приложения
    logStep(4, 'Создание Admin API приложения');
    logInfo('Это критически важный шаг - API токен показывается только один раз!');
    
    // Переходим в раздел Apps
    logInfo('Переходим в раздел Apps...');
    await page.goto('https://admin.shopify.com/store/settings/apps', {
      waitUntil: 'networkidle2',
      timeout: 30000
    });
    
    await wait(3000);

    try {
      // Ищем ссылку "Develop apps" или кнопку создания приложения
      logInfo('Ищем раздел Develop apps...');
      
      const developLinks = [
        'a[href*="develop"]',
        'a:contains("Develop")',
        'button:contains("Create app")',
        '[data-develop-apps]'
      ];
      
      let developLink = null;
      for (const selector of developLinks) {
        try {
          await page.waitForSelector(selector, { timeout: 3000 });
          developLink = selector;
          break;
        } catch (e) {
          continue;
        }
      }
      
      if (developLink) {
        await page.click(developLink);
        await wait(2000);
        logSuccess('Перешли в раздел Develop apps');
      } else {
        logWarning('Не удалось найти раздел Develop apps автоматически');
        await question('Пожалуйста, перейдите вручную: Settings → Apps and sales channels → Develop apps\nНажмите Enter когда будете готовы...');
      }

      // Создаем приложение
      logInfo('Создаем новое приложение...');
      
      const createButtons = [
        'button:contains("Create app")',
        'a:contains("Create app")',
        '[data-create-app]',
        'button[type="button"]:contains("Create")'
      ];
      
      for (const selector of createButtons) {
        try {
          await page.waitForSelector(selector, { timeout: 3000 });
          await page.click(selector);
          await wait(2000);
          logSuccess('Нажали кнопку создания приложения');
          break;
        } catch (e) {
          continue;
        }
      }

      // Заполняем имя приложения
      logInfo('Заполняем имя приложения...');
      const appName = 'Dropshipping System Integration';
      
      const nameFields = [
        'input[name="app_name"]',
        'input[name="name"]',
        'input[placeholder*="name"]',
        '#app_name'
      ];
      
      for (const selector of nameFields) {
        try {
          await page.waitForSelector(selector, { timeout: 3000 });
          await page.type(selector, appName, { delay: 100 });
          logSuccess(`Имя приложения заполнено: ${appName}`);
          break;
        } catch (e) {
          continue;
        }
      }

      // Сохраняем приложение
      const saveAppButtons = [
        'button[type="submit"]',
        'button:contains("Create app")',
        'button:contains("Save")'
      ];
      
      for (const selector of saveAppButtons) {
        try {
          const button = await page.$(selector);
          if (button) {
            await button.click();
            await wait(3000);
            logSuccess('Приложение создано');
            break;
          }
        } catch (e) {
          continue;
        }
      }

      // Переходим в API credentials
      logInfo('Переходим в раздел API credentials...');
      await wait(2000);
      
      const apiLinks = [
        'a[href*="api_credentials"]',
        'a:contains("API credentials")',
        'a:contains("API")',
        '[data-api-credentials]'
      ];
      
      for (const selector of apiLinks) {
        try {
          await page.waitForSelector(selector, { timeout: 3000 });
          await page.click(selector);
          await wait(2000);
          logSuccess('Перешли в API credentials');
          break;
        } catch (e) {
          continue;
        }
      }

      // Выбираем необходимые scopes
      logInfo('Выбираем необходимые API scopes...');
      const scopes = [
        'read_products',
        'write_products',
        'read_orders',
        'write_orders',
        'read_inventory',
        'write_inventory'
      ];
      
      for (const scope of scopes) {
        try {
          const scopeSelectors = [
            `input[value="${scope}"]`,
            `input[name="${scope}"]`,
            `[data-scope="${scope}"]`
          ];
          
          for (const selector of scopeSelectors) {
            try {
              await page.waitForSelector(selector, { timeout: 2000 });
              await page.click(selector);
              logSuccess(`Scope выбран: ${scope}`);
              break;
            } catch (e) {
              continue;
            }
          }
        } catch (error) {
          logWarning(`Не удалось выбрать scope: ${scope}`);
        }
      }

      // Сохраняем scopes
      logInfo('Сохраняем выбранные scopes...');
      const saveScopeButtons = [
        'button:contains("Save")',
        'button[type="submit"]',
        '[data-save-scopes]'
      ];
      
      for (const selector of saveScopeButtons) {
        try {
          const button = await page.$(selector);
          if (button) {
            await button.click();
            await wait(2000);
            logSuccess('Scopes сохранены');
            break;
          }
        } catch (e) {
          continue;
        }
      }

      // Устанавливаем приложение
      logInfo('Устанавливаем приложение...');
      await wait(2000);
      
      const installButtons = [
        'button:contains("Install app")',
        'button:contains("Install")',
        '[data-install-app]'
      ];
      
      for (const selector of installButtons) {
        try {
          await page.waitForSelector(selector, { timeout: 3000 });
          await page.click(selector);
          await wait(3000);
          logSuccess('Приложение установлено');
          break;
        } catch (e) {
          continue;
        }
      }

      // Извлекаем API токен
      logInfo('Извлекаем Admin Access Token...');
      await wait(2000);
      
      // Пытаемся найти токен на странице
      const tokenSelectors = [
        '[data-token]',
        'code',
        '.token',
        '[class*="token"]',
        'input[value*="shpat_"]',
        'input[readonly]'
      ];
      
      let accessToken = null;
      let apiKey = null;
      
      for (const selector of tokenSelectors) {
        try {
          const elements = await page.$$(selector);
          for (const element of elements) {
            const text = await page.evaluate(el => el.textContent || el.value, element);
            if (text && text.includes('shpat_')) {
              accessToken = text.trim();
              logSuccess('Admin Access Token найден!');
              break;
            }
          }
          if (accessToken) break;
        } catch (e) {
          continue;
        }
      }
      
      // Если токен не найден автоматически, просим пользователя
      if (!accessToken) {
        logWarning('Не удалось автоматически извлечь токен');
        logInfo('Пожалуйста, скопируйте токен вручную со страницы');
        accessToken = await question('\nВведите Admin Access Token (начинается с shpat_): ');
      }

      // Ищем API Key
      logInfo('Ищем Admin API Key...');
      try {
        const apiKeyElement = await page.$('input[value*="key"], code, .api-key');
        if (apiKeyElement) {
          apiKey = await page.evaluate(el => el.textContent || el.value, apiKeyElement);
          logSuccess('Admin API Key найден!');
        }
      } catch (e) {
        logWarning('API Key не найден автоматически');
      }

      // Получаем Store URL
      const storeUrl = page.url().match(/admin\.shopify\.com\/store\/([^\/]+)/)?.[1] || storeName + '.myshopify.com';

      // Сохраняем данные
      logStep(5, 'Сохранение данных');
      
      const credentials = {
        storeUrl: storeUrl,
        apiKey: apiKey || 'НЕ НАЙДЕН',
        accessToken: accessToken,
        storeName: storeName,
        currency: currency,
        timestamp: new Date().toISOString()
      };

      // Сохраняем во временный файл
      const tempFile = path.join(__dirname, '..', 'tmp', 'shopify_credentials.json');
      fs.mkdirSync(path.dirname(tempFile), { recursive: true });
      fs.writeFileSync(tempFile, JSON.stringify(credentials, null, 2));
      logSuccess(`Данные сохранены в: ${tempFile}`);

      // Пытаемся сохранить в Bitwarden
      logInfo('Попытка сохранения в Bitwarden...');
      try {
        const { execSync } = require('child_process');
        const scriptPath = path.join(__dirname, 'save_shopify_keys_to_bitwarden.sh');
        
        if (fs.existsSync(scriptPath) && process.env.BW_SESSION) {
          execSync(`bash "${scriptPath}" "${storeUrl}" "${apiKey || ''}" "${accessToken}"`, {
            stdio: 'inherit'
          });
          logSuccess('Данные сохранены в Bitwarden!');
        } else {
          logWarning('Bitwarden скрипт не найден или BW_SESSION не установлен');
          logInfo('Сохраните данные вручную в Bitwarden');
        }
      } catch (error) {
        logWarning('Не удалось сохранить в Bitwarden автоматически');
        logInfo('Сохраните данные вручную');
      }

      // Выводим итоги
      log('\n==============================================', 'cyan');
      log('✅ Настройка Shopify завершена!', 'green');
      log('==============================================\n', 'cyan');
      
      log('Сохраненные данные:', 'yellow');
      log(`  Store URL: ${storeUrl}`, 'blue');
      log(`  API Key: ${apiKey || 'НЕ НАЙДЕН'}`, 'blue');
      log(`  Access Token: ${accessToken ? accessToken.substring(0, 20) + '...' : 'НЕ НАЙДЕН'}`, 'blue');
      
      log('\nСледующие шаги:', 'yellow');
      log('1. Проверьте данные в tmp/shopify_credentials.json', 'blue');
      log('2. Заполните чеклист: docs/CHECKLIST_SHOPIFY.md', 'blue');
      log('3. Протестируйте API доступ', 'blue');
      
    } catch (error) {
      logError(`Ошибка при создании API приложения: ${error.message}`);
      logInfo('Пожалуйста, создайте API приложение вручную');
      await question('\nНажмите Enter после создания API приложения...');
    }

  } catch (error) {
    logError(`Критическая ошибка: ${error.message}`);
    console.error(error);
  } finally {
    log('\nБраузер остается открытым для ручной проверки...', 'yellow');
    log('Закройте браузер вручную когда закончите.', 'yellow');
    
    // Не закрываем браузер автоматически, чтобы пользователь мог проверить
    // await browser.close();
    rl.close();
  }
}

// Запускаем автоматизацию
setupShopify().catch(error => {
  logError(`Фатальная ошибка: ${error.message}`);
  console.error(error);
  process.exit(1);
});
