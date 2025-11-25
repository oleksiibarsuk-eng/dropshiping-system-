#!/usr/bin/env bash
set -euo pipefail

# Главный скрипт настройки проекта
# Автоматически проверяет и настраивает окружение для работы с проектом
# Использование: ./scripts/setup_project.sh [--non-interactive] [--resume] [--skip-platforms] [--parallel]

# Флаги командной строки
NON_INTERACTIVE=false
RESUME=false
SKIP_PLATFORMS=false
PARALLEL=false
STATE_FILE="auto_setup_state.json"
MAX_RETRIES=3
RETRY_DELAY=2

# Парсинг аргументов командной строки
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
    *)
      echo "Неизвестный флаг: $1"
      echo "Использование: $0 [--non-interactive] [--resume] [--skip-platforms] [--parallel]"
      exit 1
      ;;
  esac
done

# Цвета для вывода
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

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

# Проверка наличия команды
check_cmd() {
  if command -v "$1" >/dev/null 2>&1; then
    return 0
  else
    return 1
  fi
}

# Retry логика с экспоненциальной задержкой
retry_with_backoff() {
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

# Сохранение прогресса в JSON файл
save_progress() {
  local phase="$1"
  local step="$2"
  local status="${3:-in_progress}"
  
  if [ ! -f "$STATE_FILE" ]; then
    echo "{}" > "$STATE_FILE"
  fi
  
  if command -v jq >/dev/null 2>&1; then
    jq --arg phase "$phase" --arg step "$step" --arg status "$status" \
       --arg timestamp "$(date -u +"%Y-%m-%dT%H:%M:%SZ")" \
       '.phases[$phase].steps[$step] = {status: $status, timestamp: $timestamp}' \
       "$STATE_FILE" > "${STATE_FILE}.tmp" && mv "${STATE_FILE}.tmp" "$STATE_FILE"
  else
    # Простое сохранение без jq
    echo "{\"phase\": \"$phase\", \"step\": \"$step\", \"status\": \"$status\", \"timestamp\": \"$(date -u +"%Y-%m-%dT%H:%M:%SZ")\"}" >> "${STATE_FILE}.log"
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

# Контрольная точка - проверка состояния и сохранение
checkpoint() {
  local phase="$1"
  local step="$2"
  local command="$3"
  
  info "Контрольная точка: $phase -> $step"
  
  # Проверяем, не был ли этот шаг уже выполнен
  if [ "$RESUME" = true ]; then
    if command -v jq >/dev/null 2>&1 && [ -f "$STATE_FILE" ]; then
      local status=$(jq -r ".phases[\"$phase\"].steps[\"$step\"].status // \"\"" "$STATE_FILE" 2>/dev/null)
      if [ "$status" = "completed" ]; then
        success "Шаг уже выполнен, пропускаем"
        return 0
      fi
    fi
  fi
  
  # Если команда - "true", просто сохраняем прогресс
  if [ "$command" = "true" ]; then
    save_progress "$phase" "$step" "in_progress"
    return 0
  fi
  
  # Выполняем команду с retry
  if retry_with_backoff "$command"; then
    save_progress "$phase" "$step" "completed"
    return 0
  else
    save_progress "$phase" "$step" "failed"
    return 1
  fi
}

# Открытие документа в браузере/редакторе
open_document() {
  local doc_path="$1"
  if [ -f "$doc_path" ]; then
    if command -v open >/dev/null 2>&1; then
      open "$doc_path"
    elif command -v xdg-open >/dev/null 2>&1; then
      xdg-open "$doc_path"
    else
      info "Документ: $doc_path"
    fi
  else
    warning "Документ не найден: $doc_path"
  fi
}

# Установка браузерных инструментов для автоматизации
install_browser_tools() {
  heading "Установка браузерных инструментов"
  
  # Проверка Chrome
  if [ -d "/Applications/Google Chrome.app" ] || command -v google-chrome >/dev/null 2>&1 || command -v chromium >/dev/null 2>&1; then
    success "Chrome/Chromium найден"
  else
    warning "Chrome не найден. Установите Chrome для автоматизации платформ."
  fi
  
  # Установка Puppeteer (если нужно)
  if [ -f "package.json" ]; then
    if ! grep -q "puppeteer" package.json 2>/dev/null; then
      info "Установка Puppeteer для автоматизации браузера..."
      if check_cmd "pnpm"; then
        pnpm add -D puppeteer || npm install --save-dev puppeteer || true
      elif check_cmd "npm"; then
        npm install --save-dev puppeteer || true
      fi
    else
      success "Puppeteer уже в зависимостях"
    fi
  fi
  
  # Установка Selenium (Python)
  if [ -f "requirements.txt" ]; then
    if ! grep -q "selenium" requirements.txt 2>/dev/null; then
      info "Добавление Selenium в requirements.txt..."
      echo "selenium>=4.0.0" >> requirements.txt
      if check_cmd "pip3"; then
        pip3 install selenium || true
      fi
    else
      success "Selenium уже в зависимостях"
    fi
  fi
  
  # Проверка MCP browser extension
  if [ -f "$HOME/.cursor/mcp.json" ]; then
    if grep -q "browser-tools-mcp" "$HOME/.cursor/mcp.json" 2>/dev/null; then
      success "MCP browser extension настроен"
    else
      info "MCP browser extension не настроен. См. docs/SETUP_MCP_BROWSER.md"
    fi
  else
    info "MCP конфигурация не найдена. См. docs/SETUP_MCP_BROWSER.md"
  fi
}

# Проверка и установка инструментов через Homebrew
check_and_install_tools() {
  checkpoint "infrastructure" "check_tools" "true" || return 1
  
  heading "Проверка и установка инструментов"
  
  local missing_tools=()
  local tools_to_check=("git" "node" "python3" "bw" "jq" "docker")
  
  for tool in "${tools_to_check[@]}"; do
    if check_cmd "$tool"; then
      success "$tool установлен"
    else
      warning "$tool не найден"
      missing_tools+=("$tool")
    fi
  done
  
  # Проверка Supabase CLI
  if check_cmd "supabase"; then
    success "supabase CLI установлен"
  else
    warning "supabase CLI не найден"
    missing_tools+=("supabase")
  fi
  
  # Проверка pnpm
  if check_cmd "pnpm"; then
    success "pnpm установлен"
  else
    warning "pnpm не найден"
    missing_tools+=("pnpm")
  fi
  
  if [ ${#missing_tools[@]} -gt 0 ]; then
    echo
    warning "Найдены отсутствующие инструменты: ${missing_tools[*]}"
    
    local install_choice="n"
    if [ "$NON_INTERACTIVE" = true ]; then
      install_choice="y"
      info "Автоматический режим: установка через Homebrew"
    else
      read -p "Установить через Homebrew? (y/n) " -n 1 -r
      echo
      install_choice="$REPLY"
    fi
    
    if [[ $install_choice =~ ^[Yy]$ ]]; then
      if check_cmd "brew"; then
        info "Установка через Homebrew..."
        if [ -f "Brewfile" ]; then
          checkpoint "infrastructure" "install_tools" "brew bundle install" || return 1
        else
          error "Brewfile не найден"
          return 1
        fi
      else
        error "Homebrew не установлен. Установите его с https://brew.sh"
        return 1
      fi
    else
      warning "Пропущена установка инструментов. Установите их вручную."
    fi
  else
    success "Все необходимые инструменты установлены"
  fi
  
  save_progress "infrastructure" "check_tools" "completed"
  return 0
}

# Проверка структуры директорий
check_directory_structure() {
  heading "Проверка структуры директорий"
  
  local required_dirs=(
    "docs"
    "scripts"
    "n8n-workflows"
    "supabase/migrations"
    "supabase/functions"
    "config"
    "templates"
  )
  
  for dir in "${required_dirs[@]}"; do
    if [ -d "$dir" ]; then
      success "Директория $dir существует"
    else
      warning "Директория $dir отсутствует"
      read -p "Создать директорию $dir? (y/n) " -n 1 -r
      echo
      if [[ $REPLY =~ ^[Yy]$ ]]; then
        mkdir -p "$dir"
        success "Директория $dir создана"
      fi
    fi
  done
}

# Проверка Bitwarden сессии
check_bitwarden_session() {
  checkpoint "services" "check_bitwarden" "true" || return 1
  
  heading "Проверка Bitwarden"
  
  if ! check_cmd "bw"; then
    error "Bitwarden CLI не установлен"
    save_progress "services" "check_bitwarden" "failed"
    return 1
  fi
  
  if [ -z "${BW_SESSION:-}" ]; then
    warning "BW_SESSION не установлен"
    info "Для синхронизации .env файла необходимо разблокировать Bitwarden:"
    echo "  export BW_SESSION=\$(bw unlock --raw)"
    
    local unlock_choice="n"
    if [ "$NON_INTERACTIVE" = false ]; then
      read -p "Попробовать разблокировать сейчас? (y/n) " -n 1 -r
      echo
      unlock_choice="$REPLY"
    fi
    
    if [[ $unlock_choice =~ ^[Yy]$ ]]; then
      if retry_with_backoff "BW_SESSION=\$(bw unlock --raw 2>/dev/null) && export BW_SESSION"; then
        success "Bitwarden разблокирован"
        save_progress "services" "check_bitwarden" "completed"
        return 0
      else
        error "Не удалось разблокировать Bitwarden"
        save_progress "services" "check_bitwarden" "failed"
        return 1
      fi
    else
      warning "Пропущена проверка Bitwarden"
      save_progress "services" "check_bitwarden" "skipped"
      return 1
    fi
  else
    # Проверка валидности сессии
    if retry_with_backoff "bw status &>/dev/null"; then
      success "Bitwarden сессия активна"
      save_progress "services" "check_bitwarden" "completed"
      return 0
    else
      warning "Bitwarden сессия недействительна"
      info "Выполните: export BW_SESSION=\$(bw unlock --raw)"
      save_progress "services" "check_bitwarden" "failed"
      return 1
    fi
  fi
}

# Синхронизация .env файла
sync_env_file() {
  checkpoint "services" "sync_env" "true" || return 1
  
  heading "Синхронизация .env файла"
  
  if [ -z "${BW_SESSION:-}" ]; then
    warning "BW_SESSION не установлен, пропущена синхронизация .env"
    save_progress "services" "sync_env" "skipped"
    return 1
  fi
  
  if [ -f "scripts/sync_env.sh" ]; then
    info "Запуск скрипта синхронизации .env..."
    if checkpoint "services" "sync_env" "bash scripts/sync_env.sh"; then
      success ".env файл синхронизирован"
      return 0
    else
      warning "Ошибка при синхронизации .env файла"
      return 1
    fi
  else
    warning "Скрипт sync_env.sh не найден"
    save_progress "services" "sync_env" "failed"
    return 1
  fi
}

# Установка зависимостей (с поддержкой параллельного выполнения)
install_dependencies() {
  checkpoint "infrastructure" "install_dependencies" "true" || return 1
  
  heading "Установка зависимостей"
  
  local install_node=false
  local install_python=false
  
  # Node.js зависимости
  if [ -f "package.json" ]; then
    install_node=true
  fi
  
  # Python зависимости
  if [ -f "requirements.txt" ]; then
    install_python=true
  fi
  
  # Параллельная установка если возможно
  if [ "$PARALLEL" = true ] && [ "$install_node" = true ] && [ "$install_python" = true ]; then
    info "Параллельная установка Node.js и Python зависимостей..."
    
    # Node.js в фоне
    (
      if check_cmd "pnpm"; then
        checkpoint "infrastructure" "install_node_deps" "pnpm install"
      elif check_cmd "npm"; then
        checkpoint "infrastructure" "install_node_deps" "npm install"
      elif check_cmd "yarn"; then
        checkpoint "infrastructure" "install_node_deps" "yarn install"
      fi
    ) &
    local node_pid=$!
    
    # Python в фоне
    (
      if check_cmd "uv"; then
        checkpoint "infrastructure" "install_python_deps" "uv pip install -r requirements.txt"
      elif check_cmd "pip3"; then
        checkpoint "infrastructure" "install_python_deps" "pip3 install -r requirements.txt"
      elif check_cmd "pip"; then
        checkpoint "infrastructure" "install_python_deps" "pip install -r requirements.txt"
      fi
    ) &
    local python_pid=$!
    
    # Ждем завершения обоих процессов
    wait $node_pid && success "Node.js зависимости установлены" || error "Ошибка установки Node.js зависимостей"
    wait $python_pid && success "Python зависимости установлены" || error "Ошибка установки Python зависимостей"
  else
    # Последовательная установка
    if [ "$install_node" = true ]; then
      info "Установка Node.js зависимостей..."
      if check_cmd "pnpm"; then
        checkpoint "infrastructure" "install_node_deps" "pnpm install"
      elif check_cmd "npm"; then
        checkpoint "infrastructure" "install_node_deps" "npm install"
      elif check_cmd "yarn"; then
        checkpoint "infrastructure" "install_node_deps" "yarn install"
      else
        error "Не найден менеджер пакетов (pnpm/npm/yarn)"
        save_progress "infrastructure" "install_node_deps" "failed"
        return 1
      fi
      success "Node.js зависимости установлены"
    else
      info "package.json не найден, пропущена установка Node.js зависимостей"
    fi
    
    if [ "$install_python" = true ]; then
      info "Установка Python зависимостей..."
      if check_cmd "uv"; then
        checkpoint "infrastructure" "install_python_deps" "uv pip install -r requirements.txt"
      elif check_cmd "pip3"; then
        checkpoint "infrastructure" "install_python_deps" "pip3 install -r requirements.txt"
      elif check_cmd "pip"; then
        checkpoint "infrastructure" "install_python_deps" "pip install -r requirements.txt"
      else
        error "Не найден pip/uv для установки Python зависимостей"
        save_progress "infrastructure" "install_python_deps" "failed"
        return 1
      fi
      success "Python зависимости установлены"
    else
      info "requirements.txt не найден, пропущена установка Python зависимостей"
    fi
  fi
  
  save_progress "infrastructure" "install_dependencies" "completed"
  return 0
}

# Проверка подключения к Supabase
check_supabase_connection() {
  heading "Проверка подключения к Supabase"
  
  if ! check_cmd "supabase"; then
    warning "Supabase CLI не установлен"
    return 1
  fi
  
  # Проверка логина
  if supabase projects list &>/dev/null; then
    success "Подключение к Supabase установлено"
    
    # Проверка связи с проектом
    if [ -f ".supabase/config.toml" ]; then
      success "Проект связан с Supabase"
      return 0
    else
      warning "Проект не связан с Supabase"
      info "Для связи выполните: supabase link --project-ref YOUR_PROJECT_REF"
      return 1
    fi
  else
    warning "Необходимо войти в Supabase"
    info "Выполните: supabase login"
    return 1
  fi
}

# Попытка автоматического развертывания AI Router
deploy_ai_router() {
  checkpoint "integrations" "deploy_ai_router" "true" || return 1
  
  heading "Развертывание AI Router"
  
  if [ -f "scripts/deploy_ai_router.sh" ]; then
    local deploy_choice="n"
    if [ "$NON_INTERACTIVE" = true ]; then
      deploy_choice="y"
      info "Автоматический режим: развертывание AI Router"
    else
      read -p "Попытаться автоматически развернуть AI Router? (y/n) " -n 1 -r
      echo
      deploy_choice="$REPLY"
    fi
    
    if [[ $deploy_choice =~ ^[Yy]$ ]]; then
      info "Запуск скрипта развертывания AI Router..."
      if checkpoint "integrations" "deploy_ai_router" "bash scripts/deploy_ai_router.sh"; then
        success "AI Router развернут"
        return 0
      else
        warning "Автоматическое развертывание AI Router не удалось"
        info "Выполните вручную: ./scripts/deploy_ai_router.sh"
        open_document "docs/SETUP_AI_ROUTER.md"
        return 1
      fi
    else
      info "Пропущено автоматическое развертывание AI Router"
      save_progress "integrations" "deploy_ai_router" "skipped"
      return 1
    fi
  else
    warning "Скрипт deploy_ai_router.sh не найден"
    save_progress "integrations" "deploy_ai_router" "failed"
    return 1
  fi
}

# Генерация отчета о готовности
generate_readiness_report() {
  heading "Отчет о готовности системы"
  
  local report_file="PROJECT_SETUP_STATUS.json"
  
  # Создание базовой структуры отчета
  cat > "$report_file" <<EOF
{
  "setup_date": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "tools": {
    "git": $(check_cmd "git" && echo "true" || echo "false"),
    "node": $(check_cmd "node" && echo "true" || echo "false"),
    "python3": $(check_cmd "python3" && echo "true" || echo "false"),
    "bw": $(check_cmd "bw" && echo "true" || echo "false"),
    "jq": $(check_cmd "jq" && echo "true" || echo "false"),
    "supabase": $(check_cmd "supabase" && echo "true" || echo "false"),
    "docker": $(check_cmd "docker" && echo "true" || echo "false"),
    "pnpm": $(check_cmd "pnpm" && echo "true" || echo "false")
  },
  "environment": {
    "env_file_exists": $([ -f ".env" ] && echo "true" || echo "false"),
    "bitwarden_session": $([ -n "${BW_SESSION:-}" ] && echo "true" || echo "false")
  },
  "supabase": {
    "linked": $([ -f ".supabase/config.toml" ] && echo "true" || echo "false"),
    "logged_in": $(supabase projects list &>/dev/null && echo "true" || echo "false")
  },
  "dependencies": {
    "node_installed": $([ -d "node_modules" ] && echo "true" || echo "false"),
    "python_installed": $(python3 -c "import sys; sys.exit(0)" 2>/dev/null && echo "true" || echo "false")
  }
}
EOF
  
  success "Отчет сохранен в $report_file"
  info "Для детальной проверки выполните: ./scripts/check_system_ready.sh"
}

# Главная функция
main() {
  echo -e "${BLUE}🚀 Автоматическая настройка проекта${NC}"
  echo "=========================================="
  echo
  
  if [ "$RESUME" = true ]; then
    info "Режим продолжения: загрузка прогресса..."
    local completed_phases=$(load_progress)
    if [ -n "$completed_phases" ]; then
      info "Найдены завершенные фазы: $completed_phases"
    fi
  fi
  
  # Проверка .gitignore
  if [ ! -f ".gitignore" ]; then
    error ".gitignore не найден! Это критично для безопасности."
    exit 1
  fi
  
  # Инициализация файла состояния
  if [ ! -f "$STATE_FILE" ]; then
    echo "{\"phases\": {}}" > "$STATE_FILE"
  fi
  
  # Фаза 1: Инфраструктура (параллельно если возможно)
  heading "Фаза 1: Инфраструктура"
  check_and_install_tools
  check_directory_structure
  install_browser_tools  # Установка браузерных инструментов
  
  # Фаза 2: Базовые сервисы (параллельно если возможно)
  heading "Фаза 2: Базовые сервисы"
  if [ "$PARALLEL" = true ]; then
    check_bitwarden_session &
    local bw_pid=$!
    check_supabase_connection &
    local supabase_pid=$!
    wait $bw_pid || true
    wait $supabase_pid || true
  else
    check_bitwarden_session || true
    check_supabase_connection || true
  fi
  sync_env_file || true  # Не критично, продолжаем
  
  # Фаза 3: Зависимости
  heading "Фаза 3: Установка зависимостей"
  install_dependencies
  
  # Фаза 4: Интеграции
  heading "Фаза 4: Интеграции"
  deploy_ai_router || true  # Не критично, продолжаем
  
  # Фаза 5: Платформы (пропускаем если флаг установлен)
  if [ "$SKIP_PLATFORMS" = false ]; then
    heading "Фаза 5: Настройка платформ"
    info "Для настройки платформ используйте:"
    echo "  ./scripts/auto_setup_platforms.sh"
    echo "  или следуйте инструкциям в docs/PHASE_0_CHECKLIST.md"
    open_document "docs/PHASE_0_CHECKLIST.md"
  else
    info "Пропущена настройка платформ (--skip-platforms)"
  fi
  
  # Финальная проверка и отчет
  generate_readiness_report
  
  echo
  heading "Настройка завершена"
  echo
  success "Основные шаги выполнены"
  info "Следующие шаги:"
  echo "  1. Проверьте готовность системы: ./scripts/check_system_ready.sh"
  echo "  2. Запустите интерактивный мастер: ./scripts/setup_wizard.sh"
  if [ "$SKIP_PLATFORMS" = false ]; then
    echo "  3. Настройте платформы: ./scripts/auto_setup_platforms.sh"
  fi
  echo "  4. Следуйте инструкциям в docs/PHASE_0_CHECKLIST.md для ручной настройки платформ"
  echo
  info "Прогресс сохранен в: $STATE_FILE"
  echo
}

# Запуск
main "$@"

