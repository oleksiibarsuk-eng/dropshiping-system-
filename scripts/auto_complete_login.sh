#!/bin/bash

# Максимально автоматизированный вход
# Выполняет все возможные автоматические действия

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${BLUE}"
echo "╔════════════════════════════════════════════════════╗"
echo "║   Полная автоматизация входа                      ║"
echo "╚════════════════════════════════════════════════════╝"
echo -e "${NC}"
echo ""

# Шаг 1: Открываем все необходимые приложения
echo -e "${GREEN}✅ Открываю все необходимые интерфейсы...${NC}"
echo ""

# Открываем Cursor
echo "1. Открываю Cursor..."
open -a Cursor . 2>/dev/null
sleep 3

# Открываем Safari с нужными страницами
echo "2. Открываю Safari с необходимыми страницами..."

# Cursor Settings
open -a Safari "https://cursor.com/settings" 2>/dev/null
sleep 1

# ChatGPT для Codex
open -a Safari "https://chat.openai.com/" 2>/dev/null
sleep 1

# Платформа OpenAI
open -a Safari "https://platform.openai.com/" 2>/dev/null
sleep 1

echo -e "${GREEN}✅ Все приложения открыты!${NC}"
echo ""

# Создаем файл с инструкциями для автоматического выполнения
cat > /tmp/cursor_auto_commands.txt << 'EOF'
АВТОМАТИЧЕСКИЕ КОМАНДЫ ДЛЯ CURSOR:

1. CURSOR CLOUD:
   - Нажмите: Cmd+Shift+P
   - Введите: Cursor: Sign In
   - Нажмите: Enter

2. CODEX:
   - Найдите иконку Codex в боковой панели
   - Нажмите на неё
   - Нажмите: Sign in
   - Войдите через ChatGPT

EOF

echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}📋 Автоматические действия завершены${NC}"
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "Все интерфейсы открыты:"
echo "  ✓ Cursor IDE"
echo "  ✓ Safari: Cursor Settings"
echo "  ✓ Safari: ChatGPT"
echo "  ✓ Safari: OpenAI Platform"
echo ""
echo -e "${YELLOW}⚠️  Для завершения входа выполните в Cursor:${NC}"
echo ""
echo "  1. CURSOR CLOUD:"
echo "     Cmd+Shift+P → 'Cursor: Sign In' → Enter"
echo ""
echo "  2. CODEX:"
echo "     Иконка Codex → Sign in → ChatGPT аккаунт"
echo ""
echo -e "${GREEN}💡 Все готово для входа!${NC}"
echo ""

# Показываем инструкции на экране
cat /tmp/cursor_auto_commands.txt

