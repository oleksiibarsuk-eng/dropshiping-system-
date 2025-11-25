# 🌐 Руководство по запуску Web Dashboard

Пошаговая инструкция для запуска веб-интерфейса системы дропшиппинга.

## ✅ Предварительные требования

1. **Node.js** установлен (версия 18+)
   - Проверьте: `node --version`
   - Если нет - см. [INSTALL_NODEJS.md](INSTALL_NODEJS.md)

2. **npm** или **pnpm** доступен
   - Проверьте: `npm --version`

3. **Supabase проект** создан
   - Если нет - см. [docs/SETUP_SUPABASE.md](docs/SETUP_SUPABASE.md)

## 🚀 Запуск за 3 минуты

### Шаг 1: Установите зависимости

```bash
cd "/Users/admin/Documents/drop new/dropshiping-system--2"
make web-install
```

### Шаг 2: Настройте окружение

```bash
cd web
cp .env.local.example .env.local
```

Отредактируйте `web/.env.local`:
```env
NEXT_PUBLIC_SUPABASE_URL=https://ваш-проект.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=ваш-anon-ключ
```

Где взять эти данные:
1. Зайдите на [supabase.com](https://supabase.com)
2. Откройте ваш проект
3. Перейдите в Settings → API
4. Скопируйте:
   - Project URL → `NEXT_PUBLIC_SUPABASE_URL`
   - anon public → `NEXT_PUBLIC_SUPABASE_ANON_KEY`

### Шаг 3: Запустите dev сервер

```bash
make web-dev
```

Откройте в браузере: [http://localhost:3000](http://localhost:3000)

**Готово!** 🎉

## 📊 Что вы увидите

1. **Landing Page** (`/`)
   - Приветственная страница
   - Кнопка "Открыть панель управления"

2. **Dashboard** (`/dashboard`)
   - Статистика (листинги, заказы, прибыль)
   - Статус AI агентов
   - Последняя активность

3. **Sidebar** с разделами:
   - 📊 Дашборд
   - 🛍️ Товары (TODO)
   - 📦 Заказы (TODO)
   - 🤖 AI Агенты (TODO)
   - 📈 Аналитика (TODO)
   - ⚙️ Настройки (TODO)

## 🔧 Доступные команды

```bash
# Из корневой директории
make web-install    # Установить зависимости
make web-dev        # Запустить dev сервер
make web-build      # Собрать для production
make web-start      # Запустить production
make web-deploy     # Деплой на Vercel
make web-clean      # Очистить кэш

# Или из web/
cd web
npm install         # Установить зависимости
npm run dev         # Dev сервер
npm run build       # Production build
npm run start       # Production сервер
```

## 🚢 Деплой на Vercel (бесплатно!)

### Вариант 1: Через команду (быстро)

```bash
make web-deploy
```

При первом запуске:
1. Vercel CLI попросит войти (откроется браузер)
2. Выберите "Continue with GitHub"
3. Подтвердите деплой
4. Готово! Получите ссылку типа `https://your-app.vercel.app`

### Вариант 2: Через GitHub (автодеплой)

1. **Загрузите код на GitHub:**
```bash
git add .
git commit -m "Add web dashboard"
git push origin cursor-1
```

2. **Подключите к Vercel:**
   - Зайдите на [vercel.com](https://vercel.com)
   - Нажмите "Add New" → "Project"
   - Выберите ваш GitHub репозиторий
   - В настройках установите:
     - Root Directory: `web`
     - Framework Preset: Next.js
   - Добавьте Environment Variables:
     ```
     NEXT_PUBLIC_SUPABASE_URL=ваш_url
     NEXT_PUBLIC_SUPABASE_ANON_KEY=ваш_ключ
     ```
   - Нажмите "Deploy"

3. **Автодеплой настроен!**
   - Каждый `git push` = автоматический деплой
   - Vercel создаст preview для PR
   - Production деплой при мерже в main

## 💰 Стоимость

### 100% БЕСПЛАТНО для старта:

**Vercel Free (Hobby):**
- Unlimited проектов
- 100GB bandwidth/месяц
- Serverless Functions
- Автоматический HTTPS
- Custom domains
- **€0/месяц**

**Supabase Free:**
- 500MB PostgreSQL
- 1GB file storage
- 50K monthly active users
- Real-time subscriptions
- **€0/месяц**

**Итого: €0/месяц!** 🎉

При росте трафика:
- Vercel Pro: $20/мес (1TB bandwidth)
- Supabase Pro: $25/мес (8GB database)

## 🐛 Решение проблем

### Ошибка: "Module not found"

```bash
make web-clean
make web-install
make web-dev
```

### Ошибка: "Supabase connection failed"

Проверьте `.env.local`:
- URL должен начинаться с `https://`
- Ключ должен быть anon (public), не service_role

### Порт 3000 занят

Убейте процесс или используйте другой порт:
```bash
PORT=3001 npm run dev
```

### TypeScript ошибки

```bash
cd web
npm run build
```

Если ошибки остались - проверьте `tsconfig.json`

## 📱 Мобильная версия

Dashboard полностью responsive и работает на:
- 📱 Смартфонах
- 📱 Планшетах
- 💻 Десктопах

## 🔐 Безопасность

### ⚠️ ВАЖНО: Не коммитьте секреты!

Проверьте что `.env.local` в `.gitignore`:
```bash
# В web/.gitignore
.env*.local
.env
```

Проверьте перед коммитом:
```bash
git status
# .env.local НЕ должен быть в списке
```

### Для production используйте:

1. **Vercel Environment Variables**
   - Settings → Environment Variables
   - Добавьте для Production/Preview/Development

2. **Не используйте service_role ключ в браузере!**
   - Только anon key (public)
   - Service_role только для backend

## 📚 Следующие шаги

1. ✅ Dashboard запущен
2. 🔄 Создайте страницы Products, Orders
3. 🔄 Подключите к Supabase базе
4. 🔄 Интегрируйте n8n workflows
5. 🔄 Добавьте аутентификацию
6. 🔄 Задеплойте на Vercel

## 🆘 Нужна помощь?

Смотрите документацию:
- [web/README.md](web/README.md) - детальная документация
- [docs/SETUP_SUPABASE.md](docs/SETUP_SUPABASE.md) - настройка Supabase
- [Next.js Docs](https://nextjs.org/docs)
- [Vercel Docs](https://vercel.com/docs)
