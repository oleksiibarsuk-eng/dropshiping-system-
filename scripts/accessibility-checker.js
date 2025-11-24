#!/usr/bin/env node

/**
 * Accessibility Checker
 * Проверяет веб-страницы на доступность:
 * - Контрастность цветов
 * - Семантический HTML
 * - ARIA-метки
 * - Навигацию с клавиатуры
 * - Отсутствующие атрибуты alt
 */

const puppeteer = require('puppeteer');
const { program } = require('commander');

// ANSI цвета для вывода
const colors = {
  reset: '\x1b[0m',
  red: '\x1b[31m',
  green: '\x1b[32m',
  yellow: '\x1b[33m',
  blue: '\x1b[34m',
  cyan: '\x1b[36m',
};

function log(message, color = 'reset') {
  console.log(`${colors[color]}${message}${colors.reset}`);
}

function logSection(title) {
  console.log('\n' + '='.repeat(60));
  log(title, 'cyan');
  console.log('='.repeat(60));
}

function logError(message) {
  log(`❌ ${message}`, 'red');
}

function logWarning(message) {
  log(`⚠️  ${message}`, 'yellow');
}

function logSuccess(message) {
  log(`✅ ${message}`, 'green');
}

function logInfo(message) {
  log(`ℹ️  ${message}`, 'blue');
}

// Проверка контрастности цветов
async function checkColorContrast(page) {
  logSection('Проверка контрастности цветов');
  
  const contrastIssues = await page.evaluate(() => {
    const issues = [];
    const elements = document.querySelectorAll('*');
    
    elements.forEach((el) => {
      const style = window.getComputedStyle(el);
      const bgColor = style.backgroundColor;
      const color = style.color;
      const fontSize = parseFloat(style.fontSize);
      const fontWeight = style.fontWeight;
      
      // Пропускаем прозрачные элементы
      if (bgColor === 'rgba(0, 0, 0, 0)' || color === 'rgba(0, 0, 0, 0)') {
        return;
      }
      
      // Функция для конвертации RGB в относительную яркость
      function getLuminance(rgb) {
        const [r, g, b] = rgb.match(/\d+/g).map(Number);
        const [rs, gs, bs] = [r, g, b].map(val => {
          val = val / 255;
          return val <= 0.03928 ? val / 12.92 : Math.pow((val + 0.055) / 1.055, 2.4);
        });
        return 0.2126 * rs + 0.7152 * gs + 0.0722 * bs;
      }
      
      // Функция для вычисления контраста
      function getContrast(color1, color2) {
        const lum1 = getLuminance(color1);
        const lum2 = getLuminance(color2);
        const lighter = Math.max(lum1, lum2);
        const darker = Math.min(lum1, lum2);
        return (lighter + 0.05) / (darker + 0.05);
      }
      
      try {
        const contrast = getContrast(bgColor, color);
        const isLargeText = fontSize >= 18 || (fontSize >= 14 && parseInt(fontWeight) >= 700);
        const minContrast = isLargeText ? 3 : 4.5;
        
        if (contrast < minContrast) {
          issues.push({
            element: el.tagName.toLowerCase(),
            selector: el.className || el.id || 'no-class-id',
            contrast: contrast.toFixed(2),
            required: minContrast,
            text: el.textContent?.substring(0, 50) || '',
          });
        }
      } catch (e) {
        // Игнорируем ошибки парсинга цветов
      }
    });
    
    return issues;
  });
  
  if (contrastIssues.length === 0) {
    logSuccess('Все элементы имеют достаточную контрастность');
  } else {
    logError(`Найдено ${contrastIssues.length} проблем с контрастностью:`);
    contrastIssues.slice(0, 10).forEach((issue) => {
      logWarning(
        `<${issue.element}> (${issue.selector}): контраст ${issue.contrast}:1 (требуется ${issue.required}:1)`
      );
      if (issue.text) {
        logInfo(`  Текст: "${issue.text}..."`);
      }
    });
    if (contrastIssues.length > 10) {
      logInfo(`... и еще ${contrastIssues.length - 10} проблем`);
    }
  }
  
  return contrastIssues;
}

// Проверка семантического HTML
async function checkSemanticHTML(page) {
  logSection('Проверка семантического HTML');
  
  const semanticIssues = await page.evaluate(() => {
    const issues = [];
    
    // Проверка использования div вместо семантических тегов
    const divs = document.querySelectorAll('div');
    divs.forEach((div) => {
      const role = div.getAttribute('role');
      const className = div.className.toLowerCase();
      
      // Проверяем, используется ли div для семантических целей без role
      if (!role && (
        className.includes('header') ||
        className.includes('nav') ||
        className.includes('main') ||
        className.includes('article') ||
        className.includes('section') ||
        className.includes('aside') ||
        className.includes('footer')
      )) {
        issues.push({
          type: 'div-usage',
          element: 'div',
          className: div.className || 'no-class',
          suggestion: className.includes('header') ? 'header' :
                     className.includes('nav') ? 'nav' :
                     className.includes('main') ? 'main' :
                     className.includes('article') ? 'article' :
                     className.includes('section') ? 'section' :
                     className.includes('aside') ? 'aside' :
                     className.includes('footer') ? 'footer' : 'semantic-tag',
        });
      }
    });
    
    // Проверка заголовков
    const headings = document.querySelectorAll('h1, h2, h3, h4, h5, h6');
    if (headings.length === 0) {
      issues.push({
        type: 'no-headings',
        message: 'На странице отсутствуют заголовки',
      });
    }
    
    // Проверка структуры заголовков
    let previousLevel = 0;
    headings.forEach((heading) => {
      const level = parseInt(heading.tagName.charAt(1));
      if (level > previousLevel + 1) {
        issues.push({
          type: 'heading-skip',
          element: heading.tagName,
          text: heading.textContent?.substring(0, 50) || '',
          message: `Пропущен уровень заголовка (был h${previousLevel}, стал h${level})`,
        });
      }
      previousLevel = level;
    });
    
    // Проверка использования button vs a
    const links = document.querySelectorAll('a[href="#"], a[href="javascript:void(0)"]');
    links.forEach((link) => {
      if (link.onclick || link.getAttribute('onclick')) {
        issues.push({
          type: 'link-as-button',
          element: 'a',
          text: link.textContent?.substring(0, 50) || '',
          suggestion: 'Используйте <button> вместо <a> для действий',
        });
      }
    });
    
    return issues;
  });
  
  if (semanticIssues.length === 0) {
    logSuccess('Семантический HTML корректен');
  } else {
    logError(`Найдено ${semanticIssues.length} проблем с семантикой:`);
    semanticIssues.forEach((issue) => {
      if (issue.type === 'div-usage') {
        logWarning(`<div> с классом "${issue.className}" должен быть <${issue.suggestion}>`);
      } else if (issue.type === 'no-headings') {
        logError(issue.message);
      } else if (issue.type === 'heading-skip') {
        logWarning(`<${issue.element}> "${issue.text}...": ${issue.message}`);
      } else if (issue.type === 'link-as-button') {
        logWarning(`<a> "${issue.text}...": ${issue.suggestion}`);
      }
    });
  }
  
  return semanticIssues;
}

// Проверка ARIA-меток
async function checkARIA(page) {
  logSection('Проверка ARIA-меток');
  
  const ariaIssues = await page.evaluate(() => {
    const issues = [];
    
    // Проверка кнопок без текста
    const buttons = document.querySelectorAll('button, [role="button"]');
    buttons.forEach((button) => {
      const text = button.textContent?.trim();
      const ariaLabel = button.getAttribute('aria-label');
      const ariaLabelledBy = button.getAttribute('aria-labelledby');
      const title = button.getAttribute('title');
      
      if (!text && !ariaLabel && !ariaLabelledBy && !title) {
        issues.push({
          type: 'button-no-label',
          element: 'button',
          suggestion: 'Добавьте aria-label или видимый текст',
        });
      }
    });
    
    // Проверка изображений без alt
    const images = document.querySelectorAll('img');
    images.forEach((img) => {
      const alt = img.getAttribute('alt');
      if (alt === null) {
        issues.push({
          type: 'image-no-alt',
          element: 'img',
          src: img.src || 'unknown',
          suggestion: 'Добавьте атрибут alt',
        });
      }
    });
    
    // Проверка форм без labels
    const inputs = document.querySelectorAll('input, textarea, select');
    inputs.forEach((input) => {
      const id = input.id;
      const ariaLabel = input.getAttribute('aria-label');
      const ariaLabelledBy = input.getAttribute('aria-labelledby');
      const placeholder = input.getAttribute('placeholder');
      
      // Проверяем наличие label различными способами
      let label = input.closest('label');
      
      // Если нет вложенного label, но есть id, ищем label с атрибутом for
      if (!label && id) {
        label = document.querySelector(`label[for="${id}"]`);
      }
      
      // Если нет label и нет других способов идентификации - это проблема
      if (!label && !ariaLabel && !ariaLabelledBy && !placeholder) {
        issues.push({
          type: 'input-no-label',
          element: input.tagName.toLowerCase(),
          inputType: input.type || 'text',
          suggestion: 'Добавьте <label>, aria-label или aria-labelledby',
        });
      }
    });
    
    // Проверка интерактивных элементов без ролей
    const interactiveElements = document.querySelectorAll('[onclick], [role]');
    interactiveElements.forEach((el) => {
      if (el.hasAttribute('onclick') && !el.getAttribute('role') && 
          !['button', 'a', 'input', 'select', 'textarea'].includes(el.tagName.toLowerCase())) {
        issues.push({
          type: 'interactive-no-role',
          element: el.tagName.toLowerCase(),
          suggestion: 'Добавьте role="button" для интерактивных элементов',
        });
      }
    });
    
    return issues;
  });
  
  if (ariaIssues.length === 0) {
    logSuccess('Все ARIA-метки корректны');
  } else {
    logError(`Найдено ${ariaIssues.length} проблем с ARIA:`);
    ariaIssues.forEach((issue) => {
      if (issue.type === 'button-no-label') {
        logWarning(`<${issue.element}> без метки: ${issue.suggestion}`);
      } else if (issue.type === 'image-no-alt') {
        logWarning(`<img> без alt (src: ${issue.src}): ${issue.suggestion}`);
      } else if (issue.type === 'input-no-label') {
        logWarning(`<${issue.element} type="${issue.inputType}"> без метки: ${issue.suggestion}`);
      } else if (issue.type === 'interactive-no-role') {
        logWarning(`<${issue.element}> интерактивный без role: ${issue.suggestion}`);
      }
    });
  }
  
  return ariaIssues;
}

// Проверка навигации с клавиатуры
async function checkKeyboardNavigation(page) {
  logSection('Проверка навигации с клавиатуры');
  
  const keyboardIssues = await page.evaluate(() => {
    const issues = [];
    
    // Проверка фокусируемых элементов
    const focusableSelectors = [
      'a[href]',
      'button:not([disabled])',
      'input:not([disabled])',
      'select:not([disabled])',
      'textarea:not([disabled])',
      '[tabindex]:not([tabindex="-1"])',
      '[role="button"]:not([tabindex="-1"])',
      '[role="link"]:not([tabindex="-1"])',
    ];
    
    const focusableElements = document.querySelectorAll(focusableSelectors.join(', '));
    
    focusableElements.forEach((el) => {
      const tabIndex = el.getAttribute('tabindex');
      const computedStyle = window.getComputedStyle(el);
      
      // Проверка видимости
      if (computedStyle.display === 'none' || 
          computedStyle.visibility === 'hidden' ||
          computedStyle.opacity === '0') {
        if (tabIndex !== '-1') {
          issues.push({
            type: 'hidden-focusable',
            element: el.tagName.toLowerCase(),
            suggestion: 'Установите tabindex="-1" для скрытых элементов',
          });
        }
      }
      
      // Проверка outline для фокуса
      if (computedStyle.outline === 'none' || computedStyle.outline === '0px') {
        const hasFocusVisible = el.classList.contains('focus-visible') ||
                               computedStyle.boxShadow !== 'none';
        if (!hasFocusVisible) {
          issues.push({
            type: 'no-focus-indicator',
            element: el.tagName.toLowerCase(),
            suggestion: 'Добавьте видимый индикатор фокуса (outline или box-shadow)',
          });
        }
      }
    });
    
    // Проверка tabindex > 0
    const positiveTabIndex = document.querySelectorAll('[tabindex]:not([tabindex="0"]):not([tabindex="-1"])');
    positiveTabIndex.forEach((el) => {
      const tabIndex = parseInt(el.getAttribute('tabindex'));
      if (tabIndex > 0) {
        issues.push({
          type: 'positive-tabindex',
          element: el.tagName.toLowerCase(),
          tabindex: tabIndex,
          suggestion: 'Избегайте tabindex > 0, используйте естественный порядок',
        });
      }
    });
    
    // Проверка ловушек фокуса
    const modals = document.querySelectorAll('[role="dialog"], [role="alertdialog"]');
    modals.forEach((modal) => {
      const focusableInModal = modal.querySelectorAll(focusableSelectors.join(', '));
      if (focusableInModal.length === 0) {
        issues.push({
          type: 'modal-no-focusable',
          element: 'modal',
          suggestion: 'Модальные окна должны содержать фокусируемые элементы',
        });
      }
    });
    
    return issues;
  });
  
  if (keyboardIssues.length === 0) {
    logSuccess('Навигация с клавиатуры работает корректно');
  } else {
    logError(`Найдено ${keyboardIssues.length} проблем с навигацией:`);
    keyboardIssues.forEach((issue) => {
      if (issue.type === 'hidden-focusable') {
        logWarning(`<${issue.element}> скрыт, но фокусируем: ${issue.suggestion}`);
      } else if (issue.type === 'no-focus-indicator') {
        logWarning(`<${issue.element}> без индикатора фокуса: ${issue.suggestion}`);
      } else if (issue.type === 'positive-tabindex') {
        logWarning(`<${issue.element}> с tabindex="${issue.tabindex}": ${issue.suggestion}`);
      } else if (issue.type === 'modal-no-focusable') {
        logWarning(`Модальное окно: ${issue.suggestion}`);
      }
    });
  }
  
  return keyboardIssues;
}

// Проверка атрибутов alt
async function checkAltAttributes(page) {
  logSection('Проверка атрибутов alt');
  
  const altIssues = await page.evaluate(() => {
    const issues = [];
    
    const images = document.querySelectorAll('img');
    images.forEach((img) => {
      const alt = img.getAttribute('alt');
      const role = img.getAttribute('role');
      const ariaHidden = img.getAttribute('aria-hidden');
      
      // Декоративные изображения должны иметь alt="" или aria-hidden="true"
      const isDecorative = img.getAttribute('data-decorative') === 'true' ||
                          img.classList.contains('decorative') ||
                          role === 'presentation';
      
      if (isDecorative) {
        if (alt !== '' && !ariaHidden) {
          issues.push({
            type: 'decorative-with-alt',
            src: img.src || 'unknown',
            alt: alt,
            suggestion: 'Декоративные изображения должны иметь alt="" или aria-hidden="true"',
          });
        }
      } else {
        // Информативные изображения должны иметь осмысленный alt
        if (alt === null) {
          issues.push({
            type: 'missing-alt',
            src: img.src || 'unknown',
            suggestion: 'Добавьте атрибут alt с описанием изображения',
          });
        } else if (alt === '') {
          issues.push({
            type: 'empty-alt',
            src: img.src || 'unknown',
            suggestion: 'Если изображение информативное, добавьте описание в alt',
          });
        } else if (alt.length > 125) {
          issues.push({
            type: 'alt-too-long',
            src: img.src || 'unknown',
            alt: alt.substring(0, 50) + '...',
            suggestion: 'Атрибут alt слишком длинный (рекомендуется до 125 символов)',
          });
        }
      }
    });
    
    // Проверка input[type="image"]
    const imageInputs = document.querySelectorAll('input[type="image"]');
    imageInputs.forEach((input) => {
      const alt = input.getAttribute('alt');
      if (!alt) {
        issues.push({
          type: 'input-image-no-alt',
          suggestion: 'input[type="image"] должен иметь атрибут alt',
        });
      }
    });
    
    return issues;
  });
  
  if (altIssues.length === 0) {
    logSuccess('Все изображения имеют корректные атрибуты alt');
  } else {
    logError(`Найдено ${altIssues.length} проблем с атрибутами alt:`);
    altIssues.forEach((issue) => {
      if (issue.type === 'missing-alt') {
        logError(`<img> без alt (src: ${issue.src}): ${issue.suggestion}`);
      } else if (issue.type === 'empty-alt') {
        logWarning(`<img> с пустым alt (src: ${issue.src}): ${issue.suggestion}`);
      } else if (issue.type === 'alt-too-long') {
        logWarning(`<img> с длинным alt "${issue.alt}" (src: ${issue.src}): ${issue.suggestion}`);
      } else if (issue.type === 'decorative-with-alt') {
        logWarning(`Декоративное <img> с alt="${issue.alt}" (src: ${issue.src}): ${issue.suggestion}`);
      } else if (issue.type === 'input-image-no-alt') {
        logError(`input[type="image"] без alt: ${issue.suggestion}`);
      }
    });
  }
  
  return altIssues;
}

// Главная функция
async function checkAccessibility(url, options = {}) {
  const browser = await puppeteer.launch({
    headless: options.headless !== false,
    args: ['--no-sandbox', '--disable-setuid-sandbox'],
  });
  
  try {
    const page = await browser.newPage();
    
    logSection(`Проверка доступности: ${url}`);
    logInfo('Загрузка страницы...');
    
    await page.goto(url, {
      waitUntil: 'networkidle2',
      timeout: 30000,
    });
    
    logSuccess('Страница загружена');
    
    const results = {
      url,
      timestamp: new Date().toISOString(),
      contrast: [],
      semantic: [],
      aria: [],
      keyboard: [],
      alt: [],
    };
    
    // Выполняем все проверки
    results.contrast = await checkColorContrast(page);
    results.semantic = await checkSemanticHTML(page);
    results.aria = await checkARIA(page);
    results.keyboard = await checkKeyboardNavigation(page);
    results.alt = await checkAltAttributes(page);
    
    // Итоговая статистика
    logSection('Итоговая статистика');
    const totalIssues = 
      results.contrast.length +
      results.semantic.length +
      results.aria.length +
      results.keyboard.length +
      results.alt.length;
    
    if (totalIssues === 0) {
      logSuccess('Отлично! Проблем с доступностью не обнаружено');
    } else {
      logError(`Всего найдено проблем: ${totalIssues}`);
      logInfo(`  - Контрастность: ${results.contrast.length}`);
      logInfo(`  - Семантика: ${results.semantic.length}`);
      logInfo(`  - ARIA: ${results.aria.length}`);
      logInfo(`  - Клавиатура: ${results.keyboard.length}`);
      logInfo(`  - Alt атрибуты: ${results.alt.length}`);
    }
    
    // Сохраняем результаты в JSON, если указан путь
    if (options.output) {
      const fs = require('fs');
      fs.writeFileSync(options.output, JSON.stringify(results, null, 2));
      logSuccess(`Результаты сохранены в ${options.output}`);
    }
    
    return results;
  } finally {
    await browser.close();
  }
}

// CLI интерфейс
program
  .name('accessibility-checker')
  .description('Проверка доступности веб-страниц')
  .version('1.0.0')
  .argument('<url>', 'URL страницы для проверки')
  .option('-o, --output <file>', 'Сохранить результаты в JSON файл')
  .option('--headless', 'Запустить браузер в headless режиме (по умолчанию)', true)
  .action(async (url, options) => {
    try {
      await checkAccessibility(url, options);
      process.exit(0);
    } catch (error) {
      logError(`Ошибка: ${error.message}`);
      process.exit(1);
    }
  });

program.parse();

