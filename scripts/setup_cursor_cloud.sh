#!/bin/bash

# Скрипт для настройки Cursor Cloud, Browser Extension и Privacy Mode
# https://cursor.sh/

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

# Определение пути к settings.json в зависимости от ОС
get_cursor_settings_path() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        echo "$HOME/Library/Application Support/Cursor/User/settings.json"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux
        echo "$HOME/.config/Cursor/User/settings.json"
    elif [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
        # Windows
        echo "$APPDATA/Cursor/User/settings.json"
    else
        echo ""
    fi
}

# Проверка установки Cursor
check_cursor() {
    heading "Проверка установки Cursor"
    
    if [ -d "/Applications/Cursor.app" ]; then
        success "Cursor установлен в /Applications/Cursor.app"
        return 0
    fi
    
    if command -v cursor >/dev/null 2>&1; then
        success "Cursor доступен через команду 'cursor'"
        return 0
    fi
    
    error "Cursor не найден"
    info "Установите Cursor с https://cursor.sh/"
    return 1
}

# Настройка Privacy Mode
setup_privacy_mode() {
    heading "Настройка Privacy Mode"
    
    local settings_path=$(get_cursor_settings_path)
    
    if [ -z "$settings_path" ]; then
        warning "Не удалось определить путь к settings.json"
        info "Настройте Privacy Mode вручную: Settings → Privacy"
        return 1
    fi
    
    # Создаем директорию, если её нет
    local settings_dir=$(dirname "$settings_path")
    mkdir -p "$settings_dir"
    
    # Читаем существующие настройки или создаем новые
    if [ -f "$settings_path" ]; then
        info "Найдены существующие настройки"
        # Создаем резервную копию
        cp "$settings_path" "${settings_path}.backup.$(date +%Y%m%d_%H%M%S)"
        success "Резервная копия создана"
    else
        info "Создание нового файла настроек"
        echo "{}" > "$settings_path"
    fi
    
    # Проверяем, установлен ли jq для работы с JSON
    if ! command -v jq >/dev/null 2>&1; then
        warning "jq не установлен, используем простую замену"
        setup_privacy_simple "$settings_path"
    else
        setup_privacy_json "$settings_path"
    fi
    
    success "Privacy Mode настроен"
    info "Перезапустите Cursor для применения изменений"
}

# Настройка Privacy Mode с использованием jq
setup_privacy_json() {
    local settings_path=$1
    
    # Добавляем настройки Privacy Mode
    jq '. + {
        "cursor.privacy.telemetry": false,
        "cursor.privacy.errorReporting": false,
        "cursor.privacy.usageAnalytics": false,
        "cursor.privacy.localMode": true,
        "cursor.privacy.sendCrashReports": false,
        "cursor.privacy.sendUsageData": false,
        "cursor.privacy.sendErrorReports": false,
        "cursor.privacy.allowAnonymousUsage": false
    }' "$settings_path" > "${settings_path}.tmp" && mv "${settings_path}.tmp" "$settings_path"
}

# Настройка Privacy Mode без jq (простая замена)
setup_privacy_simple() {
    local settings_path=$1
    
    # Читаем содержимое
    local content=$(cat "$settings_path")
    
    # Проверяем, есть ли уже настройки privacy
    if echo "$content" | grep -q "cursor.privacy"; then
        info "Настройки Privacy уже существуют, обновляем..."
    else
        info "Добавляем настройки Privacy Mode..."
    fi
    
    # Создаем новый JSON с настройками Privacy
    cat > "$settings_path" << 'EOF'
{
  "cursor.privacy.telemetry": false,
  "cursor.privacy.errorReporting": false,
  "cursor.privacy.usageAnalytics": false,
  "cursor.privacy.localMode": true,
  "cursor.privacy.sendCrashReports": false,
  "cursor.privacy.sendUsageData": false,
  "cursor.privacy.sendErrorReports": false,
  "cursor.privacy.allowAnonymousUsage": false
}
EOF
}

# Проверка Browser Extension
check_browser_extension() {
    heading "Проверка Browser Extension"
    
    info "Проверка установки расширения в браузерах..."
    
    # Проверка Chrome
    if [ -d "$HOME/Library/Application Support/Google/Chrome/Default/Extensions" ] || \
       [ -d "$HOME/.config/google-chrome/Default/Extensions" ]; then
        info "Chrome найден"
        check_chrome_extension
    fi
    
    # Проверка Firefox
    if [ -d "$HOME/Library/Application Support/Firefox/Profiles" ] || \
       [ -d "$HOME/.mozilla/firefox" ]; then
        info "Firefox найден"
        check_firefox_extension
    fi
    
    echo ""
    info "Для установки Browser Extension:"
    echo "  Chrome: https://chromewebstore.google.com/detail/cursor-extension/ahgegdapchdililmnapdklnlnhdjngaj"
    echo "  Firefox: https://addons.mozilla.org/en-US/firefox/addon/cursor-plus/"
}

check_chrome_extension() {
    local chrome_ext_dir=""
    
    if [[ "$OSTYPE" == "darwin"* ]]; then
        chrome_ext_dir="$HOME/Library/Application Support/Google/Chrome/Default/Extensions"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        chrome_ext_dir="$HOME/.config/google-chrome/Default/Extensions"
    fi
    
    if [ -d "$chrome_ext_dir" ]; then
        if find "$chrome_ext_dir" -name "*cursor*" -type d 2>/dev/null | grep -q .; then
            success "Cursor Extension найден в Chrome"
        else
            warning "Cursor Extension не найден в Chrome"
        fi
    fi
}

check_firefox_extension() {
    local firefox_profiles=""
    
    if [[ "$OSTYPE" == "darwin"* ]]; then
        firefox_profiles="$HOME/Library/Application Support/Firefox/Profiles"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        firefox_profiles="$HOME/.mozilla/firefox"
    fi
    
    if [ -d "$firefox_profiles" ]; then
        if find "$firefox_profiles" -name "*cursor*" -type d 2>/dev/null | grep -q .; then
            success "Cursor Extension найден в Firefox"
        else
            warning "Cursor Extension не найден в Firefox"
        fi
    fi
}

# Проверка Cursor Cloud
check_cursor_cloud() {
    heading "Проверка Cursor Cloud"
    
    local settings_path=$(get_cursor_settings_path)
    
    if [ -f "$settings_path" ]; then
        if grep -q "cursor.cloud" "$settings_path" 2>/dev/null || \
           grep -q "cursor.account" "$settings_path" 2>/dev/null; then
            info "Найдены настройки Cursor Cloud"
        fi
    fi
    
    echo ""
    info "Для настройки Cursor Cloud:"
    echo "  1. Откройте Cursor"
    echo "  2. Нажмите Cmd+Shift+P (macOS) или Ctrl+Shift+P (Windows/Linux)"
    echo "  3. Найдите: 'Cursor: Sign In'"
    echo "  4. Следуйте инструкциям для входа"
    echo ""
    info "Или через Settings → Account → Sign In"
}

# Создание инструкций
create_instructions() {
    heading "Инструкции по настройке"
    
    local instructions_file="CURSOR_CLOUD_SETUP_INSTRUCTIONS.md"
    
    cat > "$instructions_file" << 'EOF'
# Инструкции по настройке Cursor Cloud, Browser Extension и Privacy Mode

## 1. Cursor Cloud

### Вход в Cursor Cloud:
1. Откройте Cursor
2. Нажмите `Cmd+Shift+P` (macOS) или `Ctrl+Shift+P` (Windows/Linux)
3. Найдите: **"Cursor: Sign In"**
4. Следуйте инструкциям

### Настройка синхронизации:
1. Settings → Sync
2. Включите нужные опции синхронизации

## 2. Browser Extension

### Chrome:
https://chromewebstore.google.com/detail/cursor-extension/ahgegdapchdililmnapdklnlnhdjngaj

### Firefox:
https://addons.mozilla.org/en-US/firefox/addon/cursor-plus/

## 3. Privacy Mode

Privacy Mode уже настроен автоматически через скрипт.

Для проверки:
1. Settings → Privacy
2. Убедитесь, что все опции Privacy включены

## Проверка настроек

После настройки перезапустите Cursor для применения изменений.
EOF

    success "Инструкции созданы: $instructions_file"
}

# Главная функция
main() {
    echo -e "${BLUE}"
    echo "╔════════════════════════════════════════════════════╗"
    echo "║   Cursor Cloud, Browser Extension & Privacy      ║"
    echo "║   Setup Script                                    ║"
    echo "╚════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    check_cursor || exit 1
    setup_privacy_mode
    check_browser_extension
    check_cursor_cloud
    create_instructions
    
    heading "Итоги настройки"
    
    echo ""
    success "Настройка завершена!"
    echo ""
    info "Выполнено:"
    echo "  ✅ Privacy Mode настроен"
    echo "  ✅ Проверена установка Browser Extension"
    echo "  ✅ Инструкции по Cursor Cloud созданы"
    echo ""
    warning "⚠️  ВАЖНО: Перезапустите Cursor для применения настроек Privacy Mode"
    echo ""
    info "Следующие шаги:"
    echo "  1. Перезапустите Cursor"
    echo "  2. Войдите в Cursor Cloud (Cmd+Shift+P → 'Cursor: Sign In')"
    echo "  3. Установите Browser Extension (ссылки выше)"
    echo "  4. Проверьте настройки Privacy Mode в Settings → Privacy"
    echo ""
    info "Документация: docs/SETUP_CURSOR_CLOUD.md"
    echo ""
}

# Запуск
main "$@"

