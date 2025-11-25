# 🔧 Список проблем деплоя и их решения

**Дата создания**: 2025-11-25  
**Статус**: Требуется ручное вмешательство для некоторых проблем

---

## ✅ Автоматически исправлено

1. **Supabase CLI** - ✅ Установлен через Homebrew
2. **Сборка проекта** - ✅ Успешно завершена
3. **n8n Workflows** - ✅ Найдено 7 workflows, готовы к импорту

---

## ⚠️ Проблемы, требующие ручного решения

### 1. Vercel CLI не установлен

**Проблема**: 
```
npm ERR! permissions issue
```

**Причина**: 
- Недостаточно прав для глобальной установки через npm
- Возможны проблемы с правами доступа к директории npm

**Решение (выберите один вариант):**

#### Вариант A: Установка через pnpm (рекомендуется)
```bash
pnpm add -g vercel
```

#### Вариант B: Установка с sudo
```bash
sudo npm install -g vercel
```

#### Вариант C: Исправление прав npm
```bash
mkdir -p ~/.npm-global
npm config set prefix '~/.npm-global'
echo 'export PATH=~/.npm-global/bin:$PATH' >> ~/.zshrc
source ~/.zshrc
npm install -g vercel
```

#### Вариант D: Использование npx (без установки)
Скрипт можно модифицировать для использования `npx vercel` вместо `vercel`

**Приоритет**: 🔴 Высокий (необходимо для деплоя Web Dashboard)

---

### 2. Supabase проект не связан

**Проблема**: 
```
⚠️ Проект не связан (supabase link)
```

**Решение**:
```bash
# 1. Войти в Supabase
supabase login

# 2. Связать проект
supabase link --project-ref YOUR_PROJECT_REF
```

**Где найти PROJECT_REF:**
- Supabase Dashboard → Settings → General → Reference ID

**Приоритет**: 🔴 Высокий (необходимо для деплоя Supabase Functions)

---

### 3. Environment Variables не настроены

**Проблема**: 
- Web Dashboard требует `.env.local` с Supabase ключами
- Vercel требует Environment Variables в Dashboard

**Решение для локального запуска**:
```bash
cd web
cp .env.local.example .env.local
# Отредактируйте .env.local и добавьте:
# NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
# NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
```

**Решение для Vercel**:
1. Зайдите в Vercel Dashboard → Ваш проект
2. Settings → Environment Variables
3. Добавьте:
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY`

**Приоритет**: 🟡 Средний (необходимо для работы приложения)

---

### 4. Supabase секреты не настроены

**Проблема**: 
- Edge Functions требуют API ключи в Supabase Secrets

**Решение**:
```bash
# После связывания проекта
supabase secrets set OPENAI_API_KEY="your-key"
supabase secrets set DEEPSEEK_API_KEY="your-key"
supabase secrets set ANTHROPIC_API_KEY="your-key"
supabase secrets set OPENROUTER_API_KEY="your-key"
supabase secrets set SUPABASE_URL="https://your-project.supabase.co"
supabase secrets set SUPABASE_SERVICE_ROLE_KEY="your-service-role-key"
```

**Где найти ключи:**
- OpenAI: https://platform.openai.com/api-keys
- DeepSeek: https://platform.deepseek.com/api_keys
- Anthropic: https://console.anthropic.com/settings/keys
- OpenRouter: https://openrouter.ai/keys
- Supabase Service Role Key: Dashboard → Settings → API → service_role key

**Приоритет**: 🟡 Средний (необходимо для работы AI Router)

---

### 5. n8n Workflows требуют ручного импорта

**Проблема**: 
- 7 workflows найдено, но требуют ручного импорта

**Решение**:
1. Откройте ваш n8n instance
2. Перейдите в Workflows
3. Нажмите "Import from File"
4. Импортируйте файлы из `n8n-workflows/`:
   - `product-sourcing.json`
   - `ebay-listing-automation.json`
   - `ebay-order-fulfillment.json`
   - `ai-model-router-example.json`
   - `cursor-ai-optimizer.json`
   - `cache-helper.json`
   - `figma-design-sync.json`

**Приоритет**: 🟢 Низкий (можно сделать позже)

---

## 🔄 Автоматические исправления (реализовано)

### Оптимизация скрипта деплоя

1. **Совместимость с bash 3.2** - заменены ассоциативные массивы на обычные переменные
2. **Обработка ошибок** - улучшена обработка ошибок в фоновых процессах
3. **Логирование** - все логи сохраняются в `/tmp/deploy_parallel_logs/`

---

## 📋 Чеклист для полного деплоя

- [ ] Установить Vercel CLI (один из вариантов выше)
- [ ] Войти в Vercel: `vercel login`
- [ ] Войти в Supabase: `supabase login`
- [ ] Связать Supabase проект: `supabase link --project-ref YOUR_REF`
- [ ] Настроить Supabase секреты (см. раздел 4)
- [ ] Создать `.env.local` для локального запуска (опционально)
- [ ] Настроить Environment Variables в Vercel Dashboard
- [ ] Импортировать n8n workflows (опционально)

---

## 🚀 После исправления проблем

Запустите деплой снова:
```bash
make deploy-parallel
```

Или проверьте статус:
```bash
# Проверить установленные инструменты
make check-tools

# Проверить логи последнего деплоя
ls -la /tmp/deploy_parallel_logs/
```

---

## 📊 Текущий статус компонентов

| Компонент | Статус | Проблема |
|-----------|--------|----------|
| Web Dashboard | ⚠️ Собран | Vercel CLI не установлен |
| Supabase Functions | ⚠️ Готов | Проект не связан |
| n8n Workflows | ✅ Готов | Требуется ручной импорт |

---

**Последнее обновление**: 2025-11-25

