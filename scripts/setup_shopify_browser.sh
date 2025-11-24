#!/usr/bin/env bash
set -euo pipefail

# Автоматизированная настройка Shopify через браузер Chrome
# Использует browser automation tools для автоматизации процесса

echo "🚀 Автоматизированная настройка Shopify через браузер"
echo "======================================================"
echo ""

# Цвета
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Проверка наличия Node.js (для browser automation)
if ! command -v node >/dev/null 2>&1; then
    print_error "Node.js не установлен. Установите Node.js для работы browser automation."
    exit 1
fi

# Создаем временный скрипт для browser automation
AUTOMATION_SCRIPT="/tmp/shopify_setup_automation.js"

cat > "$AUTOMATION_SCRIPT" << 'AUTOMATION_EOF'
// Browser automation script для настройки Shopify
// Этот скрипт будет выполнен через browser automation tools

const steps = {
    // Шаг 1: Регистрация
    registration: {
        url: 'https://www.shopify.com',
        actions: [
            { type: 'click', selector: 'a[href*="signup"]', description: 'Нажать на кнопку регистрации' },
            { type: 'wait', time: 2000 },
            { type: 'fill', selector: 'input[name="email"]', value: 'EMAIL_PLACEHOLDER', description: 'Ввести email' },
            { type: 'fill', selector: 'input[name="password"]', value: 'PASSWORD_PLACEHOLDER', description: 'Ввести пароль' },
            { type: 'click', selector: 'button[type="submit"]', description: 'Отправить форму' }
        ]
    },
    
    // Шаг 2: Заполнение деталей магазина
    storeDetails: {
        url: 'https://admin.shopify.com/store/setup',
        actions: [
            { type: 'fill', selector: 'input[name="store_name"]', value: 'STORE_NAME_PLACEHOLDER', description: 'Ввести название магазина' },
            { type: 'select', selector: 'select[name="currency"]', value: 'USD', description: 'Выбрать валюту' },
            { type: 'click', selector: 'button[type="submit"]', description: 'Сохранить' }
        ]
    },
    
    // Шаг 3: Создание API приложения
    createAPI: {
        url: 'https://admin.shopify.com/store/SHOP_PLACEHOLDER/settings/apps',
        actions: [
            { type: 'click', selector: 'a[href*="develop"]', description: 'Перейти в Develop apps' },
            { type: 'click', selector: 'button:contains("Create app")', description: 'Создать приложение' },
            { type: 'fill', selector: 'input[name="app_name"]', value: 'Dropshipping System Integration', description: 'Ввести имя приложения' },
            { type: 'click', selector: 'button[type="submit"]', description: 'Создать' },
            { type: 'click', selector: 'a[href*="api_credentials"]', description: 'Перейти в API credentials' },
            { type: 'check', selector: 'input[value="read_products"]', description: 'Выбрать read_products' },
            { type: 'check', selector: 'input[value="write_products"]', description: 'Выбрать write_products' },
            { type: 'check', selector: 'input[value="read_orders"]', description: 'Выбрать read_orders' },
            { type: 'check', selector: 'input[value="write_orders"]', description: 'Выбрать write_orders' },
            { type: 'check', selector: 'input[value="read_inventory"]', description: 'Выбрать read_inventory' },
            { type: 'check', selector: 'input[value="write_inventory"]', description: 'Выбрать write_inventory' },
            { type: 'click', selector: 'button:contains("Save")', description: 'Сохранить scopes' },
            { type: 'click', selector: 'button:contains("Install app")', description: 'Установить приложение' }
        ]
    }
};

console.log(JSON.stringify(steps, null, 2));
AUTOMATION_EOF

print_info "Создан скрипт автоматизации: $AUTOMATION_SCRIPT"
echo ""

# Запрашиваем данные у пользователя
echo "Для автоматизации настройки Shopify нужны следующие данные:"
echo ""
read -p "Email для регистрации: " SHOPIFY_EMAIL
read -p "Пароль (будет использован для создания аккаунта): " SHOPIFY_PASSWORD
read -p "Название магазина (например: mydropshipping): " STORE_NAME
read -p "Валюта (USD/EUR) [USD]: " CURRENCY
CURRENCY=${CURRENCY:-USD}

echo ""
print_warning "ВНИМАНИЕ: Browser automation будет выполнять действия в Chrome."
print_warning "Некоторые шаги могут потребовать ручного вмешательства:"
echo "  - Подтверждение email"
echo "  - Выбор тарифа"
echo "  - Копирование API токенов (показываются только один раз)"
echo ""
read -p "Продолжить? (y/n): " confirm

if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
    print_info "Отменено пользователем"
    exit 0
fi

echo ""
print_info "Начинаем автоматизацию через браузер..."
echo ""

# Создаем Python скрипт для browser automation (используя playwright или selenium)
# Но сначала проверим, что у нас есть доступ к browser automation tools через MCP

print_info "Шаг 1: Открываем страницу регистрации Shopify"
echo "Откройте вручную: https://www.shopify.com/signup"
echo ""
read -p "Нажмите Enter когда откроете страницу регистрации в браузере..."

# Инструкции для ручного выполнения с автоматизацией где возможно
cat << 'INSTRUCTIONS'
========================================
ИНСТРУКЦИИ ПО АВТОМАТИЗАЦИИ ЧЕРЕЗ БРАУЗЕР
========================================

Из-за ограничений безопасности и необходимости верификации,
полная автоматизация регистрации Shopify невозможна.

Однако, вы можете использовать следующие инструменты:

1. БРАУЗЕРНЫЕ РАСШИРЕНИЯ:
   - Используйте расширения для автозаполнения форм
   - Сохраните данные в менеджере паролей

2. РУЧНАЯ НАСТРОЙКА С ПОДСКАЗКАМИ:
   - Следуйте интерактивному скрипту: ./scripts/setup_shopify.sh
   - Или используйте быстрый гайд: docs/SETUP_SHOPIFY_QUICK.md

3. АВТОМАТИЗАЦИЯ ПОСЛЕ РЕГИСТРАЦИИ:
   - После создания аккаунта можно автоматизировать:
     * Создание API приложения
     * Настройку scopes
     * Извлечение токенов

РЕКОМЕНДУЕМЫЙ ПОДХОД:
1. Зарегистрируйтесь вручную на shopify.com
2. После входа в админ-панель используйте скрипт для автоматизации API настройки
3. Сохраните токены автоматически в Bitwarden

========================================
INSTRUCTIONS

echo ""
print_info "Создаю улучшенный скрипт для автоматизации API настройки..."
echo ""

# Создаем скрипт для автоматизации только части с API (после регистрации)
cat > "/tmp/shopify_api_automation.js" << 'API_AUTOMATION_EOF'
// Автоматизация настройки Shopify API (после входа в админ-панель)
// Использование: node shopify_api_automation.js <store_url>

const puppeteer = require('puppeteer');

async function setupShopifyAPI(storeUrl) {
    const browser = await puppeteer.launch({ headless: false });
    const page = await browser.newPage();
    
    try {
        // Переход в раздел Apps
        await page.goto(`https://admin.shopify.com/store/${storeUrl}/settings/apps`);
        await page.waitForSelector('a[href*="develop"]');
        
        // Переход в Develop apps
        await page.click('a[href*="develop"]');
        await page.waitForNavigation();
        
        // Создание приложения
        await page.click('button:contains("Create app")');
        await page.waitForSelector('input[name="app_name"]');
        
        // Заполнение имени приложения
        await page.type('input[name="app_name"]', 'Dropshipping System Integration');
        await page.click('button[type="submit"]');
        await page.waitForNavigation();
        
        // Переход в API credentials
        await page.click('a[href*="api_credentials"]');
        await page.waitForSelector('input[value="read_products"]');
        
        // Выбор scopes
        const scopes = [
            'read_products',
            'write_products',
            'read_orders',
            'write_orders',
            'read_inventory',
            'write_inventory'
        ];
        
        for (const scope of scopes) {
            await page.check(`input[value="${scope}"]`);
        }
        
        // Сохранение
        await page.click('button:contains("Save")');
        await page.waitForSelector('button:contains("Install app")');
        
        // Установка приложения
        await page.click('button:contains("Install app")');
        await page.waitForSelector('[data-token]');
        
        // Извлечение токена
        const token = await page.$eval('[data-token]', el => el.textContent);
        
        console.log('API Token:', token);
        
        await browser.close();
        return token;
    } catch (error) {
        console.error('Ошибка:', error);
        await browser.close();
        throw error;
    }
}

if (require.main === module) {
    const storeUrl = process.argv[2];
    if (!storeUrl) {
        console.error('Использование: node shopify_api_automation.js <store_url>');
        process.exit(1);
    }
    setupShopifyAPI(storeUrl);
}
API_AUTOMATION_EOF

print_success "Создан скрипт для автоматизации API настройки"
echo ""
print_info "Для использования этого скрипта:"
echo "  1. Установите puppeteer: npm install puppeteer"
echo "  2. Запустите: node /tmp/shopify_api_automation.js <store_url>"
echo ""
print_warning "Однако, рекомендуется использовать ручной процесс с интерактивным скриптом"
echo "для полного контроля и безопасности."
echo ""

# Предлагаем использовать интерактивный скрипт
read -p "Запустить интерактивный скрипт setup_shopify.sh вместо этого? (y/n): " use_interactive

if [ "$use_interactive" = "y" ] || [ "$use_interactive" = "Y" ]; then
    print_info "Запускаем интерактивный скрипт..."
    exec ./scripts/setup_shopify.sh
else
    print_info "Для полной автоматизации через браузер используйте:"
    echo "  - Playwright (Python/Node.js)"
    echo "  - Selenium WebDriver"
    echo "  - Puppeteer (Node.js)"
    echo ""
    echo "Или следуйте инструкциям в: docs/SETUP_SHOPIFY_QUICK.md"
fi
