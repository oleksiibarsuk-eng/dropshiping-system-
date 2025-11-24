#!/usr/bin/env bash
set -euo pipefail

# Автоматизированная настройка Shopify через браузер Chrome
# Использует Puppeteer для автоматизации всех действий через Chrome

echo "🚀 Автоматизированная настройка Shopify через Chrome"
echo "====================================================="
echo ""

# Цвета для вывода
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Функция для вывода шага
print_step() {
    echo -e "${GREEN}▶ Шаг $1:${NC} $2"
    echo ""
}

# Функция для вывода информации
print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
    echo ""
}

# Функция для вывода предупреждения
print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
    echo ""
}

# Функция для вывода успеха
print_success() {
    echo -e "${GREEN}✅ $1${NC}"
    echo ""
}

# Функция для вывода ошибки
print_error() {
    echo -e "${RED}❌ $1${NC}"
    echo ""
}

# Проверка наличия Node.js
if ! command -v node >/dev/null 2>&1; then
    print_error "Node.js не установлен. Установите Node.js для работы автоматизации."
    echo "Установите через: brew install node (macOS) или посетите nodejs.org"
    exit 1
fi

# Проверка наличия npm
if ! command -v npm >/dev/null 2>&1; then
    print_error "npm не установлен. Установите npm вместе с Node.js."
    exit 1
fi

# Проверка и установка зависимостей
print_step "0" "Проверка зависимостей"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

cd "$PROJECT_DIR"

if [ ! -d "node_modules" ] || [ ! -f "node_modules/puppeteer/package.json" ]; then
    print_info "Установка зависимостей (Puppeteer)..."
    npm install
    if [ $? -ne 0 ]; then
        print_error "Не удалось установить зависимости. Проверьте подключение к интернету и права доступа."
        exit 1
    fi
    print_success "Зависимости установлены"
else
    print_info "Зависимости уже установлены"
fi

# Проверка наличия скрипта автоматизации
AUTOMATION_SCRIPT="$SCRIPT_DIR/setup_shopify_automation.js"
if [ ! -f "$AUTOMATION_SCRIPT" ]; then
    print_error "Скрипт автоматизации не найден: $AUTOMATION_SCRIPT"
    exit 1
fi

# Запуск автоматизации через Chrome
print_step "1" "Запуск автоматизированной настройки через Chrome"
print_info "Скрипт откроет браузер Chrome и автоматически выполнит:"
echo "  ✓ Регистрацию на Shopify (если нужно)"
echo "  ✓ Заполнение деталей магазина"
echo "  ✓ Создание API приложения"
echo "  ✓ Настройку необходимых scopes"
echo "  ✓ Извлечение и сохранение токенов"
echo ""
print_warning "ВНИМАНИЕ:"
echo "  • Браузер будет открыт в видимом режиме для контроля"
echo "  • Некоторые шаги могут потребовать ручного вмешательства (верификация email)"
echo "  • API токены показываются только один раз - скрипт сохранит их автоматически"
echo ""

# Запускаем Node.js скрипт автоматизации
print_info "Запуск автоматизации..."
echo ""

node "$AUTOMATION_SCRIPT"

# Проверка результата
if [ $? -eq 0 ]; then
    print_success "Автоматизация завершена успешно!"
    echo ""
    
    # Проверяем, были ли сохранены данные
    CREDENTIALS_FILE="$PROJECT_DIR/tmp/shopify_credentials.json"
    if [ -f "$CREDENTIALS_FILE" ]; then
        print_info "Данные сохранены в: $CREDENTIALS_FILE"
        echo ""
        echo "Содержимое файла:"
        cat "$CREDENTIALS_FILE" | head -n 10
        echo ""
    fi
    
    # Предложение синхронизации с .env
    if [ -f "Makefile" ] && grep -q "sync-env" Makefile 2>/dev/null; then
        read -p "Синхронизировать ключи с .env файлом? (y/n): " sync_env
        if [ "$sync_env" = "y" ] || [ "$sync_env" = "Y" ]; then
            echo "Выполняем синхронизацию..."
            make sync-env
            echo ""
            print_success "Ключи синхронизированы с .env"
        fi
    fi
    
    # Итоги
    echo ""
    echo "=============================================="
    print_success "Настройка Shopify завершена!"
    echo "=============================================="
    echo ""
    echo "Следующие шаги:"
    echo "1. Проверьте сохраненные данные в Bitwarden или tmp/shopify_credentials.json"
    echo "2. Заполните чеклист: docs/CHECKLIST_SHOPIFY.md"
    echo "3. Задокументируйте тему и приложения в KB_TECH_DOCS.md"
    echo "4. Настройте n8n workflows для работы с Shopify"
    echo "5. Переходите к настройке других платформ:"
    echo "   - docs/SETUP_EBAY.md"
    echo "   - docs/SETUP_AUTODS.md"
    echo ""
else
    print_error "Автоматизация завершилась с ошибкой"
    echo ""
    echo "Возможные причины:"
    echo "  • Проблемы с подключением к интернету"
    echo "  • Изменения в интерфейсе Shopify"
    echo "  • Требуется ручное вмешательство (верификация email, капча)"
    echo ""
    echo "Попробуйте:"
    echo "  1. Проверить подключение к интернету"
    echo "  2. Запустить скрипт снова"
    echo "  3. Использовать ручную настройку: docs/SETUP_SHOPIFY.md"
    echo ""
    exit 1
fi
