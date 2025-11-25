# 🚀 НАЧНИТЕ ЗДЕСЬ

## 🐳 Запуск через Docker (Рекомендуется)

### Быстрый старт с Docker

```bash
# 1. Настройте переменные окружения
cp .env.example .env
cp web/.env.local.example web/.env.local
# Заполните реальными значениями в .env и web/.env.local

# 2. Запустите все сервисы
make docker-dev

# 3. Откройте в браузере:
# - Web Dashboard: http://localhost:3000
# - n8n: http://localhost:5678
# - Supabase Functions: http://localhost:54321
```

📖 **Подробнее про Docker** → [docs/DOCKER_SETUP.md](docs/DOCKER_SETUP.md)

---

## ⚡ Запуск Web Dashboard без Docker (за 3 минуты)

### 1️⃣ Убедитесь что Node.js установлен

```bash
node --version
# Должно показать v18.x.x или выше
```

❌ **Нет Node.js?** → См. [INSTALL_NODEJS.md](INSTALL_NODEJS.md)

### 2️⃣ Установите зависимости

```bash
make web-install
```

### 3️⃣ Настройте окружение

```bash
cd web
cp .env.local.example .env.local
nano .env.local  # или используйте любой редактор
```

Замените в `.env.local`:
```env
NEXT_PUBLIC_SUPABASE_URL=https://ваш-проект.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=ваш-anon-ключ
```

📖 Где взять ключи Supabase? → [docs/SETUP_SUPABASE.md](docs/SETUP_SUPABASE.md)

### 4️⃣ Запустите!

```bash
cd ..
make web-dev
```

### 5️⃣ Откройте браузер

🌐 [http://localhost:3000](http://localhost:3000)

---

## 🎉 Готово!

Вы увидите:
- Landing page с кнопкой "Открыть панель управления"
- Dashboard с метриками
- Sidebar с навигацией

---

## 📚 Дальше

### Нужна помощь?
- 📖 [WEB_SETUP_GUIDE.md](WEB_SETUP_GUIDE.md) - Детальное руководство
- ⚡ [QUICK_START_WEB.md](QUICK_START_WEB.md) - Быстрый старт
- 📊 [WEB_DASHBOARD_SUMMARY.md](WEB_DASHBOARD_SUMMARY.md) - Что было создано

### 🚀 Параллельный старт с несколькими моделями?
- 📋 [PARALLEL_START_PLAN.md](PARALLEL_START_PLAN.md) - План распределения задач между моделями

### Готовы к деплою?
```bash
make web-deploy
```

### Проблемы?
```bash
# Очистить кэш и переустановить
make web-clean
make web-install
make web-dev
```

---

## 💡 Доступные команды

### Docker команды
```bash
make docker-build      # Сборка Docker образов
make docker-dev        # Запуск в режиме разработки
make docker-prod       # Запуск в production режиме
make docker-up         # Запуск всех контейнеров
make docker-down       # Остановка всех контейнеров
make docker-logs       # Просмотр логов
make docker-ps         # Статус контейнеров
```

### Web команды (без Docker)
```bash
make web-install    # Установить зависимости
make web-dev        # Запустить dev сервер (localhost:3000)
make web-build      # Собрать для production
make web-start      # Запустить production сервер
make web-deploy     # Деплой на Vercel
make web-clean      # Очистить кэш
```

---

## 💰 Стоимость

**€0/месяц** для старта! 🎉

- Vercel Free tier: 100GB bandwidth
- Supabase Free tier: 500MB database
- Next.js: Open-source

---

## 🌍 Язык интерфейса

**Полностью на русском!** 🇷🇺

---

**Вопросы?** Смотрите документацию в [web/README.md](web/README.md)
