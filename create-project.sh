#!/bin/bash
# Мастер-скрипт для автоматического создания проекта дропшиппинга
# Использование: ./create-project.sh [имя-проекта] [шаблон]

set -e

# Цвета
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Версия
VERSION="1.0.0"

# Функция для вывода с цветом
print_step() {
    echo -e "${BLUE}==>${NC} $1"
}

print_success() {
    echo -e "${GREEN}✅${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠️${NC}  $1"
}

print_error() {
    echo -e "${RED}❌${NC} $1"
}

# Заголовок
clear
echo -e "${BLUE}╔══════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║${NC}  🤖 Мастер создания проекта дропшиппинга       ${BLUE}║${NC}"
echo -e "${BLUE}║${NC}  Версия $VERSION                                ${BLUE}║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════╝${NC}"
echo ""

# Параметры
PROJECT_NAME="${1}"
TEMPLATE="${2:-standard}"

# Интерактивный режим если нет параметров
if [ -z "$PROJECT_NAME" ]; then
    echo "📝 Введите название проекта (например: my-dropshipping):"
    read PROJECT_NAME

    if [ -z "$PROJECT_NAME" ]; then
        print_error "Название проекта не может быть пустым!"
        exit 1
    fi
fi

echo ""
echo "📋 Выберите шаблон проекта:"
echo "  ${GREEN}1)${NC} minimal   - Только web dashboard (быстро)"
echo "  ${BLUE}2)${NC} standard  - Web + Backend + Docs (рекомендуется)"
echo "  ${YELLOW}3)${NC} full      - Полная конфигурация со всеми компонентами"
echo ""
echo -n "Выбор [2]: "
read TEMPLATE_CHOICE

case $TEMPLATE_CHOICE in
    1) TEMPLATE="minimal" ;;
    3) TEMPLATE="full" ;;
    *) TEMPLATE="standard" ;;
esac

# Подтверждение
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${GREEN}📦 Проект:${NC} $PROJECT_NAME"
echo -e "${GREEN}🎨 Шаблон:${NC} $TEMPLATE"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo -n "Продолжить? (y/n) [y]: "
read CONFIRM

if [[ $CONFIRM =~ ^[Nn]$ ]]; then
    print_warning "Отменено пользователем"
    exit 0
fi

# Начало создания
echo ""
print_step "Создание проекта $PROJECT_NAME..."
echo ""

# Директория проекта
PROJECT_DIR="$(pwd)/$PROJECT_NAME"

if [ -d "$PROJECT_DIR" ]; then
    print_error "Директория $PROJECT_NAME уже существует!"
    exit 1
fi

# Создать директорию
mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

# Счетчик прогресса
TOTAL_STEPS=5
CURRENT_STEP=0

progress() {
    CURRENT_STEP=$((CURRENT_STEP + 1))
    echo -e "\n${BLUE}[$CURRENT_STEP/$TOTAL_STEPS]${NC} $1\n"
}

#############################################
# ШАГ 1: ИНИЦИАЛИЗАЦИЯ
#############################################
progress "Инициализация структуры проекта"

# Создать директории
mkdir -p {web,docs,scripts,n8n-workflows,supabase/functions,config,templates}

# Инициализировать Git
git init -q
git branch -M main
print_success "Git репозиторий инициализирован"

# Создать .gitignore
cat > .gitignore << 'EOF'
# Dependencies
node_modules/
.pnpm-store/
venv/
__pycache__/

# Environment & Secrets
.env
.env.*
!.env.example
!.env.local.example
.env.local

# Next.js
.next/
out/

# Build
build/
dist/

# Logs
*.log
logs/

# OS
.DS_Store
Thumbs.db

# IDE
.vscode/
.idea/
.cursor/
*.swp

# Secrets
*.key
*.pem
credentials*.json
creds.json

# Vercel
.vercel

# TypeScript
*.tsbuildinfo
next-env.d.ts
EOF
print_success ".gitignore создан"

#############################################
# ШАГ 2: BACKEND
#############################################
if [[ "$TEMPLATE" != "minimal" ]]; then
    progress "Настройка Backend"

    # package.json для корня
    cat > package.json << 'EOF'
{
  "name": "dropshipping-automation",
  "version": "1.0.0",
  "description": "Система автоматизации дропшиппинга с AI-агентами",
  "scripts": {
    "test": "echo \"No tests yet\"",
    "lint": "echo \"No linter yet\""
  },
  "keywords": ["dropshipping", "automation", "ai", "ebay", "shopify"],
  "license": "MIT",
  "dependencies": {
    "commander": "^11.1.0",
    "puppeteer": "^21.5.0"
  }
}
EOF
    print_success "package.json создан"

    # Makefile
    cat > Makefile << 'EOF'
.PHONY: help
help:
	@echo "🚀 Команды проекта:"
	@echo "  make web-install   - Установить web зависимости"
	@echo "  make web-dev       - Запустить dev сервер"
	@echo "  make web-build     - Собрать для production"
	@echo "  make web-deploy    - Деплой на Vercel"
	@echo "  make update        - Обновить зависимости"
	@echo "  make update-check  - Проверить обновления"

.PHONY: web-install
web-install:
	@cd web && npm install

.PHONY: web-dev
web-dev:
	@cd web && npm run dev

.PHONY: web-build
web-build:
	@cd web && npm run build

.PHONY: web-deploy
web-deploy:
	@cd web && vercel --prod

.PHONY: update
update:
	@npm update
	@cd web && npm update

.PHONY: update-check
update-check:
	@npm outdated || true
	@cd web && npm outdated || true
EOF
    print_success "Makefile создан"
fi

#############################################
# ШАГ 3: WEB DASHBOARD
#############################################
progress "Создание Web Dashboard (Next.js 14)"

cd "$PROJECT_DIR"

# Создать web директорию
mkdir -p web/{app/\(dashboard\),components/{ui,dashboard},lib,public}

# package.json для web
cat > web/package.json << 'EOF'
{
  "name": "dropshipping-dashboard",
  "version": "0.1.0",
  "private": true,
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "start": "next start",
    "lint": "next lint"
  },
  "dependencies": {
    "@supabase/supabase-js": "^2.39.3",
    "next": "14.1.0",
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "recharts": "^2.10.3",
    "zustand": "^4.5.0"
  },
  "devDependencies": {
    "@types/node": "^20.11.5",
    "@types/react": "^18.2.48",
    "@types/react-dom": "^18.2.18",
    "autoprefixer": "^10.4.17",
    "eslint": "^8.56.0",
    "eslint-config-next": "14.1.0",
    "postcss": "^8.4.33",
    "tailwindcss": "^3.4.1",
    "typescript": "^5.3.3"
  }
}
EOF
print_success "web/package.json создан"

# next.config.js
cat > web/next.config.js << 'EOF'
/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
}
module.exports = nextConfig
EOF

# tsconfig.json
cat > web/tsconfig.json << 'EOF'
{
  "compilerOptions": {
    "target": "ES2020",
    "lib": ["dom", "dom.iterable", "esnext"],
    "allowJs": true,
    "skipLibCheck": true,
    "strict": true,
    "noEmit": true,
    "esModuleInterop": true,
    "module": "esnext",
    "moduleResolution": "bundler",
    "resolveJsonModule": true,
    "isolatedModules": true,
    "jsx": "preserve",
    "incremental": true,
    "paths": {
      "@/*": ["./*"]
    }
  },
  "include": ["next-env.d.ts", "**/*.ts", "**/*.tsx"],
  "exclude": ["node_modules"]
}
EOF

# tailwind.config.ts
cat > web/tailwind.config.ts << 'EOF'
import type { Config } from 'tailwindcss'

const config: Config = {
  content: [
    './pages/**/*.{js,ts,jsx,tsx,mdx}',
    './components/**/*.{js,ts,jsx,tsx,mdx}',
    './app/**/*.{js,ts,jsx,tsx,mdx}',
  ],
  theme: {
    extend: {},
  },
  plugins: [],
}
export default config
EOF

# postcss.config.js
cat > web/postcss.config.js << 'EOF'
module.exports = {
  plugins: {
    tailwindcss: {},
    autoprefixer: {},
  },
}
EOF

# .env.local.example
cat > web/.env.local.example << 'EOF'
# Supabase
NEXT_PUBLIC_SUPABASE_URL=your_supabase_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_supabase_anon_key

# N8N (optional)
N8N_WEBHOOK_URL=your_n8n_webhook_url
EOF

# lib/supabase.ts
cat > web/lib/supabase.ts << 'EOF'
import { createClient } from '@supabase/supabase-js'

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL || ''
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || ''

if (!supabaseUrl || !supabaseAnonKey) {
  console.warn('⚠️ Supabase credentials not found')
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey)
EOF

# app/layout.tsx
cat > web/app/layout.tsx << 'EOF'
import type { Metadata } from 'next'
import './globals.css'

export const metadata: Metadata = {
  title: 'Дропшиппинг Панель',
  description: 'Система автоматизации дропшиппинга',
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="ru">
      <body>{children}</body>
    </html>
  )
}
EOF

# app/globals.css
cat > web/app/globals.css << 'EOF'
@tailwind base;
@tailwind components;
@tailwind utilities;
EOF

# app/page.tsx
cat > web/app/page.tsx << 'EOF'
export default function Home() {
  return (
    <main className="flex min-h-screen flex-col items-center justify-center p-24">
      <h1 className="text-4xl font-bold mb-4">
        🚀 Дропшиппинг Система
      </h1>
      <p className="text-xl text-gray-600">
        Автоматизация с AI-агентами
      </p>
    </main>
  )
}
EOF

# vercel.json
cat > web/vercel.json << 'EOF'
{
  "buildCommand": "npm run build",
  "outputDirectory": ".next",
  "framework": "nextjs"
}
EOF

print_success "Web Dashboard создан"

#############################################
# ШАГ 4: ДОКУМЕНТАЦИЯ
#############################################
progress "Создание документации"

cd "$PROJECT_DIR"

# README.md
cat > README.md << 'EOF'
# 🚀 Система автоматизации дропшиппинга

Полная автоматизация дропшиппинга с AI-агентами, n8n и веб-интерфейсом.

## Быстрый старт

```bash
# 1. Установите зависимости
make web-install

# 2. Настройте окружение
cd web
cp .env.local.example .env.local
# Отредактируйте .env.local

# 3. Запустите
make web-dev
```

Откройте: http://localhost:3000

## Документация

- [START_HERE.md](START_HERE.md) - Начните здесь
- [DOCS_INDEX.md](DOCS_INDEX.md) - Навигация по документации

## Команды

```bash
make help  # Показать все команды
```

## Стоимость

**€0/месяц** для старта:
- Vercel Free tier
- Supabase Free tier

## Технологии

- Next.js 14 + TypeScript
- Supabase (PostgreSQL)
- Tailwind CSS
- n8n (workflows)
- AI Agents

---

**Создано автоматически:** `create-project.sh v$VERSION`
EOF

# START_HERE.md
cat > START_HERE.md << 'EOF'
# 🚀 Начните здесь

## Быстрый запуск (3 минуты)

### 1. Установите зависимости:
```bash
make web-install
```

### 2. Настройте окружение:
```bash
cd web
cp .env.local.example .env.local
nano .env.local  # Отредактируйте
```

### 3. Запустите:
```bash
make web-dev
```

### 4. Откройте:
http://localhost:3000

## Следующие шаги

- Настройте Supabase
- Создайте листинги
- Настройте n8n workflows

## Помощь

- `make help` - Все команды
- [DOCS_INDEX.md](DOCS_INDEX.md) - Документация
EOF

print_success "Документация создана"

#############################################
# ШАГ 5: ФИНАЛИЗАЦИЯ
#############################################
progress "Финализация проекта"

# Создать initial commit
git add . 2>/dev/null
git commit -q -m "🎉 Initial commit

Проект создан автоматически через create-project.sh v$VERSION

Шаблон: $TEMPLATE
Компоненты:
- Next.js 14 Web Dashboard
- Supabase integration
- Makefile commands
- Documentation

Готов к использованию!"

print_success "Git commit создан"

# Создать отчет
cat > PROJECT_SETUP_REPORT.md << EOF
# 📊 Отчет о создании проекта

**Проект**: $PROJECT_NAME
**Шаблон**: $TEMPLATE
**Дата**: $(date '+%Y-%m-%d %H:%M:%S')
**Версия скрипта**: $VERSION

## ✅ Созданные компоненты

- ✅ Web Dashboard (Next.js 14 + TypeScript)
- ✅ Supabase клиент
- ✅ Tailwind CSS
- ✅ Makefile команды
- ✅ Документация
- ✅ Git репозиторий

## 📁 Структура

\`\`\`
$PROJECT_NAME/
├── web/                 # Next.js Dashboard
├── docs/                # Документация
├── scripts/             # Скрипты
├── n8n-workflows/       # N8N workflows
├── supabase/            # Supabase functions
├── config/              # Конфигурация
├── Makefile             # Команды
└── README.md            # Обзор
\`\`\`

## 🚀 Следующие шаги

1. \`cd $PROJECT_NAME\`
2. \`make web-install\`
3. \`cp web/.env.local.example web/.env.local\`
4. Отредактируйте \`web/.env.local\`
5. \`make web-dev\`

## 💰 Стоимость

**€0/месяц** для старта!

## 📖 Документация

- START_HERE.md - Быстрый старт
- README.md - Обзор проекта
- DOCS_INDEX.md - Навигация

---

Создано: create-project.sh v$VERSION
EOF

print_success "Отчет создан"

# Финальный вывод
cd "$PROJECT_DIR"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${GREEN}✨ ПРОЕКТ СОЗДАН УСПЕШНО!${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo -e "${BLUE}📍 Директория:${NC} $PROJECT_DIR"
echo -e "${BLUE}📦 Шаблон:${NC} $TEMPLATE"
echo -e "${BLUE}📊 Отчет:${NC} PROJECT_SETUP_REPORT.md"
echo ""
echo -e "${YELLOW}🚀 Следующие шаги:${NC}"
echo ""
echo -e "  ${GREEN}1.${NC} cd $PROJECT_NAME"
echo -e "  ${GREEN}2.${NC} make web-install"
echo -e "  ${GREEN}3.${NC} cp web/.env.local.example web/.env.local"
echo -e "  ${GREEN}4.${NC} nano web/.env.local"
echo -e "  ${GREEN}5.${NC} make web-dev"
echo ""
echo -e "${BLUE}📖 Документация:${NC}"
echo "  - START_HERE.md       - Быстрый старт"
echo "  - README.md           - Обзор проекта"
echo "  - PROJECT_SETUP_REPORT.md - Отчет о создании"
echo ""
echo -e "${BLUE}🆘 Помощь:${NC} make help"
echo ""
echo -e "${GREEN}💰 Стоимость: €0/месяц${NC} (Vercel Free + Supabase Free)"
echo ""

exit 0
