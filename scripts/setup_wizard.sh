#!/usr/bin/env bash
set -euo pipefail

# Интерактивный мастер настройки проекта
# Задает вопросы о текущем состоянии и предоставляет пошаговые инструкции
# Использование: ./scripts/setup_wizard.sh

# Цвета для вывода
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Файл статуса
STATUS_FILE="PROJECT_SETUP_STATUS.json"

# Функции для вывода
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

# Функция для вопроса да/нет
ask_yes_no() {
  local prompt="$1"
  local default="${2:-n}"
  
  if [ "$default" = "y" ]; then
    prompt="$prompt (Y/n): "
  else
    prompt="$prompt (y/N): "
  fi
  
  read -p "$prompt" -n 1 -r
  echo
  
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    return 0
  elif [[ $REPLY =~ ^[Nn]$ ]] || [ -z "$REPLY" ]; then
    return 1
  else
    # Повторяем вопрос при неверном ответе
    ask_yes_no "$1" "$default"
  fi
}

# Функция для выбора из списка
ask_choice() {
  local prompt="$1"
  shift
  local options=("$@")
  
  echo "$prompt"
  for i in "${!options[@]}"; do
    echo "  $((i+1)). ${options[i]}"
  done
  
  while true; do
    read -p "Выберите номер (1-${#options[@]}): " choice
    if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le "${#options[@]}" ]; then
      echo $((choice-1))
      return
    else
      echo "Неверный выбор. Попробуйте снова."
    fi
  done
}

# Обновление статуса в JSON файле
update_status() {
  local key="$1"
  local value="$2"
  
  if [ ! -f "$STATUS_FILE" ]; then
    echo "{}" > "$STATUS_FILE"
  fi
  
  # Используем jq если доступен, иначе простую замену
  if command -v jq >/dev/null 2>&1; then
    jq ".$key = $value" "$STATUS_FILE" > "${STATUS_FILE}.tmp" && mv "${STATUS_FILE}.tmp" "$STATUS_FILE"
  else
    # Простая замена без jq (ограниченная функциональность)
    warning "jq не найден, статус не обновлен"
  fi
}

# Открытие документа
open_doc() {
  local doc_path="$1"
  
  if [ -f "$doc_path" ]; then
    info "Открываю документ: $doc_path"
    if command -v open >/dev/null 2>&1; then
      open "$doc_path" 2>/dev/null || true
    elif command -v xdg-open >/dev/null 2>&1; then
      xdg-open "$doc_path" 2>/dev/null || true
    else
      info "Файл находится по пути: $(pwd)/$doc_path"
    fi
  else
    warning "Документ не найден: $doc_path"
  fi
}

# Проверка готовности компонента
check_component() {
  local component="$1"
  local check_command="$2"
  
  if eval "$check_command" &>/dev/null; then
    return 0
  else
    return 1
  fi
}

# Раздел: Инструменты разработки
setup_tools() {
  heading "Инструменты разработки"
  
  info "Проверяю установленные инструменты..."
  
  if ask_yes_no "Запустить автоматическую проверку и установку инструментов?" "y"; then
    if [ -f "scripts/setup_project.sh" ]; then
      bash scripts/setup_project.sh
    else
      error "Скрипт setup_project.sh не найден"
    fi
  else
    info "Пропущена автоматическая установка инструментов"
  fi
}

# Раздел: Bitwarden и секреты
setup_secrets() {
  heading "Управление секретами (Bitwarden)"
  
  if ! command -v bw >/dev/null 2>&1; then
    error "Bitwarden CLI не установлен"
    info "Установите: brew install bitwarden-cli"
    return
  fi
  
  if [ -z "${BW_SESSION:-}" ]; then
    warning "Bitwarden не разблокирован"
    if ask_yes_no "Разблокировать Bitwarden сейчас?" "y"; then
      if BW_SESSION=$(bw unlock --raw 2>/dev/null); then
        export BW_SESSION
        success "Bitwarden разблокирован"
      else
        error "Не удалось разблокировать Bitwarden"
        return
      fi
    fi
  else
    success "Bitwarden сессия активна"
  fi
  
  if ask_yes_no "Синхронизировать .env файл из Bitwarden?" "y"; then
    if [ -f "scripts/sync_env.sh" ]; then
      bash scripts/sync_env.sh
    else
      error "Скрипт sync_env.sh не найден"
    fi
  fi
  
  info "Для сохранения API ключей используйте скрипты в scripts/:"
  echo "  - scripts/save_shopify_keys_to_bitwarden.sh"
  echo "  - scripts/save_ebay_keys_to_bitwarden.sh"
  echo "  - scripts/save_autods_keys_to_bitwarden.sh"
  echo "  - scripts/save_telegram_keys_to_bitwarden.sh"
}

# Раздел: Supabase
setup_supabase() {
  heading "Настройка Supabase"
  
  if ! command -v supabase >/dev/null 2>&1; then
    error "Supabase CLI не установлен"
    info "Установите: brew install supabase/tap/supabase"
    return
  fi
  
  # Проверка логина
  if ! supabase projects list &>/dev/null 2>&1; then
    warning "Необходимо войти в Supabase"
    if ask_yes_no "Выполнить вход в Supabase?" "y"; then
      supabase login
    fi
  else
    success "Вход в Supabase выполнен"
  fi
  
  # Проверка связи с проектом
  if [ ! -f ".supabase/config.toml" ]; then
    warning "Проект не связан с Supabase"
    if ask_yes_no "Связать проект с Supabase?" "y"; then
      read -p "Введите project ref: " project_ref
      if [ -n "$project_ref" ]; then
        supabase link --project-ref "$project_ref"
      fi
    fi
  else
    success "Проект связан с Supabase"
  fi
  
  # Развертывание AI Router
  if ask_yes_no "Развернуть AI Router?" "y"; then
    if [ -f "scripts/deploy_ai_router.sh" ]; then
      bash scripts/deploy_ai_router.sh
    else
      error "Скрипт deploy_ai_router.sh не найден"
    fi
  fi
}

# Раздел: Платформы
setup_platforms() {
  heading "Настройка платформ"
  
  local platforms=(
    "Shopify:docs/SETUP_SHOPIFY.md:30-45 минут"
    "eBay:docs/SETUP_EBAY.md:2-3 часа + верификация"
    "Meta Business:docs/SETUP_META.md:1-2 часа + верификация"
    "AutoDS:docs/SETUP_AUTODS.md:15-25 минут"
    "n8n:docs/SETUP_N8N.md:30-60 минут"
    "OpenAI:docs/SETUP_OPENAI.md:10-20 минут"
    "Telegram:docs/SETUP_TELEGRAM.md:5-10 минут"
  )
  
  info "Выберите платформу для настройки:"
  echo
  
  local platform_names=()
  for platform_info in "${platforms[@]}"; do
    IFS=':' read -r name doc time <<< "$platform_info"
    platform_names+=("$name ($time)")
  done
  
  local choice=$(ask_choice "Выберите платформу:" "${platform_names[@]}")
  IFS=':' read -r selected_name selected_doc selected_time <<< "${platforms[$choice]}"
  
  echo
  info "Настройка: $selected_name"
  info "Время: $selected_time"
  echo
  
  if ask_yes_no "Открыть документацию по настройке $selected_name?" "y"; then
    open_doc "$selected_doc"
  fi
  
  info "После настройки платформы:"
  echo "  1. Сохраните API ключи в Bitwarden"
  echo "  2. Синхронизируйте .env файл: make sync-env"
  echo "  3. Проверьте готовность: ./scripts/check_system_ready.sh"
}

# Раздел: Проверка готовности
check_readiness() {
  heading "Проверка готовности системы"
  
  if ask_yes_no "Запустить полную проверку готовности?" "y"; then
    if [ -f "scripts/check_system_ready.sh" ]; then
      bash scripts/check_system_ready.sh
    else
      error "Скрипт check_system_ready.sh не найден"
    fi
  fi
}

# Главное меню
show_main_menu() {
  heading "Главное меню"
  
  local menu_options=(
    "Инструменты разработки"
    "Управление секретами (Bitwarden)"
    "Настройка Supabase"
    "Настройка платформ"
    "Проверка готовности системы"
    "Выход"
  )
  
  local choice=$(ask_choice "Выберите действие:" "${menu_options[@]}")
  
  case $choice in
    0) setup_tools ;;
    1) setup_secrets ;;
    2) setup_supabase ;;
    3) setup_platforms ;;
    4) check_readiness ;;
    5) 
      echo
      success "До свидания!"
      exit 0
      ;;
  esac
}

# Главная функция
main() {
  echo -e "${BLUE}🧙 Интерактивный мастер настройки проекта${NC}"
  echo "=========================================="
  echo
  
  # Проверка наличия необходимых скриптов
  if [ ! -f "scripts/setup_project.sh" ]; then
    error "Скрипт setup_project.sh не найден"
    exit 1
  fi
  
  # Основной цикл
  while true; do
    show_main_menu
    echo
    if ! ask_yes_no "Продолжить работу с мастером?" "y"; then
      break
    fi
  done
  
  echo
  heading "Итоги"
  info "Рекомендуемые следующие шаги:"
  echo "  1. Проверьте готовность: ./scripts/check_system_ready.sh"
  echo "  2. Следуйте инструкциям: docs/PHASE_0_CHECKLIST.md"
  echo "  3. Используйте документацию в docs/ для настройки платформ"
  echo
  success "Спасибо за использование мастера настройки!"
}

# Запуск
main "$@"

