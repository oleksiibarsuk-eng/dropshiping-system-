#!/usr/bin/env bash
set -euo pipefail

# Установка браузерных инструментов для автоматизации
# Использование: ./scripts/install_browser_tools.sh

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

# Проверка Chrome
check_chrome() {
  heading "Проверка Chrome"
  
  if [ -d "/Applications/Google Chrome.app" ]; then
    success "Chrome найден (macOS)"
    return 0
  elif check_cmd "google-chrome"; then
    success "Chrome найден (Linux)"
    return 0
  elif check_cmd "chromium"; then
    success "Chromium найден"
    return 0
  else
    warning "Chrome не найден"
    
    if check_cmd "brew"; then
      info "Установка Chrome через Homebrew..."
      if brew install --cask google-chrome 2>/dev/null; then
        success "Chrome установлен"
        return 0
      fi
    fi
    
    warning "Установите Chrome вручную:"
    echo "  macOS: brew install --cask google-chrome"
    echo "  Linux: sudo apt install google-chrome-stable"
    return 1
  fi
}

# Установка Puppeteer
install_puppeteer() {
  heading "Установка Puppeteer"
  
  if [ ! -f "package.json" ]; then
    warning "package.json не найден, создаю..."
    cat > package.json << 'EOF'
{
  "name": "dropshipping-automation",
  "version": "1.0.0",
  "private": true,
  "devDependencies": {}
}
EOF
  fi
  
  if grep -q "puppeteer" package.json 2>/dev/null; then
    success "Puppeteer уже в зависимостях"
  else
    info "Добавление Puppeteer в package.json..."
    
    if check_cmd "pnpm"; then
      pnpm add -D puppeteer || npm install --save-dev puppeteer || true
    elif check_cmd "npm"; then
      npm install --save-dev puppeteer || true
    elif check_cmd "yarn"; then
      yarn add -D puppeteer || true
    else
      error "Менеджер пакетов не найден"
      return 1
    fi
  fi
  
  success "Puppeteer установлен"
  return 0
}

# Установка Selenium
install_selenium() {
  heading "Установка Selenium"
  
  if [ ! -f "requirements.txt" ]; then
    warning "requirements.txt не найден, создаю..."
    touch requirements.txt
  fi
  
  if grep -q "selenium" requirements.txt 2>/dev/null; then
    success "Selenium уже в зависимостях"
  else
    info "Добавление Selenium в requirements.txt..."
    echo "selenium>=4.0.0" >> requirements.txt
    echo "webdriver-manager>=4.0.0" >> requirements.txt
  fi
  
  # Установка через pip
  if check_cmd "pip3"; then
    pip3 install selenium webdriver-manager || warning "Ошибка установки Selenium"
  elif check_cmd "pip"; then
    pip install selenium webdriver-manager || warning "Ошибка установки Selenium"
  elif check_cmd "uv"; then
    uv pip install selenium webdriver-manager || warning "Ошибка установки Selenium"
  else
    warning "pip не найден, установите вручную: pip install selenium"
    return 1
  fi
  
  success "Selenium установлен"
  return 0
}

# Установка ChromeDriver
install_chromedriver() {
  heading "Установка ChromeDriver"
  
  if check_cmd "chromedriver"; then
    success "ChromeDriver уже установлен"
    return 0
  fi
  
  if check_cmd "brew"; then
    info "Установка ChromeDriver через Homebrew..."
    if brew install chromedriver 2>/dev/null; then
      success "ChromeDriver установлен"
      return 0
    fi
  fi
  
  warning "ChromeDriver не установлен автоматически"
  info "Установите вручную:"
  echo "  macOS: brew install chromedriver"
  echo "  Linux: sudo apt install chromium-chromedriver"
  echo "  Или скачайте: https://chromedriver.chromium.org/"
  return 1
}

# Настройка MCP browser extension
setup_mcp_browser() {
  heading "Настройка MCP Browser Extension"
  
  local mcp_config="$HOME/.cursor/mcp.json"
  
  if [ ! -f "$mcp_config" ]; then
    info "Создание MCP конфигурации..."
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
  else
    if grep -q "browser-tools-mcp\|browser-extension" "$mcp_config" 2>/dev/null; then
      success "MCP Browser Extension уже настроен"
    else
      warning "MCP конфигурация существует, но browser extension не настроен"
      info "Добавьте вручную в $mcp_config или см. docs/SETUP_MCP_BROWSER.md"
    fi
  fi
}

# Главная функция
main() {
  echo -e "${BLUE}🌐 Установка браузерных инструментов${NC}"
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
  success "Основные браузерные инструменты установлены"
  info "Следующие шаги:"
  echo "  1. Перезапустите Cursor (если настроили MCP)"
  echo "  2. Проверьте установку: ./scripts/check_system_ready.sh"
  echo "  3. См. документацию: docs/SETUP_MCP_BROWSER.md"
  echo
}

main "$@"

