#!/bin/bash

# Максимально автоматизированный вход в Codex Cloud и Cursor Cloud
# Открывает все необходимые страницы и интерфейсы

set -e

# Цвета
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}🚀 Автоматическое открытие интерфейсов для входа${NC}"
echo ""

# Проверка и открытие Cursor
if [ -d "/Applications/Cursor.app" ]; then
    echo -e "${GREEN}✅ Открываю Cursor...${NC}"
    open -a Cursor .
    sleep 3
else
    echo -e "${YELLOW}⚠️  Cursor не найден${NC}"
fi

# Инструкции для автоматического выполнения
echo ""
echo -e "${BLUE}📋 Автоматически открываю необходимые интерфейсы...${NC}"
echo ""

# Создаем AppleScript для автоматизации входа в Cursor Cloud
cat > /tmp/cursor_cloud_login.scpt << 'APPLESCRIPT'
tell application "Cursor"
    activate
    delay 2
    
    tell application "System Events"
        -- Открыть Command Palette
        keystroke "p" using {command down, shift down}
        delay 2
        
        -- Ввести команду для входа
        keystroke "Cursor: Sign In"
        delay 1.5
        
        -- Нажать Enter
        key code 36
        delay 2
    end tell
end tell

-- Открыть браузер для входа (Safari)
tell application "Safari"
    activate
    open location "https://cursor.com/settings"
end tell
APPLESCRIPT

# Используем Safari
BROWSER="Safari"

echo -e "${GREEN}✅ Использую браузер: ${BROWSER}${NC}"

# Выполняем AppleScript
echo -e "${GREEN}✅ Запускаю автоматизацию входа в Cursor Cloud...${NC}"
osascript /tmp/cursor_cloud_login.scpt 2>/dev/null || {
    echo -e "${YELLOW}⚠️  Автоматизация не удалась, открываю страницу вручную${NC}"
    open -a "$BROWSER" "https://cursor.com/settings"
}

sleep 3

# Открываем Codex в Cursor
cat > /tmp/codex_login.scpt << 'APPLESCRIPT'
tell application "Cursor"
    activate
    delay 2
    
    tell application "System Events"
        -- Открыть Extensions
        keystroke "x" using {command down, shift down}
        delay 2
        
        -- Найти Codex
        keystroke "codex"
        delay 2
        
        -- Нажать Escape чтобы вернуться
        key code 53
        delay 1
        
        -- Открыть Codex через Command Palette
        keystroke "p" using {command down, shift down}
        delay 1
        keystroke "Codex: Open"
        delay 1
        key code 36 -- Enter
    end tell
end tell
APPLESCRIPT

echo -e "${GREEN}✅ Открываю Codex...${NC}"
osascript /tmp/codex_login.scpt 2>/dev/null || true

# Открываем страницу Codex для входа в том же браузере
echo -e "${GREEN}✅ Открываю страницу ChatGPT в ${BROWSER}...${NC}"
open -a "$BROWSER" "https://chat.openai.com/" 2>/dev/null || open -a "$BROWSER" "https://platform.openai.com/" 2>/dev/null || true

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✅ Все интерфейсы открыты!${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "📋 Что делать дальше:"
echo ""
echo "1. CURSOR CLOUD:"
echo "   - В открывшемся браузере войдите в аккаунт Cursor"
echo "   - Или в Cursor выполните: Cmd+Shift+P → 'Cursor: Sign In'"
echo ""
echo "2. CODEX:"
echo "   - В Cursor найдите иконку Codex в боковой панели"
echo "   - Нажмите на неё и войдите через ChatGPT"
echo ""
echo -e "${YELLOW}💡 Все окна открыты и готовы к входу!${NC}"
echo ""

