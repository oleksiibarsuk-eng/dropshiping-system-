# 🚀 Быстрая настройка Shopify

## Быстрый старт (5 минут)

### Вариант 1: Интерактивный скрипт (рекомендуется)

```bash
# Запустите интерактивный скрипт
./scripts/setup_shopify.sh
```

Скрипт проведет вас через все шаги и автоматически сохранит данные в Bitwarden.

### Вариант 2: Ручная настройка

## 📋 Пошаговая инструкция

### Шаг 1: Регистрация (2 минуты)

1. Откройте [shopify.com](https://www.shopify.com)
2. Создайте аккаунт
3. Выберите план:
   - **Basic** ($39/месяц) - для продакшена
   - **Пробный период** (14 дней) - для тестирования

### Шаг 2: Заполнение деталей (1 минута)

1. **Название магазина** → станет частью URL (например: `yourstore.myshopify.com`)
2. **Физический адрес** → для юридической информации
3. **Валюта** → USD (для US рынка) или EUR (для EU рынка)

### Шаг 3: Создание API (2 минуты) ⚠️ КРИТИЧНО

1. Перейдите: **Settings** → **Apps and sales channels**
2. Выберите: **Develop apps** → **Create app**
3. Имя приложения: `Dropshipping System Integration`
4. Перейдите в: **API credentials**
5. Настройте **Admin API scope** (выберите все):
   - ✅ `read_products`
   - ✅ `write_products`
   - ✅ `read_orders`
   - ✅ `write_orders`
   - ✅ `read_inventory`
   - ✅ `write_inventory`
6. Нажмите: **Save**
7. Нажмите: **Install app**
8. **СРОЧНО скопируйте Admin Access Token** (показывается только один раз!)

### Шаг 4: Сохранение данных

#### Автоматическое сохранение в Bitwarden

```bash
# 1. Разблокируйте Bitwarden
export BW_SESSION=$(bw unlock --raw)

# 2. Сохраните ключи
./scripts/save_shopify_keys_to_bitwarden.sh \
  'yourstore.myshopify.com' \
  'your-api-key' \
  'your-access-token' \
  'store-id'  # опционально
```

#### Ручное сохранение

Сохраните в Bitwarden/1Password:
- **Store URL**: `yourstore.myshopify.com`
- **Admin API Key**: (из раздела API credentials)
- **Admin Access Token**: (показан после установки приложения)
- **Store ID**: (опционально)

### Шаг 5: Тестирование API

```bash
# Проверка доступа к API
curl -H "X-Shopify-Access-Token: YOUR_ACCESS_TOKEN" \
     "https://YOUR_STORE.myshopify.com/admin/api/2024-01/products.json?limit=1"
```

Если получили JSON с товарами → ✅ API работает!

### Шаг 6: Синхронизация с .env

```bash
# Синхронизируйте ключи из Bitwarden в .env
make sync-env
```

## ✅ Чеклист

После настройки проверьте:
- [ ] Аккаунт создан и план выбран
- [ ] API приложение создано с нужными scopes
- [ ] Admin Access Token сохранен
- [ ] API доступ протестирован
- [ ] Данные сохранены в Bitwarden
- [ ] Ключи синхронизированы с .env

Полный чеклист: [CHECKLIST_SHOPIFY.md](CHECKLIST_SHOPIFY.md)

## 🔗 Следующие шаги

1. Заполните чеклист: `docs/CHECKLIST_SHOPIFY.md`
2. Задокументируйте тему и приложения в `KB_TECH_DOCS.md`
3. Настройте n8n workflows
4. Переходите к настройке других платформ:
   - [SETUP_EBAY.md](SETUP_EBAY.md)
   - [SETUP_AUTODS.md](SETUP_AUTODS.md)

## ⚠️ Важные напоминания

1. **Admin Access Token показывается только один раз!** Скопируйте его немедленно.
2. **Никогда не коммитьте токены в Git** - они должны быть только в Bitwarden и .env
3. **Проверьте .gitignore** - убедитесь, что `.env` файлы игнорируются

## 📚 Дополнительная документация

- [SETUP_SHOPIFY.md](SETUP_SHOPIFY.md) - Подробная инструкция
- [SECRETS_MANAGEMENT.md](SECRETS_MANAGEMENT.md) - Управление секретами
- [CHECKLIST_SHOPIFY.md](CHECKLIST_SHOPIFY.md) - Полный чеклист
