#!/usr/bin/env bash
set -euo pipefail

# Скрипт для получения ключей Shopify через системные команды
# Использует AppleScript для автоматизации Chrome на macOS

echo "🔑 Получение ключей Shopify через автоматизацию"
echo "================================================"
echo ""

# Открываем Chrome
echo "🌐 Открываю Chrome..."
open -a "Google Chrome" "https://admin.shopify.com"

echo ""
echo "⏳ Ожидаю 5 секунд для загрузки страницы..."
sleep 5

echo ""
echo "📋 Инструкции:"
echo "1. Войдите в свой аккаунт Shopify в открывшемся браузере"
echo "2. Перейдите: Settings → Apps and sales channels"
echo "3. Выберите: Develop apps → Create app"
echo "4. Имя приложения: Dropshipping System Integration"
echo "5. Перейдите в: API credentials"
echo "6. Настройте Admin API scope:"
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

# Используем AppleScript для автоматизации (если возможно)
echo "🤖 Пытаюсь автоматизировать через AppleScript..."
osascript << 'APPLESCRIPT' 2>/dev/null || echo "⚠️  AppleScript не доступен, используйте ручной метод"
tell application "Google Chrome"
    activate
    delay 2
    
    -- Пытаемся найти и кликнуть на нужные элементы
    -- Это базовая автоматизация, может потребоваться доработка
    tell application "System Events"
        tell process "Google Chrome"
            -- Ждем загрузки страницы
            delay 3
        end tell
    end tell
end tell
APPLESCRIPT

echo ""
read -p "Нажмите Enter когда получите все ключи..."

echo ""
read -p "Store URL (например: yourstore.myshopify.com): " store_url
read -p "Admin API Key: " api_key
read -p "Admin Access Token (shpat_...): " access_token
read -p "Store ID (опционально, Enter чтобы пропустить): " store_id

# Сохраняем в JSON
mkdir -p tmp
cat > tmp/shopify_credentials.json << EOF
{
  "store_url": "$store_url",
  "api_key": "$api_key",
  "access_token": "$access_token",
  "store_id": ${store_id:+'"'$store_id'"'}${store_id:-null},
  "timestamp": "$(date '+%Y-%m-%d %H:%M:%S')"
}
EOF

echo ""
echo "✅ Ключи сохранены в tmp/shopify_credentials.json"

# Пытаемся сохранить в Bitwarden
if [ -f "scripts/save_shopify_keys_to_bitwarden.sh" ]; then
    echo "💾 Сохраняю в Bitwarden..."
    if [ -n "$store_id" ]; then
        ./scripts/save_shopify_keys_to_bitwarden.sh "$store_url" "$api_key" "$access_token" "$store_id"
    else
        ./scripts/save_shopify_keys_to_bitwarden.sh "$store_url" "$api_key" "$access_token"
    fi
    echo "✅ Ключи сохранены в Bitwarden!"
else
    echo "⚠️  Скрипт сохранения в Bitwarden не найден"
fi

echo ""
echo "✅ Готово!"
echo ""
echo "Следующий шаг: синхронизируйте ключи с .env файлом:"
echo "  make sync-env"

