#!/usr/bin/env bash
set -euo pipefail

# Скрипт полного развертывания всех компонентов системы
# Использование: ./scripts/deploy_all.sh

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
  command -v "$1" >/dev/null 2>&1
}

# Главная функция
main() {
  echo -e "${BLUE}🚀 Полное развертывание всех компонентов системы${NC}"
  echo "=========================================="
  echo
  
  local errors=0
  
  # Шаг 1: Проверка готовности системы
  heading "Шаг 1: Проверка готовности системы"
  
  if [ -f "scripts/check_system_ready.sh" ]; then
    if bash scripts/check_system_ready.sh > /tmp/check_output.log 2>&1; then
      success "Система готова к развертыванию"
    else
      local exit_code=$?
      warning "Обнаружены проблемы в системе"
      cat /tmp/check_output.log | tail -20
      read -p "Продолжить развертывание несмотря на проблемы? (y/n) " -n 1 -r
      echo
      if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        error "Развертывание отменено"
        exit 1
      fi
    fi
  else
    warning "Скрипт проверки не найден, пропускаем проверку"
  fi
  
  # Шаг 2: Развертывание AI Router в Supabase
  heading "Шаг 2: Развертывание AI Router в Supabase"
  
  if [ -f "scripts/deploy_ai_router.sh" ]; then
    if check_cmd "supabase"; then
      read -p "Развернуть AI Router в Supabase? (y/n) " -n 1 -r
      echo
      if [[ $REPLY =~ ^[Yy]$ ]]; then
        if bash scripts/deploy_ai_router.sh; then
          success "AI Router развернут"
        else
          error "Ошибка при развертывании AI Router"
          errors=$((errors + 1))
        fi
      else
        info "Пропущено развертывание AI Router"
      fi
    else
      warning "Supabase CLI не установлен, пропущено развертывание AI Router"
      info "Установите: npm install -g supabase"
    fi
  else
    warning "Скрипт deploy_ai_router.sh не найден"
  fi
  
  # Шаг 3: Развертывание Web Dashboard (если существует)
  heading "Шаг 3: Развертывание Web Dashboard"
  
  if [ -d "web" ] && [ -f "web/package.json" ]; then
    if check_cmd "node"; then
      read -p "Развернуть Web Dashboard? (y/n) " -n 1 -r
      echo
      if [[ $REPLY =~ ^[Yy]$ ]]; then
        info "Сборка Web Dashboard..."
        cd web
        
        if [ ! -d "node_modules" ]; then
          info "Установка зависимостей..."
          if check_cmd "pnpm"; then
            pnpm install
          elif check_cmd "npm"; then
            npm install
          else
            error "Не найден менеджер пакетов"
            errors=$((errors + 1))
            cd ..
            continue
          fi
        fi
        
        info "Сборка для production..."
        if check_cmd "pnpm"; then
          pnpm run build || npm run build
        else
          npm run build
        fi
        
        cd ..
        
        read -p "Деплоить на Vercel? (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
          if check_cmd "vercel"; then
            info "Деплой на Vercel..."
            cd web
            vercel --prod || warning "Ошибка при деплое на Vercel"
            cd ..
          else
            warning "Vercel CLI не установлен"
            info "Установите: npm install -g vercel"
            info "Или используйте: make web-deploy"
          fi
        else
          success "Web Dashboard собран, но не задеплоен"
        fi
      else
        info "Пропущено развертывание Web Dashboard"
      fi
    else
      warning "Node.js не установлен, пропущено развертывание Web Dashboard"
    fi
  else
    info "Web Dashboard не найден, пропущено"
  fi
  
  # Шаг 4: Проверка n8n workflows
  heading "Шаг 4: Проверка n8n workflows"
  
  if [ -d "n8n-workflows" ]; then
    local workflow_count=$(find n8n-workflows -name "*.json" 2>/dev/null | wc -l | tr -d ' ')
    if [ "$workflow_count" -gt 0 ]; then
      success "Найдено $workflow_count n8n workflow(s)"
      info "Импортируйте их вручную в ваш n8n instance"
      info "См. документацию: docs/SETUP_N8N.md"
    else
      warning "n8n workflows не найдены"
    fi
  else
    warning "Директория n8n-workflows не найдена"
  fi
  
  # Шаг 5: Финальная проверка
  heading "Шаг 5: Финальная проверка"
  
  if [ $errors -eq 0 ]; then
    success "Развертывание завершено успешно!"
    echo
    info "Следующие шаги:"
    echo "  1. Проверьте развернутые компоненты: make validate"
    echo "  2. Настройте платформы: make setup-interactive"
    echo "  3. Следуйте инструкциям: docs/PHASE_0_CHECKLIST.md"
    echo
    return 0
  else
    error "Развертывание завершено с ошибками ($errors)"
    echo
    warning "Рекомендации:"
    echo "  1. Проверьте логи выше"
    echo "  2. Убедитесь, что все инструменты установлены"
    echo "  3. Запустите: make validate"
    echo
    return 1
  fi
}

# Запуск
main "$@"

