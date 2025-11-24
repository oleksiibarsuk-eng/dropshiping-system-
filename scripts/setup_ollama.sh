#!/bin/bash

# Скрипт для установки и настройки Ollama локально
# Использование: ./scripts/setup_ollama.sh

set -e

echo "🚀 Настройка Ollama для локальных AI моделей"
echo "=============================================="

# Проверка операционной системы
OS="$(uname -s)"
case "${OS}" in
    Linux*)     MACHINE=Linux;;
    Darwin*)    MACHINE=Mac;;
    *)          MACHINE="UNKNOWN:${OS}"
esac

echo "📦 Обнаружена ОС: $MACHINE"

# Проверка наличия Ollama
if command -v ollama &> /dev/null; then
    echo "✅ Ollama уже установлен"
    ollama --version
else
    echo "📥 Установка Ollama..."
    
    if [ "$MACHINE" = "Mac" ]; then
        # macOS установка через Homebrew
        if command -v brew &> /dev/null; then
            echo "Установка через Homebrew..."
            brew install ollama
        else
            echo "❌ Homebrew не найден. Установите Ollama вручную:"
            echo "   curl -fsSL https://ollama.com/install.sh | sh"
            exit 1
        fi
    elif [ "$MACHINE" = "Linux" ]; then
        # Linux установка
        echo "Установка через официальный скрипт..."
        curl -fsSL https://ollama.com/install.sh | sh
    else
        echo "❌ Неподдерживаемая ОС. Установите Ollama вручную:"
        echo "   https://ollama.com/download"
        exit 1
    fi
fi

# Запуск Ollama сервиса
echo ""
echo "🔄 Запуск Ollama сервиса..."
if [ "$MACHINE" = "Mac" ]; then
    # macOS - запуск через launchd
    if ! pgrep -x "ollama" > /dev/null; then
        ollama serve &
        sleep 3
    fi
else
    # Linux - запуск через systemd или вручную
    if ! pgrep -x "ollama" > /dev/null; then
        ollama serve &
        sleep 3
    fi
fi

# Проверка доступности
echo "🔍 Проверка доступности Ollama..."
if curl -s http://localhost:11434/api/tags > /dev/null; then
    echo "✅ Ollama сервис работает на http://localhost:11434"
else
    echo "⚠️  Ollama сервис не отвечает. Убедитесь, что он запущен."
fi

# Список моделей для установки
MODELS=(
    "llama3.1:8b"
    "codellama:7b"
    "deepseek-coder:6.7b"
    "deepseek-coder:33b"
    "mistral:7b"
)

echo ""
echo "📥 Установка моделей Ollama..."
echo "Это может занять некоторое время в зависимости от скорости интернета"
echo ""

for model in "${MODELS[@]}"; do
    echo "📦 Установка модели: $model"
    ollama pull "$model" || {
        echo "⚠️  Не удалось установить $model, продолжаем..."
    }
done

echo ""
echo "✅ Установленные модели:"
ollama list

echo ""
echo "🧪 Тестирование моделей..."
echo ""

# Тест llama3.1
echo "Тест llama3.1..."
if ollama run llama3.1 "Hello, test" > /dev/null 2>&1; then
    echo "✅ llama3.1 работает"
else
    echo "⚠️  llama3.1 не отвечает"
fi

# Тест codellama
echo "Тест codellama..."
if ollama run codellama "def hello():" > /dev/null 2>&1; then
    echo "✅ codellama работает"
else
    echo "⚠️  codellama не отвечает"
fi

echo ""
echo "📝 Настройка переменных окружения..."
echo ""
echo "Добавьте в ваш .env файл:"
echo "OLLAMA_BASE_URL=http://localhost:11434"
echo ""

# Создание конфигурационного файла
CONFIG_DIR="$HOME/.config/ollama-dropshipping"
mkdir -p "$CONFIG_DIR"

cat > "$CONFIG_DIR/config.json" << EOF
{
  "base_url": "http://localhost:11434",
  "models": {
    "llama3.1": {
      "name": "llama3.1:8b",
      "use_cases": ["general_purpose", "text_generation"]
    },
    "codellama": {
      "name": "codellama:7b",
      "use_cases": ["code_generation", "code_completion"]
    },
    "deepseek-coder": {
      "name": "deepseek-coder:6.7b",
      "use_cases": ["code_optimization", "algorithmic_logic"]
    },
    "deepseek-coder-33b": {
      "name": "deepseek-coder:33b",
      "use_cases": ["advanced_code_optimization", "complex_algorithms"]
    },
    "mistral": {
      "name": "mistral:7b",
      "use_cases": ["general_purpose", "text_generation"]
    }
  },
  "default_model": "llama3.1"
}
EOF

echo "✅ Конфигурация сохранена в $CONFIG_DIR/config.json"

echo ""
echo "🎉 Настройка Ollama завершена!"
echo ""
echo "Следующие шаги:"
echo "1. Добавьте OLLAMA_BASE_URL в ваш .env файл"
echo "2. Используйте модели в n8n workflows через HTTP Request node"
echo "3. Проверьте документацию: docs/AI_MODELS_OPTIMIZATION.md"
echo ""

