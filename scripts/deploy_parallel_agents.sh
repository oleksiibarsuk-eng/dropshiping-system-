#!/usr/bin/env bash
set -e

# Параллельный деплой с использованием агентов
# Использование: ./scripts/deploy_parallel_agents.sh

# Цвета для вывода
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

LOG_DIR="/tmp/deploy_agents_logs"
mkdir -p "$LOG_DIR"

heading() {
  echo
  echo -e "${BLUE}========================================${NC}"
  echo -e "${BLUE}$1${NC}"
  echo -e "${BLUE}========================================${NC}"
  echo
}

success() { echo -e "${GREEN}✅ $1${NC}"; }
warning() { echo -e "${YELLOW}⚠️  $1${NC}"; }
error() { echo -e "${RED}❌ $1${NC}"; }
info() { echo -e "${CYAN}ℹ️  $1${NC}"; }

check_cmd() { command -v "$1" >/dev/null 2>&1; }

get_project_root() {
  local script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  echo "$(cd "$script_dir/.." && pwd)"
}

PROJECT_ROOT=$(get_project_root)
cd "$PROJECT_ROOT"

# Файлы результатов
AGENT1_RESULT_FILE="$LOG_DIR/agent1_result.txt"
AGENT2_RESULT_FILE="$LOG_DIR/agent2_result.txt"
AGENT3_RESULT_FILE="$LOG_DIR/agent3_result.txt"
AGENT4_RESULT_FILE="$LOG_DIR/agent4_result.txt"

# Агент 1: Frontend/Web Dashboard (GPT-5.1/Claude)
agent_1_frontend() {
  local log_file="$LOG_DIR/agent1_frontend.log"
  local name="Agent 1: Frontend/Web Dashboard"
  
  echo "[$(date +%H:%M:%S)] $name - Начало работы" > "$log_file"
  
  if [ ! -d "web" ] || [ ! -f "web/package.json" ]; then
    echo "[$(date +%H:%M:%S)] ❌ Web Dashboard не найден" >> "$log_file"
    echo "skipped" > "$AGENT1_RESULT_FILE"
    return 0
  fi
  
  cd web
  
  # Установка зависимостей
  if [ ! -d "node_modules" ]; then
    echo "[$(date +%H:%M:%S)] Установка зависимостей..." >> "$log_file"
    if check_cmd "pnpm"; then
      pnpm install --no-frozen-lockfile >> "$log_file" 2>&1
    elif check_cmd "npm"; then
      npm install >> "$log_file" 2>&1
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
      echo "[$(date +%H:%M:%S)] ✅ Деплой завершен" >> "$log_file"
      echo "success" > "$AGENT1_RESULT_FILE"
      cd ..
      return 0
    else
      echo "[$(date +%H:%M:%S)] ❌ Ошибка деплоя" >> "$log_file"
      echo "failed" > "$AGENT1_RESULT_FILE"
      cd ..
      return 1
    fi
  else
    echo "[$(date +%H:%M:%S)] ⚠️  Vercel CLI не установлен" >> "$log_file"
    echo "built" > "$AGENT1_RESULT_FILE"
    cd ..
    return 0
  fi
}

# Агент 2: Backend/Supabase Functions (GPT-5.1/DeepSeek)
agent_2_backend() {
  local log_file="$LOG_DIR/agent2_backend.log"
  local name="Agent 2: Backend/Supabase"
  
  echo "[$(date +%H:%M:%S)] $name - Начало работы" > "$log_file"
  
  if ! check_cmd "supabase"; then
    echo "[$(date +%H:%M:%S)] ❌ Supabase CLI не установлен" >> "$log_file"
    echo "failed" > "$AGENT2_RESULT_FILE"
    return 1
  fi
  
  # Проверка подключения
  if ! supabase projects list &>/dev/null; then
    echo "[$(date +%H:%M:%S)] ⚠️  Требуется supabase login" >> "$log_file"
    echo "failed" > "$AGENT2_RESULT_FILE"
    return 1
  fi
  
  # Проверка связи
  if [ ! -f ".supabase/config.toml" ]; then
    echo "[$(date +%H:%M:%S)] ⚠️  Требуется supabase link" >> "$log_file"
    echo "failed" > "$AGENT2_RESULT_FILE"
    return 1
  fi
  
  # Деплой функции
  if [ -f "scripts/deploy_ai_router.sh" ]; then
    echo "[$(date +%H:%M:%S)] Запуск deploy_ai_router.sh..." >> "$log_file"
    if bash scripts/deploy_ai_router.sh >> "$log_file" 2>&1; then
      echo "[$(date +%H:%M:%S)] ✅ Деплой завершен" >> "$log_file"
      echo "success" > "$AGENT2_RESULT_FILE"
      return 0
    else
      echo "[$(date +%H:%M:%S)] ❌ Ошибка деплоя" >> "$log_file"
      echo "failed" > "$AGENT2_RESULT_FILE"
      return 1
    fi
  else
    echo "[$(date +%H:%M:%S)] Прямой деплой ai-router..." >> "$log_file"
    if supabase functions deploy ai-router >> "$log_file" 2>&1; then
      echo "[$(date +%H:%M:%S)] ✅ Деплой завершен" >> "$log_file"
      echo "success" > "$AGENT2_RESULT_FILE"
      return 0
    else
      echo "[$(date +%H:%M:%S)] ❌ Ошибка деплоя" >> "$log_file"
      echo "failed" > "$AGENT2_RESULT_FILE"
      return 1
    fi
  fi
}

# Агент 3: DevOps/Infrastructure (Claude/Gemini)
agent_3_devops() {
  local log_file="$LOG_DIR/agent3_devops.log"
  local name="Agent 3: DevOps/Infrastructure"
  
  echo "[$(date +%H:%M:%S)] $name - Начало работы" > "$log_file"
  
  # Проверка инструментов
  local missing_tools=()
  
  if ! check_cmd "node"; then
    missing_tools+=("node")
  fi
  if ! check_cmd "pnpm"; then
    if ! check_cmd "npm"; then
      missing_tools+=("npm/pnpm")
    fi
  fi
  if ! check_cmd "git"; then
    missing_tools+=("git")
  fi
  
  if [ ${#missing_tools[@]} -gt 0 ]; then
    echo "[$(date +%H:%M:%S)] ⚠️  Отсутствуют: ${missing_tools[*]}" >> "$log_file"
    echo "warning" > "$AGENT3_RESULT_FILE"
  else
    echo "[$(date +%H:%M:%S)] ✅ Все инструменты установлены" >> "$log_file"
    echo "success" > "$AGENT3_RESULT_FILE"
  fi
  
  # Проверка структуры проекта
  local missing_dirs=()
  [ ! -d "web" ] && missing_dirs+=("web")
  [ ! -d "scripts" ] && missing_dirs+=("scripts")
  [ ! -d "supabase" ] && missing_dirs+=("supabase")
  [ ! -d "n8n-workflows" ] && missing_dirs+=("n8n-workflows")
  
  if [ ${#missing_dirs[@]} -gt 0 ]; then
    echo "[$(date +%H:%M:%S)] ⚠️  Отсутствуют директории: ${missing_dirs[*]}" >> "$log_file"
  else
    echo "[$(date +%H:%M:%S)] ✅ Структура проекта OK" >> "$log_file"
  fi
  
  return 0
}

# Агент 4: Documentation/n8n Workflows (Claude/Gemini)
agent_4_documentation() {
  local log_file="$LOG_DIR/agent4_documentation.log"
  local name="Agent 4: Documentation/n8n"
  
  echo "[$(date +%H:%M:%S)] $name - Начало работы" > "$log_file"
  
  if [ ! -d "n8n-workflows" ]; then
    echo "[$(date +%H:%M:%S)] ⚠️  Директория n8n-workflows не найдена" >> "$log_file"
    echo "skipped" > "$AGENT4_RESULT_FILE"
    return 0
  fi
  
  local workflow_count=$(find n8n-workflows -name "*.json" 2>/dev/null | wc -l | tr -d ' ')
  
  if [ "$workflow_count" -eq 0 ]; then
    echo "[$(date +%H:%M:%S)] ⚠️  Workflows не найдены" >> "$log_file"
    echo "skipped" > "$AGENT4_RESULT_FILE"
    return 0
  fi
  
  echo "[$(date +%H:%M:%S)] ✅ Найдено $workflow_count workflow(s)" >> "$log_file"
  echo "[$(date +%H:%M:%S)] Список workflows:" >> "$log_file"
  find n8n-workflows -name "*.json" -exec basename {} \; >> "$log_file" 2>&1
  
  # Создание отчета
  local report_file="$LOG_DIR/n8n_workflows_report.txt"
  echo "n8n Workflows Report" > "$report_file"
  echo "===================" >> "$report_file"
  echo "Date: $(date)" >> "$report_file"
  echo "Total workflows: $workflow_count" >> "$report_file"
  echo "" >> "$report_file"
  echo "Workflows list:" >> "$report_file"
  find n8n-workflows -name "*.json" -exec basename {} \; >> "$report_file"
  
  echo "ready" > "$AGENT4_RESULT_FILE"
  return 0
}

# Функция отображения прогресса
show_progress() {
  local completed=$1
  local total=$2
  local percent=$((completed * 100 / total))
  local filled=$((percent / 2))
  local empty=$((50 - filled))
  
  printf "\r${CYAN}Прогресс: ["
  printf "%${filled}s" | tr ' ' '█'
  printf "%${empty}s" | tr ' ' '░'
  printf "] %3d%% (%d/%d)${NC}" "$percent" "$completed" "$total"
}

# Запуск всех агентов параллельно
run_agents_parallel() {
  heading "Параллельный деплой с агентами"
  
  info "Запуск 4 агентов параллельно..."
  info "Логи: $LOG_DIR"
  echo
  
  # Запуск агентов в фоне
  agent_1_frontend &
  AGENT1_PID=$!
  
  agent_2_backend &
  AGENT2_PID=$!
  
  agent_3_devops &
  AGENT3_PID=$!
  
  agent_4_documentation &
  AGENT4_PID=$!
  
  info "Агенты запущены:"
  echo "  Agent 1 (Frontend): PID $AGENT1_PID"
  echo "  Agent 2 (Backend):  PID $AGENT2_PID"
  echo "  Agent 3 (DevOps):   PID $AGENT3_PID"
  echo "  Agent 4 (Docs):     PID $AGENT4_PID"
  echo
  
  info "Ожидание завершения..."
  echo
  
  # Отслеживание прогресса
  local completed=0
  local total=4
  local agent1_done=0
  local agent2_done=0
  local agent3_done=0
  local agent4_done=0
  
  # Функция проверки завершения процесса
  check_pid() {
    kill -0 "$1" 2>/dev/null && return 1 || return 0
  }
  
  # Мониторинг прогресса
  while [ $completed -lt $total ]; do
    sleep 0.3
    
    [ $agent1_done -eq 0 ] && check_pid $AGENT1_PID && {
      agent1_done=1
      completed=$((completed + 1))
    }
    [ $agent2_done -eq 0 ] && check_pid $AGENT2_PID && {
      agent2_done=1
      completed=$((completed + 1))
    }
    [ $agent3_done -eq 0 ] && check_pid $AGENT3_PID && {
      agent3_done=1
      completed=$((completed + 1))
    }
    [ $agent4_done -eq 0 ] && check_pid $AGENT4_PID && {
      agent4_done=1
      completed=$((completed + 1))
    }
    
    show_progress $completed $total
  done
  
  echo
  echo
  
  # Финальное ожидание всех процессов
  wait $AGENT1_PID || true
  wait $AGENT2_PID || true
  wait $AGENT3_PID || true
  wait $AGENT4_PID || true
  
  info "Все агенты завершили работу"
}

# Сбор результатов
collect_agent_results() {
  heading "Результаты работы агентов"
  
  local success=0
  local failed=0
  local skipped=0
  local warning=0
  local built=0
  local ready=0
  local total=4
  local completed=0
  
  # Чтение результатов из файлов
  local AGENT1_RESULT=$(cat "$AGENT1_RESULT_FILE" 2>/dev/null || echo "unknown")
  local AGENT2_RESULT=$(cat "$AGENT2_RESULT_FILE" 2>/dev/null || echo "unknown")
  local AGENT3_RESULT=$(cat "$AGENT3_RESULT_FILE" 2>/dev/null || echo "unknown")
  local AGENT4_RESULT=$(cat "$AGENT4_RESULT_FILE" 2>/dev/null || echo "unknown")
  
  # Agent 1
  case "$AGENT1_RESULT" in
    "success") success "Agent 1 (Frontend/Web): ✅ Успешно"; ((success++)); ((completed++)) ;;
    "failed") error "Agent 1 (Frontend/Web): ❌ Ошибка"; ((failed++)); ((completed++)) ;;
    "skipped") warning "Agent 1 (Frontend/Web): ⏭️  Пропущено"; ((skipped++)); ((completed++)) ;;
    "built") info "Agent 1 (Frontend/Web): 📦 Собран"; ((built++)); ((completed++)) ;;
  esac
  
  # Agent 2
  case "$AGENT2_RESULT" in
    "success") success "Agent 2 (Backend/Supabase): ✅ Успешно"; ((success++)); ((completed++)) ;;
    "failed") error "Agent 2 (Backend/Supabase): ❌ Ошибка"; ((failed++)); ((completed++)) ;;
    "skipped") warning "Agent 2 (Backend/Supabase): ⏭️  Пропущено"; ((skipped++)); ((completed++)) ;;
  esac
  
  # Agent 3
  case "$AGENT3_RESULT" in
    "success") success "Agent 3 (DevOps): ✅ Успешно"; ((success++)); ((completed++)) ;;
    "warning") warning "Agent 3 (DevOps): ⚠️  Предупреждения"; ((warning++)); ((completed++)) ;;
  esac
  
  # Agent 4
  case "$AGENT4_RESULT" in
    "ready") info "Agent 4 (Documentation): ✅ Готов"; ((ready++)); ((completed++)) ;;
    "skipped") warning "Agent 4 (Documentation): ⏭️  Пропущено"; ((skipped++)); ((completed++)) ;;
  esac
  
  # Прогресс-бар результатов
  echo
  if [ $total -gt 0 ]; then
    local progress_percent=$((completed * 100 / total))
    local progress_filled=$((progress_percent / 2))
    local progress_empty=$((50 - progress_filled))
    
    echo -e "${CYAN}Общий прогресс: ["
    printf "%${progress_filled}s" | tr ' ' '█'
    printf "%${progress_empty}s" | tr ' ' '░'
    echo -e "] ${progress_percent}% (${completed}/${total})${NC}"
    echo
  fi
  
  echo
  echo "=========================================="
  echo "Итоговая статистика:"
  echo "  ✅ Успешно: $success"
  echo "  ❌ Ошибки: $failed"
  echo "  ⚠️  Предупреждения: $warning"
  echo "  ⏭️  Пропущено: $skipped"
  [ $built -gt 0 ] && echo "  📦 Собрано: $built"
  [ $ready -gt 0 ] && echo "  ✅ Готово: $ready"
  echo "=========================================="
  echo
  
  # Показать логи ошибок
  if [ $failed -gt 0 ]; then
    heading "Логи ошибок"
    local AGENT1_RESULT=$(cat "$AGENT1_RESULT_FILE" 2>/dev/null || echo "")
    local AGENT2_RESULT=$(cat "$AGENT2_RESULT_FILE" 2>/dev/null || echo "")
    
    [ "$AGENT1_RESULT" = "failed" ] && [ -f "$LOG_DIR/agent1_frontend.log" ] && {
      echo -e "${RED}Agent 1 (Frontend):${NC}"
      tail -15 "$LOG_DIR/agent1_frontend.log"
      echo
    }
    [ "$AGENT2_RESULT" = "failed" ] && [ -f "$LOG_DIR/agent2_backend.log" ] && {
      echo -e "${RED}Agent 2 (Backend):${NC}"
      tail -15 "$LOG_DIR/agent2_backend.log"
      echo
    }
  fi
  
  echo
  info "Все логи сохранены в: $LOG_DIR"
  echo "  - agent1_frontend.log"
  echo "  - agent2_backend.log"
  echo "  - agent3_devops.log"
  echo "  - agent4_documentation.log"
  echo
  
  [ $failed -gt 0 ] && return 1 || return 0
}

# Главная функция
main() {
  echo -e "${BLUE}🤖 Параллельный деплой с агентами${NC}"
  echo "=========================================="
  echo
  
  rm -rf "$LOG_DIR"
  mkdir -p "$LOG_DIR"
  
  run_agents_parallel
  collect_agent_results
  
  local exit_code=$?
  
  if [ $exit_code -eq 0 ]; then
    echo
    success "Деплой завершен успешно!"
    echo
    info "Следующие шаги:"
    echo "  1. Проверьте развернутые компоненты"
    echo "  2. Настройте environment variables"
    echo "  3. Импортируйте n8n workflows"
    echo
  else
    echo
    error "Деплой завершен с ошибками"
    echo
    warning "См. DEPLOY_ISSUES.md для решения проблем"
    echo
  fi
  
  return $exit_code
}

main "$@"

