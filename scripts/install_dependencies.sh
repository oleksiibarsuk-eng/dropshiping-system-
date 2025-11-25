#!/usr/bin/env bash
set -euo pipefail

# Скрипт установки необходимых дополнений для автоматизации
# Использование: ./scripts/install_dependencies.sh

# Цвета
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

heading() {
    echo
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo
}

check_cmd() {
    command -v "$1" >/dev/null 2>&1
}

# Retry логика
retry_with_backoff() {
    local max_attempts=3
    local delay=2
    local attempt=1
    local command="$*"
    
    while [ $attempt -le $max_attempts ]; do
        if eval "$command"; then
            return 0
        else
            if [ $attempt -lt $max_attempts ]; then
                local wait_time=$((delay * attempt))
                print_warning "Попытка $attempt из $max_attempts не удалась. Повтор через ${wait_time}с..."
                sleep $wait_time
            fi
            attempt=$((attempt + 1))
        fi
    done
    
    print_error "Все $max_attempts попыток не удались"
    return 1
}

# Проверка Chrome
check_chrome() {
    heading "Проверка Chrome"
    
    if [ -d "/Applications/Google Chrome.app" ]; then
        print_success "Chrome найден (macOS)"
        return 0
    elif check_cmd "google-chrome"; then
        print_success "Chrome найден (Linux)"
        return 0
    elif check_cmd "chromium"; then
        print_success "Chromium найден"
        return 0
    else
        print_warning "Chrome не найден"
        print_info "Установите Chrome для автоматизации платформ:"
        echo "  macOS: brew install --cask google-chrome"
        echo "  Linux: sudo apt install google-chrome-stable"
        return 1
    fi
}

# Установка Puppeteer
install_puppeteer() {
    heading "Установка Puppeteer"
    
    if [ ! -f "package.json" ]; then
        print_warning "package.json не найден, пропуск Puppeteer"
        return 1
    fi
    
    if grep -q "puppeteer" package.json 2>/dev/null; then
        print_success "Puppeteer уже в зависимостях"
        return 0
    fi
    
    print_info "Добавление Puppeteer в package.json..."
    
    if check_cmd "pnpm"; then
        retry_with_backoff "pnpm add -D puppeteer"
    elif check_cmd "npm"; then
        retry_with_backoff "npm install --save-dev puppeteer"
    elif check_cmd "yarn"; then
        retry_with_backoff "yarn add -D puppeteer"
    else
        print_error "Менеджер пакетов не найден"
        return 1
    fi
    
    print_success "Puppeteer установлен"
    return 0
}

# Установка Selenium
install_selenium() {
    heading "Установка Selenium"
    
    if [ ! -f "requirements.txt" ]; then
        print_warning "requirements.txt не найден, создаю..."
        touch requirements.txt
    fi
    
    if grep -q "selenium" requirements.txt 2>/dev/null; then
        print_success "Selenium уже в зависимостях"
    else
        print_info "Добавление Selenium в requirements.txt..."
        echo "selenium>=4.0.0" >> requirements.txt
        print_success "Selenium добавлен в requirements.txt"
    fi
    
    # Установка через pip
    if check_cmd "pip3"; then
        retry_with_backoff "pip3 install selenium"
    elif check_cmd "pip"; then
        retry_with_backoff "pip install selenium"
    elif check_cmd "uv"; then
        retry_with_backoff "uv pip install selenium"
    else
        print_warning "pip не найден, установите вручную: pip install selenium"
        return 1
    fi
    
    print_success "Selenium установлен"
    return 0
}

# Установка ChromeDriver для Selenium
install_chromedriver() {
    heading "Установка ChromeDriver"
    
    if check_cmd "brew"; then
        if check_cmd "chromedriver"; then
            print_success "ChromeDriver уже установлен"
            return 0
        fi
        
        print_info "Установка ChromeDriver через Homebrew..."
        retry_with_backoff "brew install chromedriver"
        print_success "ChromeDriver установлен"
        return 0
    else
        print_warning "Homebrew не найден, установите ChromeDriver вручную"
        print_info "См. https://chromedriver.chromium.org/"
        return 1
    fi
}

# Настройка MCP browser extension
setup_mcp_browser() {
    heading "Настройка MCP Browser Extension"
    
    local mcp_config="$HOME/.cursor/mcp.json"
    
    if [ ! -f "$mcp_config" ]; then
        print_info "Создание MCP конфигурации..."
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
        print_success "MCP конфигурация создана"
        print_info "Перезапустите Cursor для применения изменений"
    else
        if grep -q "browser-tools-mcp\|browser-extension" "$mcp_config" 2>/dev/null; then
            print_success "MCP Browser Extension уже настроен"
        else
            print_warning "MCP конфигурация существует, но browser extension не настроен"
            print_info "Добавьте вручную в $mcp_config или см. docs/SETUP_MCP_BROWSER.md"
        fi
    fi
}

# Главная функция
main() {
    echo -e "${BLUE}🔧 Установка дополнений для автоматизации${NC}"
    echo "=========================================="
    echo
    
    check_chrome || true
    install_puppeteer || true
    install_selenium || true
    install_chromedriver || true
    setup_mcp_browser || true
    
    echo
    heading "Установка завершена"
    echo
    print_success "Основные дополнения установлены"
    print_info "Следующие шаги:"
    echo "  1. Перезапустите Cursor (если настроили MCP)"
    echo "  2. Проверьте установку: ./scripts/check_system_ready.sh"
    echo "  3. См. документацию: docs/SETUP_MCP_BROWSER.md"
    echo
}

main "$@"

