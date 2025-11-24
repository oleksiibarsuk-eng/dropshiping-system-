#!/usr/bin/env bash
set -euo pipefail

# Скрипт для сохранения AutoDS API ключей в Bitwarden
# Использование: ./save_autods_keys_to_bitwarden.sh <LOGIN> <API_KEY> [CHANNELS]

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

ITEM_NAME="AutoDS"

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
if [ $# -lt 2 ]; then
  echo "Usage: $0 <LOGIN> <API_KEY> [CHANNELS]"
  echo ""
  echo "Example:"
  echo "  $0 'your-email@example.com' 'your-api-key' 'eBay US, Shopify'"
  echo ""
  echo "Note: CHANNELS is optional (comma-separated list of connected marketplaces)"
  exit 1
fi

LOGIN="${1:-}"
API_KEY="${2:-}"
CHANNELS="${3:-}"

if [ -z "$LOGIN" ] || [ -z "$API_KEY" ]; then
  echo "Error: LOGIN and API_KEY are required"
  exit 1
fi

echo "Saving AutoDS API keys to Bitwarden..."
echo "Item name: $ITEM_NAME"
echo ""

update_field "LOGIN" "$LOGIN"
update_field "API_KEY" "$API_KEY"

if [ -n "$CHANNELS" ]; then
  update_field "CONNECTED_CHANNELS" "$CHANNELS"
fi

echo ""
echo "✅ All AutoDS API keys saved to Bitwarden!"
echo ""
echo "Next steps:"
echo "  1. Verify connected channels in AutoDS dashboard"
echo "  2. Test API access with a simple request"
echo "  3. Configure auto-ordering settings (Safety stock level: 3)"
echo "  4. Document any incidents or limitations in KB_ERRORS"

