#!/usr/bin/env bash
set -euo pipefail

# Параллельная настройка платформ через Chrome автоматизацию
# Использование: ./scripts/setup_platforms_parallel.sh

# Импорт утилит
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/checkpoint_utils.sh"

# Цвета
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

heading() {
  echo
  echo -e "${BLUE}========================================${NC}"
  echo -e "${BLUE}$1${NC}"
  echo -e "${BLUE}========================================${NC}"
  echo
}

success() {
  echo -e "${GREEN}✅ $1${NC}"
}

warning() {
  echo -e "${YELLOW}⚠️  $1${NC}"
}

error() {
  echo -e "${RED}❌ $1${NC}"
}

info() {
  echo -e "${CYAN}ℹ️  $1${NC}"
}

check_cmd() {
  command -v "$1" >/dev/null 2>&1
}

# Retry логика
retry_with_backoff() {
  local max_attempts=3
  local delay=5
  local attempt=1
  local command="$*"
  
  while [ $attempt -le $max_attempts ]; do
    if eval "$command"; then
      return 0
    else
      if [ $attempt -lt $max_attempts ]; then
        local wait_time=$((delay * attempt))
        warning "Попытка $attempt из $max_attempts не удалась. Повтор через ${wait_time}с..."
        sleep $wait_time
      fi
      attempt=$((attempt + 1))
    fi
  done
  
  return 1
}

# Настройка Shopify
setup_shopify() {
  heading "Настройка Shopify"
  
  if [ -f "$SCRIPT_DIR/setup_shopify_automation.js" ]; then
    if check_cmd "node"; then
      info "Запуск автоматизации Shopify через Puppeteer..."
      if retry_with_backoff "node $SCRIPT_DIR/setup_shopify_automation.js"; then
        success "Shopify настроен"
        return 0
      else
        warning "Ошибка автоматизации Shopify"
        info "Выполните вручную: node $SCRIPT_DIR/setup_shopify_automation.js"
        return 1
      fi
    else
      warning "Node.js не найден, пропущена автоматизация Shopify"
      return 1
    fi
  else
    warning "Скрипт setup_shopify_automation.js не найден"
    info "См. документацию: docs/SETUP_SHOPIFY.md"
    return 1
  fi
}

# Настройка eBay
setup_ebay() {
  heading "Настройка eBay"
  
  warning "Автоматизация eBay требует ручной верификации"
  info "Следуйте инструкциям: docs/SETUP_EBAY.md"
  info "После настройки сохраните ключи в Bitwarden:"
  echo "  ./scripts/save_ebay_keys_to_bitwarden.sh"
  
  return 0
}

# Настройка Meta
setup_meta() {
  heading "Настройка Meta Business"
  
  warning "Автоматизация Meta требует ручной верификации"
  info "Следуйте инструкциям: docs/SETUP_META.md"
  info "После настройки сохраните ключи в Bitwarden"
  
  return 0
}

# Настройка AutoDS
setup_autods() {
  heading "Настройка AutoDS"
  
  if [ -f "$SCRIPT_DIR/save_autods_keys_to_bitwarden.sh" ]; then
    info "Используйте скрипт для сохранения ключей AutoDS:"
    echo "  ./scripts/save_autods_keys_to_bitwarden.sh"
  else
    info "Следуйте инструкциям: docs/SETUP_AUTODS.md"
  fi
  
  return 0
}

# Главная функция
main() {
  echo -e "${BLUE}🔄 Параллельная настройка платформ${NC}"
  echo "=========================================="
  echo

  local errors=0

  # Параллельное выполнение
  info "Запуск параллельной настройки платформ..."
  echo

  # Shopify в фоне
  setup_shopify &
  local shopify_pid=$!

  # eBay в фоне (быстро, так как только инструкции)
  setup_ebay &
  local ebay_pid=$!

  # Meta в фоне (быстро, так как только инструкции)
  setup_meta &
  local meta_pid=$!

  # AutoDS в фоне (быстро, так как только инструкции)
  setup_autods &
  local autods_pid=$!

  # Ждем завершения всех процессов
  wait $shopify_pid || errors=$((errors + 1))
  wait $ebay_pid || true
  wait $meta_pid || true
  wait $autods_pid || true

  echo
  heading "Итоги настройки платформ"

  if [ $errors -eq 0 ]; then
    success "Все платформы обработаны"
  else
    warning "Некоторые платформы требуют ручной настройки"
  fi

  echo
  info "Следующие шаги:"
  echo "  1. Завершите ручную настройку платформ (если требуется)"
  echo "  2. Сохраните все API ключи в Bitwarden"
  echo "  3. Синхронизируйте .env: make sync-env"
  echo "  4. Проверьте готовность: ./scripts/check_system_ready.sh"
  echo
}

main "$@"

