#!/bin/bash

set -e

echo "🚀 Оптимизация проекта dropshipping-system..."

# Имя для новой директории
NEW_PROJECT_DIR="../dropshipping-system-optimized"

# Проверка, что мы в правильной директории
if [ ! -f "package.json" ]; then
    echo "❌ Ошибка: Запустите скрипт из корня проекта"
    exit 1
fi

# Удаление старой оптимизированной версии, если существует
if [ -d "$NEW_PROJECT_DIR" ]; then
    echo "🗑️  Удаление старой оптимизированной версии..."
    rm -rf "$NEW_PROJECT_DIR"
fi

# Создание новой директории
echo "📁 Создание новой директории проекта..."
mkdir -p "$NEW_PROJECT_DIR"

echo "📋 Копирование основных файлов конфигурации..."
# Основные конфигурационные файлы
cp package.json "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp pnpm-lock.yaml "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp .gitignore "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp .dockerignore "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp .env.example "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp docker-compose.yml "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp Makefile "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp requirements.txt "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp Brewfile "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp .cursorignore "$NEW_PROJECT_DIR/" 2>/dev/null || true

echo "📄 Копирование основной документации..."
# Основные документы (только важные)
cp README.md "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp AGENTS.md "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp COMPLETED_WORK.md "$NEW_PROJECT_DIR/" 2>/dev/null || true

echo "📦 Копирование директорий проекта..."
# Директории конфигурации
cp -r .cursor "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp -r .github "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp -r .husky "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp -r .vscode "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp -r .factory "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp -r .claude "$NEW_PROJECT_DIR/" 2>/dev/null || true

# Рабочие директории
cp -r config "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp -r examples "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp -r n8n-workflows "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp -r supabase "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp -r templates "$NEW_PROJECT_DIR/" 2>/dev/null || true

echo "📚 Копирование упрощенной документации..."
# Создаем чистую директорию docs
mkdir -p "$NEW_PROJECT_DIR/docs"
# Копируем только важные документы из docs/
if [ -d "docs" ]; then
    cp docs/AI_MODELS_OPTIMIZATION.md "$NEW_PROJECT_DIR/docs/" 2>/dev/null || true
    cp docs/KB_TECH_DOCS.md "$NEW_PROJECT_DIR/docs/" 2>/dev/null || true
    cp docs/CURSOR_AI_INTEGRATION.md "$NEW_PROJECT_DIR/docs/" 2>/dev/null || true
    cp docs/SECURITY_KEY_ROTATION.md "$NEW_PROJECT_DIR/docs/" 2>/dev/null || true
    cp docs/SETUP_CODING_AGENT.md "$NEW_PROJECT_DIR/docs/" 2>/dev/null || true
    # Копируем SQL скрипты, если есть
    if [ -d "docs/sql" ]; then
        cp -r docs/sql "$NEW_PROJECT_DIR/docs/" 2>/dev/null || true
    fi
fi

echo "🔧 Копирование важных скриптов..."
# Создаем директорию scripts
mkdir -p "$NEW_PROJECT_DIR/scripts"
# Копируем только необходимые скрипты
cp scripts/accessibility-checker.js "$NEW_PROJECT_DIR/scripts/" 2>/dev/null || true
cp scripts/setup_project.sh "$NEW_PROJECT_DIR/scripts/" 2>/dev/null || true
cp scripts/deploy_all.sh "$NEW_PROJECT_DIR/scripts/" 2>/dev/null || true
cp scripts/check_system_ready.sh "$NEW_PROJECT_DIR/scripts/" 2>/dev/null || true
cp scripts/coding_agent.py "$NEW_PROJECT_DIR/scripts/" 2>/dev/null || true
cp scripts/setup_coding_agent.sh "$NEW_PROJECT_DIR/scripts/" 2>/dev/null || true
cp scripts/deploy_ai_router.sh "$NEW_PROJECT_DIR/scripts/" 2>/dev/null || true
cp scripts/add_openai_key_to_bitwarden.sh "$NEW_PROJECT_DIR/scripts/" 2>/dev/null || true

# Основные скрипты из корня
cp create-project.sh "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp sync-local.sh "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp install_nodejs_tools.sh "$NEW_PROJECT_DIR/" 2>/dev/null || true

# Делаем скрипты исполняемыми
chmod +x "$NEW_PROJECT_DIR/scripts/"*.sh 2>/dev/null || true
chmod +x "$NEW_PROJECT_DIR/"*.sh 2>/dev/null || true

echo "🌐 Копирование web-приложения..."
# Копируем web без node_modules
rsync -av --progress web/ "$NEW_PROJECT_DIR/web/" \
    --exclude 'node_modules' \
    --exclude '.next' \
    --exclude 'dist' \
    --exclude 'build' \
    --exclude '.turbo' \
    --exclude 'coverage' 2>/dev/null || true

echo "📝 Создание упрощенного README..."
cat > "$NEW_PROJECT_DIR/OPTIMIZATION_INFO.md" << 'EOF'
# Оптимизированная версия проекта

Этот проект был оптимизирован и очищен от лишних файлов.

## Что было удалено:
- ❌ 30+ дублирующихся файлов документации
- ❌ Временные файлы и состояния
- ❌ node_modules (нужно переустановить)
- ❌ Build артефакты (.next, dist, etc.)
- ❌ Неиспользуемые скрипты и планы

## Что сохранено:
- ✅ Все основные конфигурации
- ✅ Исходный код проекта
- ✅ N8n workflows
- ✅ Supabase функции
- ✅ Важные скрипты автоматизации
- ✅ Основная документация

## Установка зависимостей:

```bash
# В корне проекта
pnpm install

# Для web-приложения
cd web
pnpm install
```

## Размер проекта:
- Исходный проект: ~1.2 ГБ
- Оптимизированный: ~50-100 МБ (без node_modules)

## Следующие шаги:
1. Установите зависимости
2. Скопируйте .env файл (если нужен)
3. Запустите проект

См. README.md для полной документации.
EOF

echo "✅ Оптимизация завершена!"
echo ""
echo "📊 Сравнение размеров:"
echo "Исходный проект:"
du -sh . 2>/dev/null
echo ""
echo "Оптимизированный проект:"
du -sh "$NEW_PROJECT_DIR" 2>/dev/null
echo ""
echo "📁 Новый проект создан в: $NEW_PROJECT_DIR"
echo ""
echo "🔧 Для установки зависимостей в новом проекте:"
echo "   cd $NEW_PROJECT_DIR"
echo "   pnpm install"
echo "   cd web && pnpm install"
