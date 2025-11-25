# План оптимизации проекта

## Текущие проблемы:
- **Общий размер:** 1.2 ГБ
- **node_modules:** 955 МБ
- **Избыточная документация:** 37+ MD файлов в корне
- **Дублирующиеся файлы:** множество планов, инструкций, гайдов

## Файлы для УДАЛЕНИЯ:

### Дублирующаяся документация (можно объединить):
- AUTO_PROJECT_CREATION_PLAN.md
- AUTO_REALIZATION_PLAN.md
- AUTO_SETUP_GUIDE.md
- BUILD_SYSTEM_SETUP.md
- CURSOR_CLOUD_SETUP_INSTRUCTIONS.md
- DEPLOYMENT_STATUS.md
- DEPLOY_AI_ROUTER.md
- DEPLOY_MANUAL_INSTRUCTIONS.md
- DEPLOY_MANUAL_STEPS.md
- DEPLOY_NOW.md
- DOCKER_QUICKSTART.md
- DOCKER_SETUP_COMPLETE.md
- DOCS_INDEX.md
- INSTALL_NODEJS.md
- MAKEFILE_UPDATE_SUMMARY.md
- MANUAL_DEPLOY.md
- MULTIMODEL_BUILD_QUICKSTART.md
- PARALLEL_START_PLAN.md
- PARALLEL_TASKS_PLAN.md
- PROJECT_OPTIMIZATION_REPORT.md
- PROJECT_SETUP_STATUS.json.example
- PROJECT_START_STATUS.json
- QUICK_COMMANDS.md
- QUICK_DEPLOY.md
- QUICK_PARALLEL_START.md
- QUICK_SETUP_GUIDE.md
- QUICK_START.md
- QUICK_START_PARALLEL.md
- QUICK_START_WEB.md
- SETUP_INSTRUCTIONS.md
- SETUP_PROGRESS.md
- START_HERE.md
- UPDATE_GUIDE.md
- WEB_DASHBOARD_SUMMARY.md
- WEB_SETUP_GUIDE.md
- plan.plan.md

### Временные файлы:
- auto_setup_state.json
- setup_checkpoints.json
- tmp/ (вся директория)

### Ненужные lock файлы (оставить только один):
- package-lock.json (если используем pnpm)
- web/package-lock.json (если используем pnpm)

## Файлы для СОХРАНЕНИЯ:

### Основные конфигурации:
- package.json
- pnpm-lock.yaml (или package-lock.json)
- .gitignore
- .dockerignore
- .env.example
- docker-compose.yml
- Makefile
- requirements.txt
- Brewfile

### Документация (упрощенная):
- README.md (главный)
- AGENTS.md
- COMPLETED_WORK.md

### Директории проекта:
- config/
- docs/ (очистить от дубликатов)
- examples/
- n8n-workflows/
- scripts/ (только необходимые)
- supabase/
- templates/
- web/ (без node_modules)
- .cursor/
- .github/
- .husky/
- .vscode/

### Скрипты (основные):
- scripts/accessibility-checker.js
- scripts/setup_project.sh
- scripts/deploy_all.sh
- create-project.sh
- sync-local.sh
- install_nodejs_tools.sh

## Результат оптимизации:
- Размер проекта без node_modules: ~50-100 МБ
- Упрощенная документация: 3-5 основных файлов
- Чистая структура без временных файлов
