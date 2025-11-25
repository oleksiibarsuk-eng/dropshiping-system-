#!/bin/bash

# Скрипт для настройки Cursor согласно Quickstart
# https://cursor.com/docs/get-started/quickstart

set -e

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Функции для вывода
heading() {
    echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
}

success() {
    echo -e "${GREEN}✅ $1${NC}"
}

info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

error() {
    echo -e "${RED}❌ $1${NC}"
}

# Проверка установки Cursor
check_cursor() {
    heading "Проверка установки Cursor"
    
    # Проверка через Applications
    if [ -d "/Applications/Cursor.app" ]; then
        success "Cursor установлен в /Applications/Cursor.app"
        return 0
    fi
    
    # Проверка через команду cursor
    if command -v cursor >/dev/null 2>&1; then
        success "Cursor доступен через команду 'cursor'"
        return 0
    fi
    
    warning "Cursor не найден"
    info "Установите Cursor с https://cursor.sh/"
    return 1
}

# Проверка открытия проекта в Cursor
check_project_open() {
    heading "Проверка открытия проекта"
    
    local project_path="$(pwd)"
    info "Текущий проект: $project_path"
    
    if [ -d ".cursor" ]; then
        success "Проект настроен для Cursor (.cursor директория существует)"
    else
        warning "Проект не настроен для Cursor"
        info "Откройте проект в Cursor: cursor ."
    fi
}

# Проверка Cursor Rules
check_cursor_rules() {
    heading "Проверка Cursor Rules"
    
    local rules_dir=".cursor/rules"
    
    if [ ! -d "$rules_dir" ]; then
        warning "Директория правил не найдена"
        return 1
    fi
    
    local rules_count=$(find "$rules_dir" -name "*.mdc" -type f 2>/dev/null | wc -l | tr -d ' ')
    
    if [ "$rules_count" -gt 0 ]; then
        success "Найдено правил: $rules_count"
        echo ""
        info "Список правил:"
        find "$rules_dir" -name "*.mdc" -type f | while read -r rule; do
            local rule_name=$(basename "$rule")
            echo "  - $rule_name"
        done
    else
        warning "Правила не найдены"
    fi
    
    # Проверка style-guide правила
    if [ -f "$rules_dir/style-guide.mdc" ]; then
        success "Style-guide правило создано"
    else
        info "Style-guide правило будет создано автоматически"
    fi
}

# Проверка MCP серверов
check_mcp_servers() {
    heading "Проверка MCP серверов"
    
    local mcp_config="$HOME/.cursor/mcp.json"
    
    if [ ! -f "$mcp_config" ]; then
        warning "MCP конфигурация не найдена"
        info "Создание базовой конфигурации..."
        
        mkdir -p "$(dirname "$mcp_config")"
        cat > "$mcp_config" << 'EOF'
{
  "mcpServers": {
    "cursor-browser-extension": {
      "command": "npx",
      "args": [
        "-y",
        "@agentdeskai/browser-tools-mcp@1.2.0"
      ]
    }
  }
}
EOF
        success "MCP конфигурация создана"
        info "Перезапустите Cursor для применения изменений"
        return 0
    fi
    
    success "MCP конфигурация найдена"
    
    # Проверка browser extension
    if grep -q "browser-tools-mcp\|browser-extension" "$mcp_config" 2>/dev/null; then
        success "Browser Extension MCP настроен"
    else
        warning "Browser Extension MCP не настроен"
        info "Добавьте в $mcp_config или см. docs/SETUP_MCP_BROWSER.md"
    fi
    
    # Показываем список MCP серверов
    echo ""
    info "Настроенные MCP серверы:"
    if command -v jq >/dev/null 2>&1; then
        jq -r '.mcpServers | keys[]' "$mcp_config" 2>/dev/null | while read -r server; do
            echo "  - $server"
        done
    else
        grep -o '"[^"]*":' "$mcp_config" | sed 's/":$//' | sed 's/^"//' | while read -r server; do
            echo "  - $server"
        done
    fi
}

# Создание примера для тестирования Tab
create_tab_example() {
    heading "Создание примера для тестирования Tab"
    
    local example_file="examples/cursor-tab-example.js"
    mkdir -p examples
    
    if [ ! -f "$example_file" ]; then
        cat > "$example_file" << 'EOF'
// Пример для тестирования Tab автодополнения
// Начните вводить: function calculate

// Попробуйте:
// 1. Введите: function calculate
// 2. Нажмите Tab для автодополнения
// 3. Cursor предложит параметры и тело функции

// Примеры для тестирования:
// - function process
// - const api
// - class Product
// - async function fetch
EOF
        success "Пример файл создан: $example_file"
        info "Откройте файл в Cursor и попробуйте Tab автодополнение"
    else
        info "Пример файл уже существует: $example_file"
    fi
}

# Создание примера для тестирования Inline Edit
create_inline_edit_example() {
    heading "Создание примера для тестирования Inline Edit"
    
    local example_file="examples/cursor-inline-edit-example.js"
    mkdir -p examples
    
    if [ ! -f "$example_file" ]; then
        cat > "$example_file" << 'EOF'
// Пример для тестирования Inline Edit (Cmd+K)
// Выделите функцию и нажмите Cmd+K

function calculatePrice(cost, margin) {
  return cost * (1 + margin / 100);
}

// Попробуйте:
// 1. Выделите функцию calculatePrice
// 2. Нажмите Cmd+K (macOS) или Ctrl+K (Windows/Linux)
// 3. Введите: "add validation for negative values"
// 4. Нажмите Return для применения

// Другие примеры инструкций:
// - "make this function async"
// - "add error handling"
// - "add JSDoc documentation"
// - "refactor to use arrow function"
EOF
        success "Пример файл создан: $example_file"
        info "Откройте файл в Cursor и попробуйте Inline Edit"
    else
        info "Пример файл уже существует: $example_file"
    fi
}

# Проверка горячих клавиш
show_keyboard_shortcuts() {
    heading "Горячие клавиши Cursor"
    
    echo "Основные команды:"
    echo ""
    echo "  Tab              - Принять автодополнение"
    echo "  Cmd+K / Ctrl+K   - Inline Edit (редактирование выделенного кода)"
    echo "  Cmd+I / Ctrl+I   - Открыть Chat с Agent"
    echo "  Cmd+Shift+P      - Command Palette"
    echo "  Cmd+Shift+J      - Settings"
    echo "  Cmd+O / Ctrl+O   - Открыть файл/папку"
    echo ""
    info "Подробнее: https://cursor.com/docs/configuration/kbd"
}

# Главная функция
main() {
    echo -e "${BLUE}"
    echo "╔════════════════════════════════════════════════════╗"
    echo "║   Cursor Quickstart Setup & Verification          ║"
    echo "║   https://cursor.com/docs/get-started/quickstart  ║"
    echo "╚════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    check_cursor
    check_project_open
    check_cursor_rules
    check_mcp_servers
    create_tab_example
    create_inline_edit_example
    show_keyboard_shortcuts
    
    heading "Итоги настройки"
    
    echo ""
    success "Настройка завершена!"
    echo ""
    info "Следующие шаги:"
    echo "  1. Откройте проект в Cursor (если еще не открыт)"
    echo "  2. Попробуйте Tab автодополнение в examples/cursor-tab-example.js"
    echo "  3. Попробуйте Inline Edit (Cmd+K) в examples/cursor-inline-edit-example.js"
    echo "  4. Откройте Chat (Cmd+I) и попросите Agent выполнить задачу"
    echo "  5. Создайте новое правило через Command Palette (Cmd+Shift+P)"
    echo ""
    info "Документация:"
    echo "  - docs/CURSOR_QUICKSTART_SETUP.md - Полная документация"
    echo "  - https://cursor.com/docs/get-started/quickstart - Официальный Quickstart"
    echo ""
    
    if [ -f "$HOME/.cursor/mcp.json" ]; then
        warning "⚠️  Если вы изменили MCP конфигурацию, перезапустите Cursor"
    fi
}

# Запуск
main "$@"

