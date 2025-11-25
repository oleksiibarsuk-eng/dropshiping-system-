# 📚 Индекс документации проекта

## 🚀 Начало работы (выберите один)

| Файл | Описание | Для кого |
|------|----------|----------|
| [START_HERE.md](START_HERE.md) | ⭐ **НАЧНИТЕ ЗДЕСЬ** - Быстрый старт за 3 минуты | Все новые пользователи |
| [QUICK_START_WEB.md](QUICK_START_WEB.md) | Быстрый запуск web dashboard | Web разработчики |
| [PARALLEL_START_PLAN.md](PARALLEL_START_PLAN.md) | 🆕 План параллельного старта с несколькими моделями | Продвинутые пользователи |
| [README.md](README.md) | Полное описание проекта | Обзор системы |

---

## 🌐 Web Dashboard

| Файл | Описание |
|------|----------|
| [WEB_SETUP_GUIDE.md](WEB_SETUP_GUIDE.md) | Детальное руководство по настройке Web UI |
| [WEB_DASHBOARD_SUMMARY.md](WEB_DASHBOARD_SUMMARY.md) | Что было создано, особенности |
| [COMPLETED_WORK.md](COMPLETED_WORK.md) | Отчет о завершенной работе |
| [web/README.md](web/README.md) | Документация Dashboard (техническая) |

---

## ⚙️ Установка и настройка

| Файл | Описание |
|------|----------|
| [INSTALL_NODEJS.md](INSTALL_NODEJS.md) | Установка Node.js (если нет) |
| [UPDATE_GUIDE.md](UPDATE_GUIDE.md) | 🆕 Обновление зависимостей проекта |
| [QUICK_COMMANDS.md](QUICK_COMMANDS.md) | Быстрые команды (Makefile) |
| [SETUP_INSTRUCTIONS.md](SETUP_INSTRUCTIONS.md) | Инструкции по настройке |
| [SETUP_PROGRESS.md](SETUP_PROGRESS.md) | Прогресс настройки |

---

## 🚢 Деплой

| Файл | Описание | Статус |
|------|----------|--------|
| [MANUAL_DEPLOY.md](MANUAL_DEPLOY.md) | Ручной деплой | Устарело (используйте Vercel) |
| [DEPLOY_NOW.md](DEPLOY_NOW.md) | Быстрый деплой | Устарело |
| [DEPLOY_AI_ROUTER.md](DEPLOY_AI_ROUTER.md) | Деплой AI Router | Специфично |
| [DEPLOY_MANUAL_STEPS.md](DEPLOY_MANUAL_STEPS.md) | Ручные шаги | Устарело |
| [DEPLOYMENT_STATUS.md](DEPLOYMENT_STATUS.md) | Статус деплоя | Устарело |
| [QUICK_DEPLOY.md](QUICK_DEPLOY.md) | Быстрый деплой | Устарело |

**Рекомендация**: Используйте `make web-deploy` для деплоя на Vercel!

---

## 📖 Детальная документация

### Настройка платформ
- [docs/SETUP_SHOPIFY.md](docs/SETUP_SHOPIFY.md) - Настройка Shopify
- [docs/SETUP_EBAY.md](docs/SETUP_EBAY.md) - Настройка eBay
- [docs/SETUP_META.md](docs/SETUP_META.md) - Настройка Meta Business
- [docs/SETUP_AUTODS.md](docs/SETUP_AUTODS.md) - Настройка AutoDS
- [docs/SETUP_N8N.md](docs/SETUP_N8N.md) - Настройка n8n
- [docs/SETUP_SUPABASE.md](docs/SETUP_SUPABASE.md) - Настройка Supabase

### База знаний
- [docs/KB_MAIN.md](docs/KB_MAIN.md) - Главная база знаний
- [docs/KB_PRODUCTS_RESEARCH.md](docs/KB_PRODUCTS_RESEARCH.md) - Products Research
- [docs/KB_SUPPLIERS.md](docs/KB_SUPPLIERS.md) - Suppliers
- [docs/KB_TECH_DOCS.md](docs/KB_TECH_DOCS.md) - Technical Documentation

### Архитектура
- [docs/ARCHITECTURE_OVERVIEW.md](docs/ARCHITECTURE_OVERVIEW.md) - Обзор архитектуры
- [AGENTS.md](AGENTS.md) - Описание AI агентов

---

## 🔧 Конфигурация

| Файл | Описание |
|------|----------|
| [Makefile](Makefile) | Команды для управления проектом |
| [package.json](package.json) | Dependencies (корневой) |
| [web/package.json](web/package.json) | Dependencies (web) |
| [.gitignore](.gitignore) | Игнорируемые файлы Git |

---

## 📊 Быстрая навигация

### Хочу запустить web интерфейс
→ [START_HERE.md](START_HERE.md)

### Хочу задеплоить на Vercel
→ Выполните: `make web-deploy`

### Нужна помощь с настройкой
→ [WEB_SETUP_GUIDE.md](WEB_SETUP_GUIDE.md)

### Хочу понять архитектуру
→ [README.md](README.md) + [docs/ARCHITECTURE_OVERVIEW.md](docs/ARCHITECTURE_OVERVIEW.md)

### Нужен список команд
→ [QUICK_COMMANDS.md](QUICK_COMMANDS.md) или выполните `make help`

### Нужно обновить зависимости
→ [UPDATE_GUIDE.md](UPDATE_GUIDE.md) или выполните `make update`

---

## ⚠️ Устаревшие файлы

Следующие файлы устарели и могут быть удалены:

- ❌ DEPLOY_*.md (используйте `make web-deploy`)
- ❌ QUICK_START.md (используйте START_HERE.md)
- ❌ QUICK_SETUP_GUIDE.md (используйте WEB_SETUP_GUIDE.md)

---

## 🤖 Использование AI моделей

### Быстрый старт с моделями

После развертывания AI Router вы можете использовать различные модели:

**Автоматический выбор** (рекомендуется):
```json
{
  "task_type": "simple_analysis",
  "prompt": "Ваш запрос",
  "use_cache": true
}
```

**Доступные модели**:
- **Ollama** (бесплатно): `llama3.1`, `codellama` - для простых задач
- **DeepSeek** (дешево): `deepseek-chat-v3`, `deepseek-coder-v3` - альтернатива GPT-4o
- **GPT-5.1** (премиум): для критических архитектурных задач
- **Claude Opus 4.1** (премиум): для глубокого анализа и ревью

📖 **Подробные инструкции**:
- [DEPLOY_AI_ROUTER.md](DEPLOY_AI_ROUTER.md) - раздел "Использование моделей"
- [docs/AI_MODELS_OPTIMIZATION.md](docs/AI_MODELS_OPTIMIZATION.md) - стратегия оптимизации
- [docs/WORKFLOW_MODEL_MIGRATION.md](docs/WORKFLOW_MODEL_MIGRATION.md) - миграция workflows

---

## 🆘 Нужна помощь?

1. **Начните с**: [START_HERE.md](START_HERE.md)
2. **Детальная настройка**: [WEB_SETUP_GUIDE.md](WEB_SETUP_GUIDE.md)
3. **Быстрые команды**: `make help`
4. **Проблемы**: См. секцию "Решение проблем" в соответствующих гайдах
5. **Использование моделей**: См. раздел "Использование AI моделей" выше

---

## 📈 Статистика проекта

- Markdown файлов в корне: 19
- Документов в docs/: 40+
- Конфигурационных файлов: 10+
- Web приложение: Next.js 14 + TypeScript

---

**Последнее обновление**: 24 ноября 2024
