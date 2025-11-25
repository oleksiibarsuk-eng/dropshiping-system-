#!/bin/bash

# Пошаговая инструкция для входа в Cursor Cloud и Codex
# С визуальными подсказками и автоматическим открытием интерфейсов

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

clear

echo -e "${BLUE}"
echo "╔════════════════════════════════════════════════════╗"
echo "║   Пошаговая инструкция для входа                  ║"
echo "╚════════════════════════════════════════════════════╝"
echo -e "${NC}"
echo ""

# Шаг 1: Cursor Cloud
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}ШАГ 1: Вход в Cursor Cloud${NC}"
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

echo "1️⃣  Открываю Cursor..."
open -a Cursor . 2>/dev/null || echo "Cursor уже открыт"
sleep 2

echo ""
echo "2️⃣  Открываю страницу Cursor Settings в Safari..."
open -a Safari "https://cursor.com/settings" 2>/dev/null
sleep 1

echo ""
echo -e "${YELLOW}📋 Что делать:${NC}"
echo ""
echo "   В Cursor:"
echo "   1. Нажмите: ${CYAN}Cmd+Shift+P${NC}"
echo "   2. Введите: ${CYAN}Cursor: Sign In${NC}"
echo "   3. Нажмите Enter"
echo ""
echo "   ИЛИ:"
echo "   1. Нажмите: ${CYAN}Cmd+,${NC} (открыть Settings)"
echo "   2. Перейдите в раздел ${CYAN}Account${NC}"
echo "   3. Нажмите ${CYAN}Sign In${NC}"
echo ""
echo "   Затем войдите в аккаунт в открывшемся браузере"
echo ""

read -p "Нажмите Enter после входа в Cursor Cloud..."

# Шаг 2: Codex
echo ""
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}ШАГ 2: Вход в Codex${NC}"
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

echo "1️⃣  Открываю ChatGPT в Safari..."
open -a Safari "https://chat.openai.com/" 2>/dev/null
sleep 1

echo ""
echo -e "${YELLOW}📋 Что делать:${NC}"
echo ""
echo "   В Cursor:"
echo "   1. Найдите иконку ${CYAN}Codex${NC} в левой боковой панели"
echo "   2. Нажмите на иконку Codex"
echo "   3. В открывшемся окне нажмите ${CYAN}Sign in${NC}"
echo "   4. Войдите через ваш ${CYAN}ChatGPT аккаунт${NC}"
echo ""
echo "   Если иконки нет:"
echo "   - Нажмите ${CYAN}Cmd+Shift+X${NC} для открытия Extensions"
echo "   - Найдите 'Codex' от OpenAI"
echo "   - Убедитесь, что расширение установлено"
echo ""

read -p "Нажмите Enter после входа в Codex..."

# Финальная проверка
echo ""
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✅ Проверка подключения${NC}"
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

echo "Проверьте:"
echo ""
echo "✓ Cursor Cloud: Settings → Account → статус 'Signed in'"
echo "✓ Codex: Иконка Codex в боковой панели активна"
echo "✓ Codex: Можете задать вопрос и получить ответ"
echo ""

echo -e "${GREEN}🎉 Готово! Всё настроено и подключено!${NC}"
echo ""

