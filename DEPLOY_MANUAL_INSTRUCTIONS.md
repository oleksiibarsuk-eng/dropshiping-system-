# 📋 Инструкции по ручному деплою

**Дата**: 2025-01-24  
**Статус**: Автоматический деплой пропущен (требуется установка инструментов)

## ✅ Что уже готово

- ✅ n8n workflows найдены (7 файлов)
- ✅ Структура проекта готова
- ✅ Код AI Router готов к развертыванию

## ⚠️ Что требует действий

### 1. Развертывание AI Router в Supabase

**Проблема**: Supabase CLI не установлен

**Решение**: Развертывание через Supabase Dashboard

#### Шаг 1: Создание таблиц базы данных

1. Откройте [Supabase Dashboard](https://supabase.com/dashboard)
2. Выберите ваш проект
3. Перейдите в **SQL Editor** (левое меню)
4. Нажмите **New query**
5. Откройте файл `supabase/migrations/001_create_ai_tables.sql`
6. Скопируйте весь SQL код
7. Вставьте в SQL Editor
8. Нажмите **Run**

**Проверка**:
```sql
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_name IN ('ai_cache', 'ai_usage_metrics');
```

Должны появиться 2 таблицы.

#### Шаг 2: Настройка секретов

1. В Dashboard → **Settings** → **Edge Functions** → **Secrets**
2. Добавьте следующие секреты:

| Имя секрета | Где найти |
|------------|-----------|
| `OPENAI_API_KEY` | [OpenAI Dashboard](https://platform.openai.com/api-keys) |
| `DEEPSEEK_API_KEY` | [DeepSeek Dashboard](https://platform.deepseek.com/api_keys) |
| `ANTHROPIC_API_KEY` | [Anthropic Console](https://console.anthropic.com/settings/keys) |
| `OPENROUTER_API_KEY` | [OpenRouter Dashboard](https://openrouter.ai/keys) |
| `GOOGLE_API_KEY` | [Google AI Studio](https://makersuite.google.com/app/apikey) |
| `SUPABASE_URL` | Dashboard → Settings → API → Project URL |
| `SUPABASE_SERVICE_ROLE_KEY` | Dashboard → Settings → API → service_role key |

> ⚠️ **Важно**: Используйте `service_role` key, а не `anon` key!

#### Шаг 3: Развертывание Edge Function

**Вариант A: Через Dashboard (рекомендуется)**

1. Dashboard → **Edge Functions** → **Create a new function**
2. **Function name**: `ai-router`
3. Скопируйте содержимое файла `supabase/functions/ai-router/index.ts`
4. Вставьте в редактор кода
5. Нажмите **Deploy**

**Вариант B: Через CLI (после установки)**

```bash
# Установка Supabase CLI
npm install -g supabase

# Логин
supabase login

# Связь с проектом
supabase link --project-ref YOUR_PROJECT_REF

# Развертывание
supabase functions deploy ai-router
```

#### Шаг 4: Проверка развертывания

1. Dashboard → **Edge Functions** → `ai-router`
2. Перейдите на вкладку **Logs**
3. Проверьте, что нет ошибок

**Тест функции**:
```bash
curl -X POST https://YOUR_PROJECT.supabase.co/functions/v1/ai-router \
  -H "Authorization: Bearer YOUR_ANON_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "simple_analysis",
    "prompt": "Привет, это тест"
  }'
```

---

### 2. Развертывание Web Dashboard

**Проблема**: Node.js не установлен

**Решение**: Установите Node.js и выполните деплой

#### Шаг 1: Установка Node.js

**macOS**:
```bash
brew install node
# или
brew install nvm
nvm install --lts
```

**Linux**:
```bash
curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
sudo apt-get install -y nodejs
```

#### Шаг 2: Установка зависимостей

```bash
cd web
npm install
# или
pnpm install
```

#### Шаг 3: Настройка переменных окружения

Создайте файл `web/.env.local`:
```env
NEXT_PUBLIC_SUPABASE_URL=your_supabase_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_anon_key
```

#### Шаг 4: Сборка и деплой

**Локальная сборка**:
```bash
npm run build
npm start
```

**Деплой на Vercel**:
```bash
npm install -g vercel
vercel
```

Или через GitHub:
1. Запушите код в GitHub
2. Подключите репозиторий к Vercel
3. Настройте переменные окружения в Vercel Dashboard

---

### 3. Импорт n8n Workflows

**Найдено**: 7 workflow файлов в `n8n-workflows/`

**Импорт**:
1. Откройте ваш n8n instance
2. Перейдите в **Workflows**
3. Нажмите **Import from File**
4. Выберите файлы из `n8n-workflows/`:
   - `product-sourcing.json`
   - `cursor-ai-optimizer.json`
   - `figma-design-sync.json`
   - `ai-model-router-example.json`
   - и другие...

**Настройка**:
- Обновите API ключи в каждом workflow
- Настройте Supabase credentials
- Проверьте переменные окружения

---

## 📝 Чеклист деплоя

- [ ] Созданы таблицы в Supabase (`ai_cache`, `ai_usage_metrics`)
- [ ] Настроены секреты в Supabase Edge Functions
- [ ] Развернут AI Router Edge Function
- [ ] Протестирован AI Router
- [ ] Установлен Node.js
- [ ] Установлены зависимости Web Dashboard
- [ ] Настроен `.env.local` для Web Dashboard
- [ ] Собран Web Dashboard
- [ ] Развернут Web Dashboard (Vercel/другой хостинг)
- [ ] Импортированы n8n workflows
- [ ] Настроены API ключи в n8n workflows

---

## 🔧 Установка недостающих инструментов

### Supabase CLI
```bash
npm install -g supabase
```

### Node.js и менеджеры пакетов
```bash
# macOS
brew install node pnpm

# Linux
curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
sudo apt-get install -y nodejs
npm install -g pnpm
```

### Docker (опционально, для локальной разработки)
```bash
# macOS
brew install --cask docker

# Linux
sudo apt-get install docker.io
```

---

## 📚 Дополнительная документация

- `DEPLOY_AI_ROUTER.md` - Детальная инструкция по развертыванию AI Router
- `DEPLOY_MANUAL_STEPS.md` - Ручные шаги развертывания
- `docs/PHASE_0_CHECKLIST.md` - Полный чеклист настройки
- `docs/SETUP_SUPABASE.md` - Настройка Supabase

---

## ✅ После завершения деплоя

1. Проверьте развертывание:
   ```bash
   make validate
   ```

2. Протестируйте AI Router:
   ```bash
   curl -X POST https://YOUR_PROJECT.supabase.co/functions/v1/ai-router \
     -H "Authorization: Bearer YOUR_ANON_KEY" \
     -H "Content-Type: application/json" \
     -d '{"task_type": "simple_analysis", "prompt": "Тест"}'
   ```

3. Откройте Web Dashboard и проверьте работу

4. Запустите n8n workflows и проверьте их выполнение

---

**Последнее обновление**: 2025-01-24

