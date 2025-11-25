# 📦 Установка Node.js - Пошаговая инструкция

## Вариант 1: Официальный установщик (РЕКОМЕНДУЕТСЯ)

### Шаг 1: Скачивание
1. Откройте браузер
2. Перейдите на https://nodejs.org/
3. Нажмите на кнопку **"Download Node.js (LTS)"** - это версия с долгосрочной поддержкой
4. Будет скачан файл вида `node-vXX.X.X.pkg`

### Шаг 2: Установка
1. Откройте скачанный `.pkg` файл
2. Следуйте инструкциям установщика:
   - Нажмите "Continue"
   - Прочитайте лицензию и нажмите "Agree"
   - Выберите место установки (обычно Applications)
   - Введите пароль администратора
   - Дождитесь завершения установки

### Шаг 3: Проверка
Откройте терминал и выполните:
```bash
node --version
npm --version
```

Должны отобразиться версии, например:
```
v20.11.0
10.2.4
```

## Вариант 2: Через Homebrew (если есть подключение)

```bash
brew install node
npm install -g pnpm supabase
```

## Вариант 3: Через nvm (Node Version Manager)

```bash
# Установка nvm
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash

# Перезагрузите терминал или выполните:
source ~/.zshrc  # или ~/.bash_profile

# Установка Node.js LTS
nvm install --lts
nvm use --lts
```

## После установки Node.js

Выполните:
```bash
./install_nodejs_tools.sh
```

Этот скрипт автоматически установит:
- pnpm
- Supabase CLI
- Зависимости проекта

## 🤖 Использование AI моделей

После установки Node.js и развертывания AI Router вы можете использовать различные модели:

### Быстрый пример

```bash
curl -X POST "https://your-project.supabase.co/functions/v1/ai-router" \
  -H "Authorization: Bearer YOUR_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "task_type": "simple_analysis",
    "prompt": "Что такое Node.js?",
    "use_cache": true
  }'
```

### Доступные модели

- **Ollama** (локально, бесплатно): `llama3.1`, `codellama`
- **DeepSeek** (дешево): `deepseek-chat-v3`, `deepseek-coder-v3`
- **GPT-5.1** (премиум): для архитектурных задач
- **Claude Opus 4.1** (премиум): для ревью кода

📖 **Подробнее**: [DEPLOY_AI_ROUTER.md](DEPLOY_AI_ROUTER.md) - раздел "Использование моделей"
