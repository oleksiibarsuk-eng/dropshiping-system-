#!/usr/bin/env bash
set -e

# Скрипт параллельного деплоя всех компонентов системы
# Использование: ./scripts/deploy_parallel.sh

# Цвета для вывода
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Директория для логов
LOG_DIR="/tmp/deploy_parallel_logs"
mkdir -p "$LOG_DIR"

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
  command -v "$1" >/dev/null 2>&1
}

# Получить корневую директорию проекта
get_project_root() {
  local script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  echo "$(cd "$script_dir/.." && pwd)"
}

PROJECT_ROOT=$(get_project_root)
cd "$PROJECT_ROOT"

# Результаты деплоя (используем обычные переменные для совместимости с bash 3.2)
WEB_DASHBOARD_RESULT=""
SUPABASE_FUNCTIONS_RESULT=""
N8N_WORKFLOWS_RESULT=""
WEB_DASHBOARD_PID=""
SUPABASE_FUNCTIONS_PID=""
N8N_WORKFLOWS_PID=""

# Функция деплоя Web Dashboard на Vercel
deploy_web_dashboard() {
  local log_file="$LOG_DIR/web_dashboard.log"
  local name="Web Dashboard"
  
  echo "[$(date +%H:%M:%S)] Начало деплоя $name" > "$log_file"
  
  if [ ! -d "web" ] || [ ! -f "web/package.json" ]; then
    echo "[$(date +%H:%M:%S)] ❌ Web Dashboard не найден" >> "$log_file"
    WEB_DASHBOARD_RESULT="skipped"
    return 0
  fi
  
  if ! check_cmd "node"; then
    echo "[$(date +%H:%M:%S)] ❌ Node.js не установлен" >> "$log_file"
    WEB_DASHBOARD_RESULT="failed"
    return 1
  fi
  
  cd web
  
  # Установка зависимостей если нужно
  if [ ! -d "node_modules" ]; then
    echo "[$(date +%H:%M:%S)] Установка зависимостей..." >> "$log_file"
    if check_cmd "pnpm"; then
      pnpm install --no-frozen-lockfile >> "$log_file" 2>&1
    elif check_cmd "npm"; then
      npm install >> "$log_file" 2>&1
    else
      echo "[$(date +%H:%M:%S)] ❌ Менеджер пакетов не найден" >> "$log_file"
      WEB_DASHBOARD_RESULT="failed"
      cd ..
      return 1
    fi
  fi
  
  # Сборка
  echo "[$(date +%H:%M:%S)] Сборка для production..." >> "$log_file"
  if check_cmd "pnpm"; then
    pnpm run build >> "$log_file" 2>&1
  else
    npm run build >> "$log_file" 2>&1
  fi
  
  # Деплой на Vercel
  if check_cmd "vercel"; then
    echo "[$(date +%H:%M:%S)] Деплой на Vercel..." >> "$log_file"
    if vercel --prod --yes >> "$log_file" 2>&1; then
      echo "[$(date +%H:%M:%S)] ✅ Деплой завершен успешно" >> "$log_file"
      WEB_DASHBOARD_RESULT="success"
      cd ..
      return 0
    else
      echo "[$(date +%H:%M:%S)] ❌ Ошибка при деплое на Vercel" >> "$log_file"
      WEB_DASHBOARD_RESULT="failed"
      cd ..
      return 1
    fi
  else
    echo "[$(date +%H:%M:%S)] ⚠️  Vercel CLI не установлен, сборка завершена" >> "$log_file"
    WEB_DASHBOARD_RESULT="built"
    cd ..
    return 0
  fi
}

# Функция деплоя Supabase Edge Functions
deploy_supabase_functions() {
  local log_file="$LOG_DIR/supabase_functions.log"
  local name="Supabase Functions"
  
  echo "[$(date +%H:%M:%S)] Начало деплоя $name" > "$log_file"
  
  if ! check_cmd "supabase"; then
    echo "[$(date +%H:%M:%S)] ❌ Supabase CLI не установлен" >> "$log_file"
    SUPABASE_FUNCTIONS_RESULT="failed"
    return 1
  fi
  
  # Проверка подключения
  if ! supabase projects list &>/dev/null; then
    echo "[$(date +%H:%M:%S)] ⚠️  Необходимо войти в Supabase (supabase login)" >> "$log_file"
    SUPABASE_FUNCTIONS_RESULT="failed"
    return 1
  fi
  
  # Проверка связи с проектом
  if [ ! -f ".supabase/config.toml" ]; then
    echo "[$(date +%H:%M:%S)] ⚠️  Проект не связан (supabase link)" >> "$log_file"
    SUPABASE_FUNCTIONS_RESULT="failed"
    return 1
  fi
  
  # Использование существующего скрипта деплоя
  if [ -f "scripts/deploy_ai_router.sh" ]; then
    echo "[$(date +%H:%M:%S)] Запуск deploy_ai_router.sh..." >> "$log_file"
    if bash scripts/deploy_ai_router.sh >> "$log_file" 2>&1; then
      echo "[$(date +%H:%M:%S)] ✅ Деплой завершен успешно" >> "$log_file"
      SUPABASE_FUNCTIONS_RESULT="success"
      return 0
    else
      echo "[$(date +%H:%M:%S)] ❌ Ошибка при деплое" >> "$log_file"
      SUPABASE_FUNCTIONS_RESULT="failed"
      return 1
    fi
  else
    # Прямой деплой функции
    echo "[$(date +%H:%M:%S)] Прямой деплой функции ai-router..." >> "$log_file"
    if supabase functions deploy ai-router >> "$log_file" 2>&1; then
      echo "[$(date +%H:%M:%S)] ✅ Деплой завершен успешно" >> "$log_file"
      SUPABASE_FUNCTIONS_RESULT="success"
      return 0
    else
      echo "[$(date +%H:%M:%S)] ❌ Ошибка при деплое" >> "$log_file"
      SUPABASE_FUNCTIONS_RESULT="failed"
      return 1
    fi
  fi
}

# Функция проверки и подготовки n8n workflows
deploy_n8n_workflows() {
  local log_file="$LOG_DIR/n8n_workflows.log"
  local name="n8n Workflows"
  
  echo "[$(date +%H:%M:%S)] Начало проверки $name" > "$log_file"
  
  if [ ! -d "n8n-workflows" ]; then
    echo "[$(date +%H:%M:%S)] ⚠️  Директория n8n-workflows не найдена" >> "$log_file"
    N8N_WORKFLOWS_RESULT="skipped"
    return 0
  fi
  
  local workflow_count=$(find n8n-workflows -name "*.json" 2>/dev/null | wc -l | tr -d ' ')
  
  if [ "$workflow_count" -eq 0 ]; then
    echo "[$(date +%H:%M:%S)] ⚠️  n8n workflows не найдены" >> "$log_file"
    N8N_WORKFLOWS_RESULT="skipped"
    return 0
  fi
  
  echo "[$(date +%H:%M:%S)] ✅ Найдено $workflow_count workflow(s)" >> "$log_file"
  echo "[$(date +%H:%M:%S)] ℹ️  Импортируйте их вручную в ваш n8n instance" >> "$log_file"
  echo "[$(date +%H:%M:%S)] ℹ️  См. документацию: docs/SETUP_N8N.md" >> "$log_file"
  
  # Список найденных workflows
  echo "[$(date +%H:%M:%S)] Найденные workflows:" >> "$log_file"
  find n8n-workflows -name "*.json" -exec basename {} \; >> "$log_file" 2>&1
  
  N8N_WORKFLOWS_RESULT="ready"
  return 0
}

# Функция запуска всех деплоев параллельно
run_parallel() {
  heading "Параллельный деплой всех компонентов"
  
  info "Запуск деплоев в фоновом режиме..."
  info "Логи сохраняются в: $LOG_DIR"
  echo
  
  # Запуск деплоя Web Dashboard в фоне
  deploy_web_dashboard &
  WEB_DASHBOARD_PID=$!
  
  # Запуск деплоя Supabase Functions в фоне
  deploy_supabase_functions &
  SUPABASE_FUNCTIONS_PID=$!
  
  # Запуск проверки n8n workflows в фоне
  deploy_n8n_workflows &
  N8N_WORKFLOWS_PID=$!
  
  # Ожидание завершения всех процессов
  info "Ожидание завершения деплоев..."
  echo
  
  info "Ожидание завершения: Web Dashboard (PID: $WEB_DASHBOARD_PID)"
  wait $WEB_DASHBOARD_PID || true
  
  info "Ожидание завершения: Supabase Functions (PID: $SUPABASE_FUNCTIONS_PID)"
  wait $SUPABASE_FUNCTIONS_PID || true
  
  info "Ожидание завершения: n8n Workflows (PID: $N8N_WORKFLOWS_PID)"
  wait $N8N_WORKFLOWS_PID || true
  
  echo
  info "Все деплои завершены"
}

# Функция сбора и вывода результатов
collect_results() {
  heading "Результаты деплоя"
  
  local success_count=0
  local failed_count=0
  local skipped_count=0
  local built_count=0
  local ready_count=0
  
  # Web Dashboard
  case "$WEB_DASHBOARD_RESULT" in
    "success")
      success "Web Dashboard: ✅ Успешно"
      ((success_count++))
      ;;
    "failed")
      error "Web Dashboard: ❌ Ошибка"
      ((failed_count++))
      ;;
    "skipped")
      warning "Web Dashboard: ⏭️  Пропущено"
      ((skipped_count++))
      ;;
    "built")
      info "Web Dashboard: 📦 Собран (не задеплоен)"
      ((built_count++))
      ;;
  esac
  
  # Supabase Functions
  case "$SUPABASE_FUNCTIONS_RESULT" in
    "success")
      success "Supabase Functions: ✅ Успешно"
      ((success_count++))
      ;;
    "failed")
      error "Supabase Functions: ❌ Ошибка"
      ((failed_count++))
      ;;
    "skipped")
      warning "Supabase Functions: ⏭️  Пропущено"
      ((skipped_count++))
      ;;
  esac
  
  # n8n Workflows
  case "$N8N_WORKFLOWS_RESULT" in
    "ready")
      info "n8n Workflows: ✅ Готов к импорту"
      ((ready_count++))
      ;;
    "skipped")
      warning "n8n Workflows: ⏭️  Пропущено"
      ((skipped_count++))
      ;;
  esac
  
  echo
  echo "=========================================="
  echo "Итоговая статистика:"
  echo "  ✅ Успешно: $success_count"
  echo "  ❌ Ошибки: $failed_count"
  echo "  ⏭️  Пропущено: $skipped_count"
  if [ $built_count -gt 0 ]; then
    echo "  📦 Собрано: $built_count"
  fi
  if [ $ready_count -gt 0 ]; then
    echo "  ✅ Готово: $ready_count"
  fi
  echo "=========================================="
  echo
  
  # Показать логи ошибок
  if [ $failed_count -gt 0 ]; then
    heading "Логи ошибок"
    if [ "$WEB_DASHBOARD_RESULT" = "failed" ] && [ -f "$LOG_DIR/web_dashboard.log" ]; then
      echo -e "${RED}Логи для Web Dashboard:${NC}"
      tail -20 "$LOG_DIR/web_dashboard.log"
      echo
    fi
    if [ "$SUPABASE_FUNCTIONS_RESULT" = "failed" ] && [ -f "$LOG_DIR/supabase_functions.log" ]; then
      echo -e "${RED}Логи для Supabase Functions:${NC}"
      tail -20 "$LOG_DIR/supabase_functions.log"
      echo
    fi
  fi
  
  # Показать расположение всех логов
  echo
  info "Все логи сохранены в: $LOG_DIR"
  echo "  - web_dashboard.log"
  echo "  - supabase_functions.log"
  echo "  - n8n_workflows.log"
  echo
  
  # Возврат кода ошибки если есть неудачи
  if [ $failed_count -gt 0 ]; then
    return 1
  else
    return 0
  fi
}

# Главная функция
main() {
  echo -e "${BLUE}🚀 Параллельный деплой всех компонентов${NC}"
  echo "=========================================="
  echo
  
  # Очистка старых логов
  rm -rf "$LOG_DIR"
  mkdir -p "$LOG_DIR"
  
  # Запуск параллельного деплоя
  run_parallel
  
  # Сбор результатов
  collect_results
  
  local exit_code=$?
  
  if [ $exit_code -eq 0 ]; then
    echo
    success "Деплой завершен успешно!"
    echo
    info "Следующие шаги:"
    echo "  1. Проверьте развернутые компоненты"
    echo "  2. Настройте environment variables в Vercel (если нужно)"
    echo "  3. Импортируйте n8n workflows вручную"
    echo "  4. Протестируйте все компоненты"
    echo
  else
    echo
    error "Деплой завершен с ошибками"
    echo
    warning "Рекомендации:"
    echo "  1. Проверьте логи в $LOG_DIR"
    echo "  2. Убедитесь, что все инструменты установлены"
    echo "  3. Проверьте настройки подключений"
    echo
  fi
  
  return $exit_code
}

# Запуск
main "$@"

