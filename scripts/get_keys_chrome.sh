#!/usr/bin/env bash
set -euo pipefail

# Интерактивный скрипт для получения ключей через Chrome
# Помогает пользователю получить API ключи с автоматическим извлечением где возможно

echo "🔑 Получение ключей через Chrome"
echo "================================"
echo ""

# Цвета
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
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

manual_shopify() {
    echo ""
    echo "📋 Инструкция по получению ключей Shopify:"
    echo ""
    echo "1. Откройте в Chrome: https://admin.shopify.com"
    echo "2. Войдите в свой аккаунт"
    echo "3. Перейдите: Settings → Apps and sales channels"
    echo "4. Выберите: Develop apps → Create app"
    echo "5. Имя приложения: Dropshipping System Integration"
    echo "6. Перейдите в: API credentials"
    echo "7. Настройте Admin API scope (выберите все нужные)"
    echo "8. Нажмите: Save"
    echo "9. Нажмите: Install app"
    echo "10. ⚠️ СРОЧНО скопируйте Admin Access Token (показывается только один раз!)"
    echo ""
    read -p "Нажмите Enter когда откроете страницу..."
    
    echo ""
    read -p "Store URL (например: yourstore.myshopify.com): " store_url
    read -p "Admin API Key: " api_key
    read -p "Admin Access Token (shpat_...): " access_token
    read -p "Store ID (опционально): " store_id
    
    echo ""
    print_info "Сохранение ключей в Bitwarden..."
    if [ -f "scripts/save_shopify_keys_to_bitwarden.sh" ]; then
        ./scripts/save_shopify_keys_to_bitwarden.sh "$store_url" "$api_key" "$access_token" "$store_id"
    else
        print_warning "Скрипт сохранения не найден, сохраните ключи вручную в Bitwarden"
        echo ""
        echo "Сохраните следующие данные в Bitwarden:"
        echo "Store URL: $store_url"
        echo "Admin API Key: $api_key"
        echo "Admin Access Token: $access_token"
        if [ -n "$store_id" ]; then
            echo "Store ID: $store_id"
        fi
    fi
}

echo "Выберите сервис для получения ключей:"
echo "1. Shopify (Admin API Key и Access Token)"
echo "2. eBay (App ID, Dev ID, Cert ID)"
echo "3. AutoDS (API Key)"
echo "4. Meta/Facebook (Access Token)"
echo "5. Telegram (Bot Token и Chat ID)"
echo ""

read -p "Введите номер (1-5): " choice

case $choice in
    1)
        print_info "Получение ключей Shopify"
        echo ""
        echo "Откроем Chrome для получения ключей Shopify..."
        echo ""
        
        # Проверяем наличие Node.js
        if command -v node >/dev/null 2>&1; then
            print_info "Node.js найден, запускаем автоматизацию..."
            if [ -f "scripts/setup_shopify_automation.js" ]; then
                node scripts/setup_shopify_automation.js
            else
                print_warning "Скрипт автоматизации не найден, используем ручной метод"
                manual_shopify
            fi
        else
            print_warning "Node.js не установлен, используем ручной метод"
            manual_shopify
        fi
        ;;
    2)
        print_info "Получение ключей eBay"
        echo ""
        echo "Откройте в Chrome: https://developer.ebay.com/signin"
        echo "После входа перейдите: My Account → Keys & Tokens"
        echo ""
        read -p "Нажмите Enter когда откроете страницу..."
        
        echo ""
        echo "Скопируйте следующие ключи:"
        read -p "App ID (Client ID): " ebay_app_id
        read -p "Dev ID: " ebay_dev_id
        read -p "Cert ID (Client Secret): " ebay_cert_id
        read -p "User Token (опционально): " ebay_user_token
        
        echo ""
        print_info "Сохранение ключей в Bitwarden..."
        if [ -f "scripts/save_ebay_keys_to_bitwarden.sh" ]; then
            ./scripts/save_ebay_keys_to_bitwarden.sh "$ebay_app_id" "$ebay_dev_id" "$ebay_cert_id" "$ebay_user_token"
        else
            print_warning "Скрипт сохранения не найден, сохраните ключи вручную в Bitwarden"
        fi
        ;;
    3)
        print_info "Получение ключа AutoDS"
        echo ""
        echo "Откройте в Chrome: https://app.autods.com"
        echo "После входа перейдите: Settings → API"
        echo ""
        read -p "Нажмите Enter когда откроете страницу..."
        
        read -p "Логин AutoDS: " autods_login
        read -p "API Key: " autods_api_key
        
        echo ""
        print_info "Сохранение ключей в Bitwarden..."
        if [ -f "scripts/save_autods_keys_to_bitwarden.sh" ]; then
            ./scripts/save_autods_keys_to_bitwarden.sh "$autods_login" "$autods_api_key"
        else
            print_warning "Скрипт сохранения не найден, сохраните ключи вручную в Bitwarden"
        fi
        ;;
    4)
        print_info "Получение токена Meta/Facebook"
        echo ""
        print_warning "Meta требует OAuth авторизацию, полная автоматизация затруднена"
        echo ""
        echo "Откройте в Chrome: https://developers.facebook.com"
        echo "Создайте приложение и получите Access Token"
        echo ""
        read -p "Нажмите Enter когда будете готовы..."
        ;;
    5)
        print_info "Получение токена Telegram"
        echo ""
        echo "1. Откройте Telegram и найдите @BotFather"
        echo "2. Отправьте команду /newbot"
        echo "3. Следуйте инструкциям для создания бота"
        echo "4. Скопируйте Bot Token"
        echo ""
        read -p "Bot Token: " telegram_token
        
        echo ""
        echo "Для получения Chat ID:"
        echo "1. Найдите бота @userinfobot в Telegram"
        echo "2. Отправьте ему любое сообщение"
        echo "3. Он вернет ваш Chat ID"
        echo ""
        read -p "Chat ID: " telegram_chat_id
        
        echo ""
        print_info "Сохранение ключей в Bitwarden..."
        if [ -f "scripts/save_telegram_keys_to_bitwarden.sh" ]; then
            ./scripts/save_telegram_keys_to_bitwarden.sh "$telegram_token" "$telegram_chat_id"
        else
            print_warning "Скрипт сохранения не найден, сохраните ключи вручную в Bitwarden"
        fi
        ;;
    *)
        print_warning "Неверный выбор"
        exit 1
        ;;
esac

print_success "Готово! Ключи должны быть сохранены."
echo ""
print_info "Следующий шаг: синхронизируйте ключи с .env файлом:"
echo "  make sync-env"

