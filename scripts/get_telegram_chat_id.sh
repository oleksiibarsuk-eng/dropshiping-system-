#!/usr/bin/env bash
set -euo pipefail

# Скрипт для получения Chat ID из Telegram Bot
# Использование: ./get_telegram_chat_id.sh <BOT_TOKEN>

check_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Error: Required command '$1' is not installed."
    exit 1
  fi
}

check_cmd curl
check_cmd jq

# Параметры командной строки
if [ $# -lt 1 ]; then
  echo "Usage: $0 <BOT_TOKEN>"
  echo ""
  echo "Example:"
  echo "  $0 '123456789:ABCdefGHIjklMNOpqrsTUVwxyz'"
  echo ""
  echo "Note:"
  echo "  1. Start a conversation with your bot in Telegram"
  echo "  2. Send any message to the bot (e.g., /start or 'Hello')"
  echo "  3. Run this script with your Bot Token"
  exit 1
fi

BOT_TOKEN="${1:-}"

# Проверка формата Bot Token
if [[ ! "$BOT_TOKEN" =~ ^[0-9]+:[A-Za-z0-9_-]+$ ]]; then
  echo "Error: Bot Token format is incorrect."
  echo "Expected format: '123456789:ABCdefGHIjklMNOpqrsTUVwxyz'"
  exit 1
fi

echo "Fetching updates from Telegram Bot..."
echo ""

# Получаем обновления
RESPONSE=$(curl -s "https://api.telegram.org/bot${BOT_TOKEN}/getUpdates")

# Проверяем успешность запроса
if echo "$RESPONSE" | jq -e '.ok == false' > /dev/null 2>&1; then
  ERROR_DESC=$(echo "$RESPONSE" | jq -r '.description // "Unknown error"')
  echo "❌ Error: $ERROR_DESC"
  echo ""
  echo "Common issues:"
  echo "  - Invalid Bot Token"
  echo "  - Bot Token revoked"
  echo "  - Network connectivity issues"
  exit 1
fi

# Извлекаем все Chat ID из обновлений
CHAT_IDS=$(echo "$RESPONSE" | jq -r '.result[]?.message?.chat | select(.id != null) | "\(.id)|\(.type)|\(.title // .first_name // "Unknown")"' | sort -u)

if [ -z "$CHAT_IDS" ]; then
  echo "⚠️  No messages found."
  echo ""
  echo "Please:"
  echo "  1. Start a conversation with your bot in Telegram"
  echo "  2. Send any message to the bot (e.g., /start or 'Hello')"
  echo "  3. Run this script again"
  exit 1
fi

echo "✅ Found Chat IDs:"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
printf "%-15s %-10s %s\n" "CHAT ID" "TYPE" "NAME"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

while IFS='|' read -r CHAT_ID CHAT_TYPE CHAT_NAME; do
  if [ "$CHAT_TYPE" = "private" ]; then
    TYPE_ICON="👤"
    TYPE_LABEL="Private"
  elif [ "$CHAT_TYPE" = "group" ] || [ "$CHAT_TYPE" = "supergroup" ]; then
    TYPE_ICON="👥"
    TYPE_LABEL="Group"
  else
    TYPE_ICON="💬"
    TYPE_LABEL="$CHAT_TYPE"
  fi
  
  printf "%-15s %s %-8s %s\n" "$CHAT_ID" "$TYPE_ICON" "$TYPE_LABEL" "$CHAT_NAME"
done <<< "$CHAT_IDS"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Извлекаем первый личный Chat ID (для удобства)
PERSONAL_CHAT_ID=$(echo "$RESPONSE" | jq -r '.result[]?.message?.chat | select(.type == "private") | .id' | head -n 1)

if [ -n "$PERSONAL_CHAT_ID" ]; then
  echo "💡 Personal Chat ID (for quick copy):"
  echo "   $PERSONAL_CHAT_ID"
  echo ""
fi

# Извлекаем групповые Chat ID
GROUP_CHAT_IDS=$(echo "$RESPONSE" | jq -r '.result[]?.message?.chat | select(.type == "group" or .type == "supergroup") | "\(.id):\(.title // "Group")"' | sort -u)

if [ -n "$GROUP_CHAT_IDS" ]; then
  echo "💡 Group Chat IDs (format for save script):"
  while IFS=':' read -r GROUP_ID GROUP_NAME; do
    echo "   $GROUP_ID:$GROUP_NAME"
  done <<< "$GROUP_CHAT_IDS"
  echo ""
  echo "   Full format for save script:"
  GROUP_FORMAT=$(echo "$GROUP_CHAT_IDS" | tr '\n' ',' | sed 's/,$//')
  echo "   $GROUP_FORMAT"
  echo ""
fi

echo "📝 Next steps:"
echo "   1. Copy the Chat ID you need"
echo "   2. Save it using:"
echo "      ./scripts/save_telegram_keys_to_bitwarden.sh \\"
echo "        '$BOT_TOKEN' \\"
echo "        '$PERSONAL_CHAT_ID' \\"
echo "        '$GROUP_FORMAT'  # if you have groups"
echo ""

