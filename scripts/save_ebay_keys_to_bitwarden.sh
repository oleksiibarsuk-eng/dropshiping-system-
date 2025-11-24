#!/usr/bin/env bash
set -euo pipefail

# Скрипт для сохранения eBay API ключей в Bitwarden
# Использование: ./save_ebay_keys_to_bitwarden.sh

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

ITEM_NAME="eBay PROD"

# Функция для обновления поля в Bitwarden
update_field() {
  local FIELD_NAME="$1"
  local FIELD_VALUE="$2"
  
  echo "Updating ${FIELD_NAME}..."
  
  # Получаем текущий item
  ITEM_JSON=$(bw get item "$ITEM_NAME" 2>/dev/null || echo "{}")
  
  if [ "$ITEM_JSON" = "{}" ]; then
    echo "Item '$ITEM_NAME' not found. Creating new item..."
    # Создаём новый item (упрощённая версия)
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
if [ $# -eq 0 ]; then
  echo "Usage: $0 <APP_ID> <DEV_ID> <CERT_ID> [USER_TOKEN]"
  echo ""
  echo "Example:"
  echo "  $0 'YourAppID' 'YourDevID' 'YourCertID' 'YourUserToken'"
  exit 1
fi

APP_ID="${1:-}"
DEV_ID="${2:-}"
CERT_ID="${3:-}"
USER_TOKEN="${4:-}"

if [ -z "$APP_ID" ] || [ -z "$DEV_ID" ] || [ -z "$CERT_ID" ]; then
  echo "Error: APP_ID, DEV_ID, and CERT_ID are required"
  exit 1
fi

echo "Saving eBay API keys to Bitwarden..."
echo "Item name: $ITEM_NAME"
echo ""

update_field "APP_ID" "$APP_ID"
update_field "DEV_ID" "$DEV_ID"
update_field "CERT_ID" "$CERT_ID"

if [ -n "$USER_TOKEN" ]; then
  update_field "USER_TOKEN" "$USER_TOKEN"
fi

echo ""
echo "✅ All eBay API keys saved to Bitwarden!"
echo ""
echo "You can now sync them to .env using:"
echo "  make sync-env"


