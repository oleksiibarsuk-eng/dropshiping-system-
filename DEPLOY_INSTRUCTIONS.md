# 🚀 Инструкция по запуску и деплою

**Дата**: 2025-01-20  
**Статус**: Проект собран и готов к запуску

---

## ✅ Текущий статус

- ✅ Проект успешно собран
- ✅ Зависимости установлены
- ✅ Next.js приложение готово
- ⚠️ `.env.local` не настроен (нужно создать)

---

## 🎯 Варианты запуска

### Вариант 1: Локальный запуск в dev режиме (рекомендуется для разработки)

```bash
# 1. Создать .env.local из шаблона
cd web
cp .env.local.example .env.local

# 2. Заполнить переменные окружения
nano .env.local  # или любой редактор

# 3. Запустить dev сервер
pnpm dev
# или
npm run dev
```

**Откройте**: [http://localhost:3000](http://localhost:3000)

---

### Вариант 2: Запуск в production режиме локально

```bash
# 1. Убедитесь, что .env.local настроен
cd web
cp .env.local.example .env.local
# Заполните переменные

# 2. Запустить production сервер
pnpm start
# или
npm run start
```

**Откройте**: [http://localhost:3000](http://localhost:3000)

---

### Вариант 3: Деплой на Vercel (рекомендуется для production)

#### Шаг 1: Установить Vercel CLI

```bash
npm install -g vercel
```

#### Шаг 2: Войти в Vercel

```bash
vercel login
```

#### Шаг 3: Деплой

```bash
cd web
vercel --prod
```

**При первом деплое:**
1. Vercel спросит о настройках проекта
2. Выберите "Link to existing project" или создайте новый
3. Укажите Root Directory: `web` (если деплоите из корня)
4. Добавьте Environment Variables в Vercel Dashboard:
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY`

**После деплоя получите ссылку**: `https://your-app.vercel.app`

---

### Вариант 4: Деплой через GitHub (автоматический)

1. **Загрузите код на GitHub:**
```bash
git add .
git commit -m "Ready for deployment"
git push origin main
```

2. **Подключите к Vercel:**
   - Зайдите на [vercel.com](https://vercel.com)
   - Нажмите "Add New" → "Project"
   - Выберите ваш GitHub репозиторий
   - Настройки:
     - **Root Directory**: `web`
     - **Framework Preset**: Next.js
     - **Build Command**: `pnpm build` (или `npm run build`)
   - Добавьте Environment Variables
   - Нажмите "Deploy"

3. **Автодеплой настроен!** Каждый push в main будет автоматически деплоить.

---

### Вариант 5: Параллельный деплой всех компонентов (рекомендуется)

**Самый быстрый способ** задеплоить все компоненты одновременно:

```bash
make deploy-parallel
```

Или напрямую:

```bash
./scripts/deploy_parallel.sh
```

**Что деплоится параллельно:**

1. **Web Dashboard** → Vercel
   - Автоматическая сборка
   - Деплой на Vercel (если CLI установлен)
   - Логирование в `/tmp/deploy_parallel_logs/web_dashboard.log`

2. **Supabase Edge Functions** → Supabase
   - Деплой AI Router функции
   - Проверка подключения и настроек
   - Логирование в `/tmp/deploy_parallel_logs/supabase_functions.log`

3. **n8n Workflows** → Проверка готовности
   - Подсчет найденных workflows
   - Список файлов для импорта
   - Логирование в `/tmp/deploy_parallel_logs/n8n_workflows.log`

**Преимущества:**
- ⚡ Время деплоя сокращается в 2-3 раза
- 📊 Детальные логи каждого компонента
- ✅ Итоговый отчет со статусом всех деплоев
- 🔄 Продолжение при ошибке одного компонента

**Требования:**
- Node.js установлен (для Web Dashboard)
- Vercel CLI установлен (для деплоя Web Dashboard): `npm install -g vercel`
- Supabase CLI установлен (для деплоя Functions): `npm install -g supabase`
- Supabase проект связан: `supabase link --project-ref YOUR_REF`
- Vercel авторизован: `vercel login`

**Пример вывода:**

```
🚀 Параллельный деплой всех компонентов
==========================================

Параллельный деплой всех компонентов
========================================

ℹ️  Запуск деплоев в фоновом режиме...
ℹ️  Логи сохраняются в: /tmp/deploy_parallel_logs

ℹ️  Ожидание завершения деплоев...
ℹ️  Ожидание завершения: Web Dashboard (PID: 12345)
ℹ️  Ожидание завершения: Supabase Functions (PID: 12346)
ℹ️  Ожидание завершения: n8n Workflows (PID: 12347)

ℹ️  Все деплои завершены

Результаты деплоя
========================================

✅ Web Dashboard: ✅ Успешно
✅ Supabase Functions: ✅ Успешно
✅ n8n Workflows: ✅ Готов к импорту

==========================================
Итоговая статистика:
  ✅ Успешно: 2
  ❌ Ошибки: 0
  ⏭️  Пропущено: 0
  ✅ Готово: 1
==========================================
```

**После деплоя:**

1. Проверьте логи в `/tmp/deploy_parallel_logs/` при ошибках
2. Настройте Environment Variables в Vercel Dashboard
3. Импортируйте n8n workflows вручную в ваш n8n instance
4. Протестируйте все компоненты

---

## 🔐 Настройка переменных окружения

### Для локального запуска

Создайте `web/.env.local`:

```env
# Supabase (обязательно)
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key-here

# N8N (опционально)
N8N_WEBHOOK_URL=https://your-n8n-instance.com/webhook/...
N8N_API_KEY=your-n8n-api-key
```

**Где взять Supabase ключи:**
1. Зайдите в [Supabase Dashboard](https://supabase.com/dashboard)
2. Выберите ваш проект
3. Settings → API
4. Скопируйте:
   - **Project URL** → `NEXT_PUBLIC_SUPABASE_URL`
   - **anon public** key → `NEXT_PUBLIC_SUPABASE_ANON_KEY`

### Для Vercel

1. Зайдите в Vercel Dashboard → Ваш проект
2. Settings → Environment Variables
3. Добавьте:
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY`

---

## 📋 Быстрые команды

```bash
# Параллельный деплой всех компонентов (рекомендуется)
make deploy-parallel

# Dev режим
cd web && pnpm dev

# Production локально
cd web && pnpm start

# Деплой на Vercel (только Web Dashboard)
cd web && vercel --prod

# Проверка сборки
cd web && pnpm build
```

---

## ✅ Проверка готовности

Перед деплоем убедитесь:

- [ ] `.env.local` создан и заполнен (для локального запуска)
- [ ] Environment Variables добавлены в Vercel (для деплоя)
- [ ] Supabase проект создан и доступен
- [ ] Сборка проходит без ошибок: `pnpm build`

---

## 🆘 Решение проблем

### Ошибка: "Supabase credentials not found"

**Решение**: Создайте `.env.local` с правильными ключами

### Ошибка: "Vercel CLI not found"

**Решение**: 
```bash
npm install -g vercel
```

### Ошибка при деплое: "Build failed"

**Решение**: 
1. Проверьте логи в Vercel Dashboard
2. Убедитесь, что Root Directory указан как `web`
3. Проверьте, что все Environment Variables добавлены

---

## 📚 Дополнительные ресурсы

- [web/README.md](web/README.md) - Документация Web Dashboard
- [docs/SETUP_SUPABASE.md](docs/SETUP_SUPABASE.md) - Настройка Supabase
- [QUICK_START_WEB.md](QUICK_START_WEB.md) - Быстрый старт

---

**Готово к запуску!** 🎉

