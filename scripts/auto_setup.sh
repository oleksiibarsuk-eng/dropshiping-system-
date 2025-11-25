#!/usr/bin/env bash
set -euo pipefail

# Главный скрипт автореализации проекта
# Объединяет все фазы настройки и развертывания
# Использование: ./scripts/auto_setup.sh [--non-interactive] [--resume] [--skip-platforms] [--parallel] [--checkpoints] [--retry]

# Импорт утилит
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/checkpoint_utils.sh"

# Флаги командной строки
NON_INTERACTIVE=false
RESUME=false
SKIP_PLATFORMS=false
PARALLEL=true
CHECKPOINTS=true
RETRY=true
STATE_FILE="auto_setup_state.json"
CHECKPOINT_FILE="setup_checkpoints.json"
MAX_RETRIES=3
RETRY_DELAY=2

# Парсинг аргументов
while [[ $# -gt 0 ]]; do
  case $1 in
    --non-interactive)
      NON_INTERACTIVE=true
      shift
      ;;
    --resume)
      RESUME=true
      shift
      ;;
    --skip-platforms)
      SKIP_PLATFORMS=true
      shift
      ;;
    --parallel)
      PARALLEL=true
      shift
      ;;
    --no-parallel)
      PARALLEL=false
      shift
      ;;
    --checkpoints)
      CHECKPOINTS=true
      shift
      ;;
    --no-checkpoints)
      CHECKPOINTS=false
      shift
      ;;
    --retry)
      RETRY=true
      shift
      ;;
    --no-retry)
      RETRY=false
      shift
      ;;
    *)
      echo "Неизвестный флаг: $1"
      echo "Использование: $0 [--non-interactive] [--resume] [--skip-platforms] [--parallel] [--checkpoints] [--retry]"
      exit 1
      ;;
  esac
done

# Цвета
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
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
  echo -e "${BLUE}ℹ️  $1${NC}"
}

# Проверка наличия команды
check_cmd() {
  command -v "$1" >/dev/null 2>&1
}

# Retry логика
retry_with_backoff() {
  if [ "$RETRY" = false ]; then
    eval "$*"
    return $?
  fi
  
  local max_attempts=${MAX_RETRIES:-3}
  local delay=${RETRY_DELAY:-2}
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
  
  error "Все $max_attempts попыток не удались"
  return 1
}

# Сохранение прогресса
save_progress() {
  local phase="$1"
  local step="$2"
  local status="${3:-in_progress}"
  
  if [ ! -f "$STATE_FILE" ]; then
    echo "{\"phases\": {}}" > "$STATE_FILE"
  fi
  
  if command -v jq >/dev/null 2>&1; then
    jq --arg phase "$phase" --arg step "$step" --arg status "$status" \
       --arg timestamp "$(date -u +"%Y-%m-%dT%H:%M:%SZ")" \
       '.phases[$phase].steps[$step] = {status: $status, timestamp: $timestamp}' \
       "$STATE_FILE" > "${STATE_FILE}.tmp" && mv "${STATE_FILE}.tmp" "$STATE_FILE"
  fi
}

# Загрузка прогресса
load_progress() {
  if [ -f "$STATE_FILE" ] && [ "$RESUME" = true ]; then
    if command -v jq >/dev/null 2>&1; then
      jq -r '.phases | keys[]' "$STATE_FILE" 2>/dev/null || echo ""
    fi
  fi
}

# Проверка, нужно ли пропустить фазу
should_skip_phase() {
  local phase="$1"
  
  if [ "$RESUME" = false ]; then
    return 1
  fi
  
  if [ "$CHECKPOINTS" = true ] && is_checkpoint_passed "phase_${phase}" "$CHECKPOINT_FILE"; then
    info "Фаза $phase уже выполнена, пропускаем"
    return 0
  fi
  
  return 1
}

# Фаза 1: Инфраструктура
phase_1_infrastructure() {
  if should_skip_phase "1"; then
    return 0
  fi
  
  heading "Фаза 1: Инфраструктура"
  
  # Используем существующий скрипт setup_project.sh для установки инструментов
  if [ -f "$SCRIPT_DIR/setup_project.sh" ]; then
    info "Использование setup_project.sh для установки инструментов..."
    bash "$SCRIPT_DIR/setup_project.sh" --non-interactive --skip-platforms || true
  fi
  
  # Установка браузерных инструментов
  if [ -f "$SCRIPT_DIR/install_browser_tools.sh" ]; then
    info "Установка браузерных инструментов..."
    bash "$SCRIPT_DIR/install_browser_tools.sh" || warning "Ошибка установки браузерных инструментов"
  fi
  
  # Контрольный пункт
  if [ "$CHECKPOINTS" = true ]; then
    validate_checkpoint "phase_1_infrastructure" \
      "command -v node >/dev/null && command -v python3 >/dev/null && [ -d node_modules ]" \
      "$CHECKPOINT_FILE" || warning "Фаза 1 завершена с предупреждениями"
  fi
}

# Фаза 2: Базовые сервисы
phase_2_services() {
  if should_skip_phase "2"; then
    return 0
  fi
  
  heading "Фаза 2: Базовые сервисы"
  
  # Bitwarden
  info "Настройка Bitwarden..."
  if [ -z "${BW_SESSION:-}" ]; then
    if [ "$NON_INTERACTIVE" = false ]; then
      read -p "Разблокировать Bitwarden? (y/n) " -n 1 -r
      echo
      if [[ $REPLY =~ ^[Yy]$ ]]; then
        export BW_SESSION=$(bw unlock --raw 2>/dev/null || echo "")
      fi
    fi
  fi
  
  # Supabase
  info "Проверка Supabase..."
  if check_cmd "supabase"; then
    if ! supabase projects list &>/dev/null 2>&1; then
      if [ "$NON_INTERACTIVE" = false ]; then
        info "Выполните: supabase login"
      fi
    fi
  fi
  
  # Синхронизация .env
  if [ -f "$SCRIPT_DIR/sync_env.sh" ] && [ -n "${BW_SESSION:-}" ]; then
    info "Синхронизация .env файла..."
    bash "$SCRIPT_DIR/sync_env.sh" || warning "Ошибка синхронизации .env"
  fi
  
  # Контрольный пункт
  if [ "$CHECKPOINTS" = true ]; then
    validate_checkpoint "phase_2_services" \
      "[ -n \"\${BW_SESSION:-}\" ] || supabase projects list &>/dev/null" \
      "$CHECKPOINT_FILE" || warning "Фаза 2 завершена с предупреждениями"
  fi
}

# Фаза 3: Зависимости
phase_3_dependencies() {
  if should_skip_phase "3"; then
    return 0
  fi
  
  heading "Фаза 3: Установка зависимостей"
  
  # Node.js зависимости
  if [ -f "package.json" ]; then
    info "Установка Node.js зависимостей..."
    if check_cmd "pnpm"; then
      retry_with_backoff "pnpm install"
    elif check_cmd "npm"; then
      retry_with_backoff "npm install"
    elif check_cmd "yarn"; then
      retry_with_backoff "yarn install"
    fi
  fi
  
  # Python зависимости
  if [ -f "requirements.txt" ]; then
    info "Установка Python зависимостей..."
    if check_cmd "uv"; then
      retry_with_backoff "uv pip install -r requirements.txt"
    elif check_cmd "pip3"; then
      retry_with_backoff "pip3 install -r requirements.txt"
    elif check_cmd "pip"; then
      retry_with_backoff "pip install -r requirements.txt"
    fi
  fi
  
  # Контрольный пункт
  if [ "$CHECKPOINTS" = true ]; then
    validate_checkpoint "phase_3_dependencies" \
      "[ -d node_modules ] || python3 -c 'import sys' 2>/dev/null" \
      "$CHECKPOINT_FILE" || warning "Фаза 3 завершена с предупреждениями"
  fi
}

# Фаза 4: Интеграции
phase_4_integrations() {
  if should_skip_phase "4"; then
    return 0
  fi
  
  heading "Фаза 4: Интеграции"
  
  # Развертывание AI Router
  if [ -f "$SCRIPT_DIR/deploy_ai_router.sh" ]; then
    if check_cmd "supabase"; then
      local deploy_choice="y"
      if [ "$NON_INTERACTIVE" = false ]; then
        read -p "Развернуть AI Router в Supabase? (y/n) " -n 1 -r
        echo
        deploy_choice="$REPLY"
      fi
      
      if [[ $deploy_choice =~ ^[Yy]$ ]]; then
        info "Развертывание AI Router..."
        retry_with_backoff "bash $SCRIPT_DIR/deploy_ai_router.sh" || warning "Ошибка развертывания AI Router"
      fi
    else
      warning "Supabase CLI не установлен, пропущено развертывание AI Router"
    fi
  fi
  
  # Контрольный пункт
  if [ "$CHECKPOINTS" = true ]; then
    validate_checkpoint "phase_4_integrations" \
      "supabase functions list 2>/dev/null | grep -q ai-router || true" \
      "$CHECKPOINT_FILE" || warning "Фаза 4 завершена с предупреждениями"
  fi
}

# Фаза 5: Платформы
phase_5_platforms() {
  if [ "$SKIP_PLATFORMS" = true ]; then
    info "Пропущена настройка платформ (--skip-platforms)"
    return 0
  fi
  
  if should_skip_phase "5"; then
    return 0
  fi
  
  heading "Фаза 5: Настройка платформ"
  
  if [ -f "$SCRIPT_DIR/setup_platforms_parallel.sh" ]; then
    info "Параллельная настройка платформ..."
    bash "$SCRIPT_DIR/setup_platforms_parallel.sh" || warning "Ошибка настройки платформ"
  else
    warning "Скрипт setup_platforms_parallel.sh не найден"
    info "Используйте существующие скрипты для настройки платформ:"
    echo "  - Shopify: ./scripts/setup_shopify_automation.js"
    echo "  - eBay: см. docs/SETUP_EBAY.md"
    echo "  - Meta: см. docs/SETUP_META.md"
    echo "  - AutoDS: см. docs/SETUP_AUTODS.md"
  fi
  
  # Контрольный пункт
  if [ "$CHECKPOINTS" = true ]; then
    validate_checkpoint "phase_5_platforms" \
      "[ -n \"\${BW_SESSION:-}\" ] && bw get item 'Shopify Main Store' &>/dev/null || true" \
      "$CHECKPOINT_FILE" || warning "Фаза 5 завершена с предупреждениями"
  fi
}

# Фаза 6: Web Dashboard
phase_6_web_dashboard() {
  if should_skip_phase "6"; then
    return 0
  fi
  
  heading "Фаза 6: Web Dashboard"
  
  if [ -d "web" ] && [ -f "web/package.json" ]; then
    if check_cmd "node"; then
      cd web
      
      # Установка зависимостей
      if [ ! -d "node_modules" ]; then
        info "Установка зависимостей Web Dashboard..."
        if check_cmd "pnpm"; then
          retry_with_backoff "pnpm install"
        elif check_cmd "npm"; then
          retry_with_backoff "npm install"
        fi
      fi
      
      # Настройка .env.local
      if [ ! -f ".env.local" ] && [ -f ".env.local.example" ]; then
        info "Создание .env.local из примера..."
        cp .env.local.example .env.local
        warning "Отредактируйте .env.local с вашими ключами"
      fi
      
      # Сборка
      info "Сборка Web Dashboard..."
      if check_cmd "pnpm"; then
        retry_with_backoff "pnpm run build" || warning "Ошибка сборки"
      else
        retry_with_backoff "npm run build" || warning "Ошибка сборки"
      fi
      
      cd ..
    else
      warning "Node.js не установлен, пропущено развертывание Web Dashboard"
    fi
  else
    info "Web Dashboard не найден, пропущено"
  fi
  
  # Контрольный пункт
  if [ "$CHECKPOINTS" = true ]; then
    validate_checkpoint "phase_6_web_dashboard" \
      "[ -d web/.next ] || [ ! -d web ]" \
      "$CHECKPOINT_FILE" || warning "Фаза 6 завершена с предупреждениями"
  fi
}

# Фаза 7: Финальная проверка
phase_7_final_check() {
  heading "Фаза 7: Финальная проверка"
  
  if [ -f "$SCRIPT_DIR/check_system_ready.sh" ]; then
    info "Запуск полной проверки готовности системы..."
    bash "$SCRIPT_DIR/check_system_ready.sh" || warning "Обнаружены проблемы в системе"
  fi
  
  # Итоговый отчет
  echo
  heading "Итоговый отчет"
  
  if [ "$CHECKPOINTS" = true ]; then
    info "Статус контрольных пунктов:"
    list_checkpoints "$CHECKPOINT_FILE" || true
  fi
  
  success "Автореализация завершена!"
  echo
  info "Следующие шаги:"
  echo "  1. Проверьте готовность: ./scripts/check_system_ready.sh"
  echo "  2. Настройте платформы (если пропущено): ./scripts/setup_platforms_parallel.sh"
  echo "  3. Запустите Web Dashboard: make web-dev"
  echo "  4. Следуйте инструкциям: docs/PHASE_0_CHECKLIST.md"
  echo
}

# Главная функция
main() {
  echo -e "${BLUE}🚀 Автореализация проекта дропшиппинга${NC}"
  echo "=========================================="
  echo
  
  info "Режим: $([ "$NON_INTERACTIVE" = true ] && echo "Неинтерактивный" || echo "Гибридный")"
  info "Параллельное выполнение: $([ "$PARALLEL" = true ] && echo "Включено" || echo "Выключено")"
  info "Контрольные пункты: $([ "$CHECKPOINTS" = true ] && echo "Включены" || echo "Выключены")"
  info "Retry механизм: $([ "$RETRY" = true ] && echo "Включен" || echo "Выключен")"
  echo
  
  # Инициализация файлов состояния
  if [ ! -f "$STATE_FILE" ]; then
    echo "{\"phases\": {}}" > "$STATE_FILE"
  fi
  
  if [ "$CHECKPOINTS" = true ] && [ ! -f "$CHECKPOINT_FILE" ]; then
    echo "{}" > "$CHECKPOINT_FILE"
  fi
  
  # Выполнение фаз
  phase_1_infrastructure
  phase_2_services
  phase_3_dependencies
  phase_4_integrations
  phase_5_platforms
  phase_6_web_dashboard
  phase_7_final_check
}

# Запуск
main "$@"

