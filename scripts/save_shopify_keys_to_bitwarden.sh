#!/usr/bin/env bash
set -euo pipefail

# Скрипт для сохранения Shopify API ключей в Bitwarden
# Использование: ./save_shopify_keys_to_bitwarden.sh <STORE_URL> <API_KEY> <ACCESS_TOKEN> [STORE_ID]

check_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Error: Required command '$1' is not installed."
    exit 1
  fi
}

check_cmd bw
check_cmd jq

if [ -z "${BW_SESSION:-}" ]; then
  echo "Error: BW_SESSION is not set."
  echo "Run: export BW_SESSION=\$(bw unlock --raw)"
  exit 1
fi

ITEM_NAME="Shopify Main Store"

# Функция для обновления поля в Bitwarden
update_field() {
  local FIELD_NAME="$1"
  local FIELD_VALUE="$2"
  
  echo "Updating ${FIELD_NAME}..."
  
  # Получаем текущий item
  ITEM_JSON=$(bw get item "$ITEM_NAME" 2>/dev/null || echo "{}")
  
  if [ "$ITEM_JSON" = "{}" ]; then
    echo "Item '$ITEM_NAME' not found. Creating new item..."
    echo "Please create item '$ITEM_NAME' manually in Bitwarden first, then run this script again."
    exit 1
  fi
  
  # Проверяем, существует ли поле
  FIELD_EXISTS=$(echo "$ITEM_JSON" | jq -r ".fields[]? | select(.name==\"$FIELD_NAME\") | .name" || echo "")
  
  if [ -z "$FIELD_EXISTS" ]; then
    echo "Field '$FIELD_NAME' not found. Adding new field..."
    # Добавляем новое поле
    UPDATED_JSON=$(echo "$ITEM_JSON" | jq --arg name "$FIELD_NAME" --arg value "$FIELD_VALUE" \
      '.fields += [{"name": $name, "value": $value, "type": 0}]')
  else
    echo "Field '$FIELD_NAME' exists. Updating value..."
    # Обновляем существующее поле
    UPDATED_JSON=$(echo "$ITEM_JSON" | jq --arg name "$FIELD_NAME" --arg value "$FIELD_VALUE" \
      '(.fields[]? | select(.name == $name) | .value) = $value')
  fi
  
  # Сохраняем обновлённый item
  echo "$UPDATED_JSON" | bw encode | bw edit item "$(echo "$ITEM_JSON" | jq -r '.id')" > /dev/null 2>&1
  
  if [ $? -eq 0 ]; then
    echo "✅ ${FIELD_NAME} updated successfully"
  else
    echo "❌ Failed to update ${FIELD_NAME}"
    return 1
  fi
}

# Параметры командной строки
if [ $# -lt 3 ]; then
  echo "Usage: $0 <STORE_URL> <API_KEY> <ACCESS_TOKEN> [STORE_ID]"
  echo ""
  echo "Example:"
  echo "  $0 'yourstore.myshopify.com' 'your-api-key' 'your-access-token' 'store-id'"
  echo ""
  echo "Note: STORE_ID is optional"
  exit 1
fi

STORE_URL="${1:-}"
API_KEY="${2:-}"
ACCESS_TOKEN="${3:-}"
STORE_ID="${4:-}"

if [ -z "$STORE_URL" ] || [ -z "$API_KEY" ] || [ -z "$ACCESS_TOKEN" ]; then
  echo "Error: STORE_URL, API_KEY, and ACCESS_TOKEN are required"
  exit 1
fi

echo "Saving Shopify API keys to Bitwarden..."
echo "Item name: $ITEM_NAME"
echo ""

update_field "STORE_URL" "$STORE_URL"
update_field "API_KEY" "$API_KEY"
update_field "ACCESS_TOKEN" "$ACCESS_TOKEN"

if [ -n "$STORE_ID" ]; then
  update_field "STORE_ID" "$STORE_ID"
fi

echo ""
echo "✅ All Shopify API keys saved to Bitwarden!"
echo ""
echo "You can now sync them to .env using:"
echo "  make sync-env"
echo ""
echo "Next steps:"
echo "  1. Verify the connection in Shopify Admin"
echo "  2. Test API access with a simple request"
echo "  3. Document installed apps and theme in Tech & API Docs"

