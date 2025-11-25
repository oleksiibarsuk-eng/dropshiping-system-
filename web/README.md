# 🌐 Web Dashboard для Системы Дропшиппинга

Современная панель управления на Next.js 14 с русским интерфейсом.

## 🚀 Быстрый старт

### 1. Установка зависимостей

```bash
# Из корневой директории проекта
make web-install

# Или напрямую из web/
cd web
npm install
```

### 2. Настройка окружения

Скопируйте `.env.local.example` в `.env.local` и заполните переменные:

```bash
cp .env.local.example .env.local
```

Отредактируйте `.env.local`:
```env
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
```

### 3. Запуск dev сервера

```bash
# Из корневой директории
make web-dev

# Или из web/
npm run dev
```

Откройте [http://localhost:3000](http://localhost:3000) в браузере.

## 📦 Структура проекта

```
web/
├── app/                    # Next.js App Router
│   ├── (dashboard)/       # Dashboard routes (с layout)
│   │   ├── layout.tsx     # Dashboard layout с sidebar
│   │   ├── page.tsx       # Главная страница dashboard
│   │   ├── products/      # Управление товарами
│   │   ├── orders/        # Заказы
│   │   ├── agents/        # AI Агенты
│   │   ├── analytics/     # Аналитика
│   │   └── settings/      # Настройки
│   ├── api/               # API routes
│   ├── layout.tsx         # Root layout
│   ├── page.tsx           # Landing page
│   └── globals.css        # Global styles
├── components/            # React компоненты
│   ├── ui/               # UI компоненты (кнопки, карточки и т.д.)
│   └── dashboard/        # Dashboard-специфичные компоненты
├── lib/                  # Утилиты и библиотеки
│   ├── supabase.ts       # Supabase клиент
│   └── utils.ts          # Общие утилиты
├── public/               # Статические файлы
├── next.config.js        # Next.js конфигурация
├── tailwind.config.ts    # Tailwind CSS конфигурация
├── tsconfig.json         # TypeScript конфигурация
└── package.json          # Dependencies
```

## 🎨 Особенности

- ✅ **Next.js 14** - App Router, Server Components
- ✅ **TypeScript** - Полная типизация
- ✅ **Tailwind CSS** - Utility-first CSS
- ✅ **Supabase** - Backend и база данных
- ✅ **Русский интерфейс** - Полностью на русском языке
- ✅ **Responsive** - Адаптивный дизайн

## 📄 Доступные страницы

- `/` - Landing page
- `/dashboard` - Главная панель управления
- `/dashboard/products` - Управление товарами
- `/dashboard/orders` - Заказы
- `/dashboard/agents` - AI Агенты
- `/dashboard/analytics` - Аналитика
- `/dashboard/settings` - Настройки

## 🔧 Команды Makefile

Из корневой директории проекта:

```bash
make web-install   # Установить зависимости
make web-dev       # Запустить dev сервер
make web-build     # Собрать для production
make web-start     # Запустить production сервер
make web-deploy    # Деплой на Vercel
make web-clean     # Очистить node_modules и .next
```

## 🚢 Деплой на Vercel

### Вариант 1: Через CLI (рекомендуется)

```bash
# Установить Vercel CLI (если не установлен)
npm install -g vercel

# Деплой
make web-deploy

# Или из web/
cd web
vercel --prod
```

### Вариант 2: Через GitHub

1. Загрузите код на GitHub
2. Зайдите на [vercel.com](https://vercel.com)
3. Нажмите "Import Project"
4. Выберите ваш репозиторий
5. Настройте переменные окружения:
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY`
6. Root Directory: `web`
7. Нажмите "Deploy"

### Вариант 3: Через Vercel Dashboard

1. Зайдите на [vercel.com/new](https://vercel.com/new)
2. Подключите GitHub репозиторий
3. В настройках установите:
   - **Framework Preset**: Next.js
   - **Root Directory**: `web`
   - **Build Command**: `npm run build`
   - **Output Directory**: `.next`
4. Добавьте Environment Variables
5. Deploy!

## 🔐 Безопасность

- ⚠️ Никогда не коммитьте `.env.local` в Git
- ⚠️ Используйте Environment Variables в Vercel для production
- ⚠️ Проверяйте `.gitignore` перед коммитом

## 💰 Стоимость

### Vercel (рекомендуется)
- **Hobby (Free)**:
  - 100GB bandwidth
  - Unlimited сайтов
  - Serverless Functions
  - Идеально для старта!

- **Pro ($20/мес)**:
  - 1TB bandwidth
  - Team collaboration
  - Для production с командой

### Supabase
- **Free tier**:
  - 500MB database
  - 1GB file storage
  - 50,000 monthly active users
  - Достаточно для начала!

**Итого: €0/мес для старта!** 🎉

## 📚 Следующие шаги

1. ✅ Базовая структура готова
2. 🔄 Добавить страницы для Products, Orders, Agents
3. 🔄 Интегрировать с n8n workflows
4. 🔄 Добавить real-time обновления через Supabase
5. 🔄 Добавить графики и аналитику (Recharts)
6. 🔄 Добавить аутентификацию (Supabase Auth)

## 🆘 Поддержка

При проблемах обращайтесь к документации:
- [Next.js Docs](https://nextjs.org/docs)
- [Vercel Docs](https://vercel.com/docs)
- [Supabase Docs](https://supabase.com/docs)
- [Tailwind CSS Docs](https://tailwindcss.com/docs)
