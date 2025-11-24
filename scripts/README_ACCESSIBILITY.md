# Инструмент проверки доступности

## Быстрый старт

1. Установите зависимости:
```bash
npm install
```

2. Запустите проверку:
```bash
npm run accessibility-check <URL>
```

## Примеры использования

### Проверка локального сайта
```bash
npm run accessibility-check http://localhost:3000
```

### Проверка с сохранением результатов
```bash
npm run accessibility-check https://example.com --output results.json
```

### Проверка нескольких страниц
```bash
npm run accessibility-check https://example.com/page1
npm run accessibility-check https://example.com/page2
npm run accessibility-check https://example.com/page3
```

## Что проверяется

✅ **Контрастность цветов** - WCAG AA стандарт (4.5:1 для текста)  
✅ **Семантический HTML** - правильное использование HTML5 тегов  
✅ **ARIA-метки** - корректность использования ARIA атрибутов  
✅ **Навигация с клавиатуры** - доступность через Tab и клавиатуру  
✅ **Атрибуты alt** - наличие и корректность alt у изображений  

## Требования

- Node.js 18+
- Puppeteer (устанавливается автоматически через npm install)

## Дополнительная информация

См. [docs/ACCESSIBILITY_CHECK.md](../docs/ACCESSIBILITY_CHECK.md) для полной документации.

