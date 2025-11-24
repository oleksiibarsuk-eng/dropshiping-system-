#!/usr/bin/env bash
set -euo pipefail

# Интерактивный скрипт для сохранения eBay API ключей в Bitwarden
# Использование: ./save_tokens_interactive.sh

check_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Error: Required command '$1' is not installed."
    exit 1
  fi
}

check_cmd bw
check_cmd jq

if [ -z "${BW_SESSION:-}" ]; then
  echo "⚠️  BW_SESSION is not set."
  echo "Unlocking Bitwarden..."
  export BW_SESSION=$(bw unlock --raw)
  if [ -z "$BW_SESSION" ]; then
    echo "❌ Failed to unlock Bitwarden"
    exit 1
  fi
  echo "✅ Bitwarden unlocked"
fi

ITEM_NAME="eBay PROD"

echo "🔐 Saving eBay API Keys to Bitwarden"
echo "======================================"
echo ""

# Проверяем, существует ли item
ITEM_JSON=$(bw get item "$ITEM_NAME" 2>/dev/null || echo "{}")

if [ "$ITEM_JSON" = "{}" ]; then
  echo "⚠️  Item '$ITEM_NAME' not found in Bitwarden."
  echo "Please create it manually first, or provide the following information:"
  echo ""
  read -p "eBay login/email: " EBAY_LOGIN
  read -p "App ID (Client ID): " APP_ID
  read -p "Dev ID: " DEV_ID
  read -p "Cert ID (Client Secret): " CERT_ID
  read -p "User Token (optional, press Enter to skip): " USER_TOKEN
  
  echo ""
  echo "Creating item in Bitwarden..."
  
  # Создаём JSON для нового item
  NEW_ITEM=$(cat <<EOF
{
  "organizationId": null,
  "folderId": null,
  "type": 1,
  "name": "$ITEM_NAME",
  "notes": "eBay Production API credentials",
  "favorite": false,
  "login": {
    "username": "$EBAY_LOGIN",
    "password": null,
    "totp": null
  },
  "fields": [
    {
      "name": "APP_ID",
      "value": "$APP_ID",
      "type": 0
    },
    {
      "name": "DEV_ID",
      "value": "$DEV_ID",
      "type": 0
    },
    {
      "name": "CERT_ID",
      "value": "$CERT_ID",
      "type": 0
    }
  ]
}
EOF
)
  
  if [ -n "$USER_TOKEN" ]; then
    NEW_ITEM=$(echo "$NEW_ITEM" | jq --arg token "$USER_TOKEN" '.fields += [{"name": "USER_TOKEN", "value": $token, "type": 0}]')
  fi
  
  # Создаём item
  echo "$NEW_ITEM" | bw encode | bw create item > /dev/null 2>&1
  
  if [ $? -eq 0 ]; then
    echo "✅ Item created successfully!"
  else
    echo "❌ Failed to create item. Please create it manually in Bitwarden."
    echo ""
    echo "Required fields:"
    echo "  - APP_ID: $APP_ID"
    echo "  - DEV_ID: $DEV_ID"
    echo "  - CERT_ID: $CERT_ID"
    if [ -n "$USER_TOKEN" ]; then
      echo "  - USER_TOKEN: $USER_TOKEN"
    fi
    exit 1
  fi
else
  echo "✅ Item '$ITEM_NAME' found in Bitwarden"
  echo ""
  echo "Current values:"
  echo "$ITEM_JSON" | jq -r '.fields[]? | "  \(.name): \(.value)"' || echo "  (no fields found)"
  echo ""
  read -p "Do you want to update the keys? (y/n): " UPDATE_KEYS
  
  if [ "$UPDATE_KEYS" != "y" ] && [ "$UPDATE_KEYS" != "Y" ]; then
    echo "Cancelled."
    exit 0
  fi
  
  read -p "App ID (Client ID): " APP_ID
  read -p "Dev ID: " DEV_ID
  read -p "Cert ID (Client Secret): " CERT_ID
  read -p "User Token (optional, press Enter to skip): " USER_TOKEN
  
  # Обновляем поля
  ITEM_ID=$(echo "$ITEM_JSON" | jq -r '.id')
  
  # Получаем текущие поля и обновляем их
  UPDATED_JSON=$(echo "$ITEM_JSON" | jq \
    --arg app_id "$APP_ID" \
    --arg dev_id "$DEV_ID" \
    --arg cert_id "$CERT_ID" \
    '(.fields[]? | select(.name == "APP_ID") | .value) = $app_id |
     (.fields[]? | select(.name == "DEV_ID") | .value) = $dev_id |
     (.fields[]? | select(.name == "CERT_ID") | .value) = $cert_id')
  
  if [ -n "$USER_TOKEN" ]; then
    # Проверяем, есть ли уже поле USER_TOKEN
    HAS_TOKEN=$(echo "$UPDATED_JSON" | jq -r '.fields[]? | select(.name == "USER_TOKEN") | .name' || echo "")
    if [ -z "$HAS_TOKEN" ]; then
      # Добавляем новое поле
      UPDATED_JSON=$(echo "$UPDATED_JSON" | jq --arg token "$USER_TOKEN" \
        '.fields += [{"name": "USER_TOKEN", "value": $token, "type": 0}]')
    else
      # Обновляем существующее поле
      UPDATED_JSON=$(echo "$UPDATED_JSON" | jq --arg token "$USER_TOKEN" \
        '(.fields[]? | select(.name == "USER_TOKEN") | .value) = $token')
    fi
  fi
  
  # Сохраняем обновления
  echo "$UPDATED_JSON" | bw encode | bw edit item "$ITEM_ID" > /dev/null 2>&1
  
  if [ $? -eq 0 ]; then
    echo "✅ Keys updated successfully!"
  else
    echo "❌ Failed to update keys"
    exit 1
  fi
fi

echo ""
echo "✅ All done! Keys saved to Bitwarden."
echo ""
echo "Next steps:"
echo "  1. Sync to .env: make sync-env"
echo "  2. Verify: cat .env | grep EBAY"


