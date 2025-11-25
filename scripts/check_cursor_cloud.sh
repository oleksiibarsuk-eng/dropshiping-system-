#!/bin/bash

# Скрипт для проверки статуса Cursor Cloud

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
        echo "$HOME/Library/Application Support/Cursor/User/settings.json"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo "$HOME/.config/Cursor/User/settings.json"
    elif [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
        echo "$APPDATA/Cursor/User/settings.json"
    else
        echo ""
    fi
}

# Определение пути к глобальным настройкам
get_cursor_global_path() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        echo "$HOME/Library/Application Support/Cursor"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo "$HOME/.config/Cursor"
    elif [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
        echo "$APPDATA/Cursor"
    else
        echo ""
    fi
}

# Проверка установки Cursor
check_cursor_installed() {
    heading "Проверка установки Cursor"
    
    if [ -d "/Applications/Cursor.app" ]; then
        success "Cursor установлен в /Applications/Cursor.app"
        
        # Проверка версии
        if [ -f "/Applications/Cursor.app/Contents/Info.plist" ]; then
            local version=$(defaults read "/Applications/Cursor.app/Contents/Info.plist" CFBundleShortVersionString 2>/dev/null || echo "неизвестна")
            info "Версия: $version"
        fi
        return 0
    fi
    
    if command -v cursor >/dev/null 2>&1; then
        success "Cursor доступен через команду 'cursor'"
        local version=$(cursor --version 2>/dev/null || echo "неизвестна")
        info "Версия: $version"
        return 0
    fi
    
    error "Cursor не найден"
    return 1
}

# Проверка файлов конфигурации
check_config_files() {
    heading "Проверка файлов конфигурации"
    
    local cursor_path=$(get_cursor_global_path)
    
    if [ -z "$cursor_path" ]; then
        warning "Не удалось определить путь к конфигурации Cursor"
        return 1
    fi
    
    info "Путь к конфигурации: $cursor_path"
    
    # Проверка settings.json
    local settings_path=$(get_cursor_settings_path)
    if [ -f "$settings_path" ]; then
        success "settings.json найден"
        local size=$(wc -l < "$settings_path" 2>/dev/null || echo "0")
        info "Размер: $size строк"
    else
        warning "settings.json не найден"
    fi
    
    # Проверка других важных файлов
    local files_to_check=(
        "User/globalStorage"
        "User/keybindings.json"
        "User/snippets"
        "mcp.json"
    )
    
    echo ""
    info "Проверка дополнительных файлов:"
    for file in "${files_to_check[@]}"; do
        local full_path="$cursor_path/$file"
        if [ -e "$full_path" ]; then
            success "  ✓ $file"
        else
            info "  ○ $file (не найден)"
        fi
    done
}

# Проверка настроек Cloud
check_cloud_settings() {
    heading "Проверка настроек Cursor Cloud"
    
    local settings_path=$(get_cursor_settings_path)
    
    if [ ! -f "$settings_path" ]; then
        warning "settings.json не найден"
        return 1
    fi
    
    # Проверка настроек синхронизации
    if command -v jq >/dev/null 2>&1; then
        info "Проверка настроек синхронизации (jq):"
        
        # Проверка различных настроек Cloud
        local sync_enabled=$(jq -r '.["sync.enabled"] // empty' "$settings_path" 2>/dev/null)
        local sync_gist=$(jq -r '.["sync.gist"] // empty' "$settings_path" 2>/dev/null)
        local sync_keybindings=$(jq -r '.["sync.keybindings"] // empty' "$settings_path" 2>/dev/null)
        local sync_settings=$(jq -r '.["sync.settings"] // empty' "$settings_path" 2>/dev/null)
        
        if [ -n "$sync_enabled" ]; then
            if [ "$sync_enabled" = "true" ]; then
                success "Синхронизация включена"
            else
                warning "Синхронизация отключена"
            fi
        else
            info "Настройка синхронизации не найдена"
        fi
        
        if [ -n "$sync_keybindings" ]; then
            info "  Синхронизация горячих клавиш: $sync_keybindings"
        fi
        
        if [ -n "$sync_settings" ]; then
            info "  Синхронизация настроек: $sync_settings"
        fi
    else
        info "Проверка настроек синхронизации (grep):"
        
        if grep -q "sync" "$settings_path" 2>/dev/null; then
            success "Найдены настройки синхронизации"
            echo ""
            grep -i "sync" "$settings_path" | head -5
        else
            warning "Настройки синхронизации не найдены"
        fi
    fi
    
    # Проверка настроек аккаунта
    echo ""
    info "Проверка настроек аккаунта:"
    
    if grep -qi "account\|user\|email" "$settings_path" 2>/dev/null; then
        info "Найдены упоминания аккаунта в настройках"
        # Не показываем чувствительные данные
    else
        info "Настройки аккаунта не найдены в settings.json"
    fi
}

# Проверка токенов и сессий
check_tokens() {
    heading "Проверка токенов и сессий"
    
    local cursor_path=$(get_cursor_global_path)
    
    if [ -z "$cursor_path" ]; then
        warning "Не удалось определить путь к конфигурации"
        return 1
    fi
    
    # Проверка возможных мест хранения токенов
    local token_locations=(
        "User/globalStorage/storage.json"
        "User/globalStorage/cursor.cloud"
        "storage.json"
        ".token"
    )
    
    local found_tokens=false
    
    for location in "${token_locations[@]}"; do
        local full_path="$cursor_path/$location"
        if [ -f "$full_path" ]; then
            info "Найден файл: $location"
            found_tokens=true
            
            # Проверяем размер (не показываем содержимое)
            local size=$(stat -f%z "$full_path" 2>/dev/null || stat -c%s "$full_path" 2>/dev/null || echo "0")
            info "  Размер: $size байт"
        fi
    done
    
    if [ "$found_tokens" = false ]; then
        warning "Токены не найдены (возможно, не выполнен вход)"
    else
        success "Найдены файлы, связанные с аккаунтом"
    fi
}

# Проверка MCP конфигурации
check_mcp_config() {
    heading "Проверка MCP конфигурации"
    
    local mcp_file="$HOME/.cursor/mcp.json"
    
    if [ -f "$mcp_file" ]; then
        success "MCP конфигурация найдена"
        
        if command -v jq >/dev/null 2>&1; then
            local servers=$(jq -r '.mcpServers | keys[]' "$mcp_file" 2>/dev/null)
            if [ -n "$servers" ]; then
                echo ""
                info "Настроенные MCP серверы:"
                echo "$servers" | while read -r server; do
                    echo "  - $server"
                done
            fi
        else
            info "Содержимое MCP конфигурации:"
            cat "$mcp_file" | head -20
        fi
    else
        warning "MCP конфигурация не найдена"
    fi
}

# Проверка сетевого подключения к Cursor Cloud
check_network_connection() {
    heading "Проверка сетевого подключения"
    
    info "Проверка доступности Cursor Cloud API..."
    
    # Проверка базового подключения
    if ping -c 1 -W 2 api.cursor.com >/dev/null 2>&1 || \
       ping -c 1 -W 2 cursor.com >/dev/null 2>&1; then
        success "Сетевое подключение к Cursor Cloud доступно"
    else
        warning "Не удалось проверить подключение к Cursor Cloud"
        info "Это может быть нормально, если используется локальный режим"
    fi
    
    # Проверка HTTPS подключения
    if command -v curl >/dev/null 2>&1; then
        local response=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 https://cursor.com 2>/dev/null || echo "000")
        if [ "$response" = "200" ] || [ "$response" = "301" ] || [ "$response" = "302" ]; then
            success "HTTPS подключение к cursor.com работает (код: $response)"
        else
            warning "HTTPS подключение к cursor.com недоступно (код: $response)"
        fi
    fi
}

# Рекомендации
show_recommendations() {
    heading "Рекомендации"
    
    local settings_path=$(get_cursor_settings_path)
    local has_sync=false
    
    if [ -f "$settings_path" ] && grep -qi "sync" "$settings_path" 2>/dev/null; then
        has_sync=true
    fi
    
    echo ""
    if [ "$has_sync" = false ]; then
        info "Для настройки Cursor Cloud:"
        echo "  1. Откройте Cursor"
        echo "  2. Нажмите Cmd+Shift+P (macOS) или Ctrl+Shift+P (Windows/Linux)"
        echo "  3. Найдите: 'Cursor: Sign In'"
        echo "  4. Войдите в свой аккаунт"
        echo ""
        info "Или через Settings → Account → Sign In"
    else
        success "Настройки синхронизации найдены"
        info "Проверьте статус в Cursor: Settings → Account"
    fi
    
    echo ""
    info "Для проверки статуса в Cursor:"
    echo "  - Settings → Account → Sync Status"
    echo "  - Settings → Sync → проверьте включенные опции"
}

# Главная функция
main() {
    echo -e "${BLUE}"
    echo "╔════════════════════════════════════════════════════╗"
    echo "║   Cursor Cloud Status Check                       ║"
    echo "╚════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    check_cursor_installed || exit 1
    check_config_files
    check_cloud_settings
    check_tokens
    check_mcp_config
    check_network_connection
    show_recommendations
    
    heading "Итоги проверки"
    
    echo ""
    success "Проверка завершена!"
    echo ""
    info "Для полной проверки статуса Cursor Cloud:"
    echo "  1. Откройте Cursor"
    echo "  2. Перейдите в Settings → Account"
    echo "  3. Проверьте статус входа и синхронизации"
    echo ""
    info "Если вы не вошли в Cursor Cloud:"
    echo "  - Cmd+Shift+P → 'Cursor: Sign In'"
    echo ""
}

# Запуск
main "$@"

