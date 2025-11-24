#!/usr/bin/env bash
set -euo pipefail

# Автоматический скрипт для получения ключей Shopify
# Открывает Chrome и проводит пользователя через процесс

echo "🔑 Получение ключей Shopify"
echo "============================"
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

# Открываем Chrome на главной странице админки (автоматически перенаправит на вход если нужно)
print_info "Открываю Chrome на главной странице Shopify Admin..."
open -a "Google Chrome" "https://admin.shopify.com" 2>&1 || open "https://admin.shopify.com" 2>&1

# Ждем немного, чтобы браузер открылся
sleep 2

echo ""
print_warning "Если видите ошибку загрузки страницы:"
echo "  1. Нажмите 'Перезагрузить эту страницу' или F5"
echo "  2. Или закройте вкладку и откройте https://admin.shopify.com вручную"
echo ""

echo "📋 Инструкция по получению ключей Shopify:"
echo ""
echo "1. Войдите в свой аккаунт Shopify (если еще не вошли)"
echo "   - Если страница не загружается, попробуйте перезагрузить (F5)"
echo "   - Или откройте https://admin.shopify.com вручную"
echo "2. После входа перейдите: Settings → Apps and sales channels"
echo "3. Выберите: Develop apps → Create app"
echo "4. Имя приложения: Dropshipping System Integration"
echo "5. Перейдите в: API credentials"
echo "6. Настройте Admin API scope (выберите все нужные):"
echo "   - ✅ read_products"
echo "   - ✅ write_products"
echo "   - ✅ read_orders"
echo "   - ✅ write_orders"
echo "   - ✅ read_inventory"
echo "   - ✅ write_inventory"
echo "7. Нажмите: Save"
echo "8. Нажмите: Install app"
echo "9. ⚠️ СРОЧНО скопируйте Admin Access Token (показывается только один раз!)"
echo ""
read -p "Нажмите Enter когда получите все ключи..."

echo ""
read -p "Store URL (например: yourstore.myshopify.com): " store_url
read -p "Admin API Key: " api_key
read -p "Admin Access Token (shpat_...): " access_token
read -p "Store ID (опционально, нажмите Enter чтобы пропустить): " store_id

echo ""
print_info "Сохранение ключей в Bitwarden..."

if [ -f "scripts/save_shopify_keys_to_bitwarden.sh" ]; then
    if [ -n "$store_id" ]; then
        ./scripts/save_shopify_keys_to_bitwarden.sh "$store_url" "$api_key" "$access_token" "$store_id"
    else
        ./scripts/save_shopify_keys_to_bitwarden.sh "$store_url" "$api_key" "$access_token"
    fi
    print_success "Ключи сохранены в Bitwarden!"
else
    print_warning "Скрипт сохранения не найден, сохраните ключи вручную в Bitwarden"
    echo ""
    echo "Сохраните следующие данные в Bitwarden (item: 'Shopify Main Store'):"
    echo "  Store URL: $store_url"
    echo "  Admin API Key: $api_key"
    echo "  Admin Access Token: $access_token"
    if [ -n "$store_id" ]; then
        echo "  Store ID: $store_id"
    fi
fi

echo ""
print_info "Следующий шаг: синхронизируйте ключи с .env файлом:"
echo "  make sync-env"
echo ""
print_success "Готово!"

