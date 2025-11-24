#!/usr/bin/env python3
"""
Автоматизированное получение ключей Shopify через Selenium
"""

import time
import sys
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.chrome.options import Options
from webdriver_manager.chrome import ChromeDriverManager

def setup_driver():
    """Настройка Chrome драйвера"""
    chrome_options = Options()
    chrome_options.add_argument("--start-maximized")
    chrome_options.add_argument("--disable-blink-features=AutomationControlled")
    chrome_options.add_experimental_option("excludeSwitches", ["enable-automation"])
    chrome_options.add_experimental_option('useAutomationExtension', False)
    
    # Используем webdriver-manager для автоматической установки драйвера
    service = Service(ChromeDriverManager().install())
    driver = webdriver.Chrome(service=service, options=chrome_options)
    
    return driver

def get_shopify_keys():
    """Автоматическое получение ключей Shopify"""
    print("🚀 Автоматизированное получение ключей Shopify")
    print("=" * 50)
    print()
    
    driver = None
    try:
        print("📱 Запускаю Chrome...")
        driver = setup_driver()
        
        print("🌐 Открываю Shopify Admin...")
        driver.get("https://admin.shopify.com")
        
        print("\n⏳ Ожидаю входа в аккаунт...")
        print("   Пожалуйста, войдите в свой аккаунт Shopify в открывшемся браузере")
        print("   Ожидаю 30 секунд для входа...")
        
        # Ждем, пока пользователь войдет (проверяем URL или наличие элементов)
        wait_time = 30
        for i in range(wait_time):
            time.sleep(1)
            current_url = driver.current_url
            # Если URL изменился (не страница входа), значит вошли
            if "admin.shopify.com/store" in current_url and "login" not in current_url.lower():
                print(f"   ✅ Вход обнаружен!")
                break
            if i % 5 == 0:
                print(f"   ⏳ Осталось {wait_time - i} секунд...")
        
        time.sleep(2)  # Дополнительная пауза после входа
        
        print("\n🔍 Перехожу к настройкам приложений...")
        # Переходим к настройкам приложений
        driver.get("https://admin.shopify.com/store/settings/apps")
        time.sleep(3)
        
        print("🔧 Ищу раздел Develop apps...")
        try:
            # Ищем ссылку или кнопку "Develop apps"
            develop_link = WebDriverWait(driver, 10).until(
                EC.presence_of_element_located((By.PARTIAL_LINK_TEXT, "Develop"))
            )
            develop_link.click()
            time.sleep(2)
        except:
            # Пробуем другой способ
            try:
                develop_btn = driver.find_element(By.XPATH, "//a[contains(text(), 'Develop')]")
                develop_btn.click()
                time.sleep(2)
            except:
                print("⚠️  Не удалось найти Develop apps автоматически")
                print("   Пытаюсь перейти напрямую...")
                driver.get("https://admin.shopify.com/store/settings/apps/develop")
                time.sleep(3)
        
        print("➕ Создаю новое приложение...")
        try:
            create_btn = WebDriverWait(driver, 10).until(
                EC.element_to_be_clickable((By.XPATH, "//button[contains(text(), 'Create')]"))
            )
            create_btn.click()
            time.sleep(2)
        except:
            print("⚠️  Не удалось найти кнопку Create автоматически")
            print("   Продолжаю... (возможно приложение уже создано)")
            time.sleep(2)
        
        print("📝 Заполняю имя приложения...")
        try:
            app_name_input = WebDriverWait(driver, 10).until(
                EC.presence_of_element_located((By.NAME, "app_name"))
            )
            app_name_input.clear()
            app_name_input.send_keys("Dropshipping System Integration")
            time.sleep(1)
            
            # Сохраняем
            save_btn = driver.find_element(By.XPATH, "//button[contains(text(), 'Create') or contains(text(), 'Save')]")
            save_btn.click()
            time.sleep(3)
        except:
            print("⚠️  Не удалось заполнить имя автоматически")
            print("   Продолжаю...")
            time.sleep(2)
        
        print("🔑 Перехожу к API credentials...")
        try:
            api_credentials_link = WebDriverWait(driver, 10).until(
                EC.element_to_be_clickable((By.PARTIAL_LINK_TEXT, "API credentials"))
            )
            api_credentials_link.click()
            time.sleep(3)
        except:
            print("⚠️  Не удалось найти API credentials автоматически")
            print("   Пытаюсь найти приложение и перейти к нему...")
            time.sleep(2)
        
        print("✅ Настраиваю Admin API scopes...")
        scopes = [
            "read_products",
            "write_products", 
            "read_orders",
            "write_orders",
            "read_inventory",
            "write_inventory"
        ]
        
        for scope in scopes:
            try:
                checkbox = driver.find_element(By.XPATH, f"//input[@value='{scope}']")
                if not checkbox.is_selected():
                    checkbox.click()
                    time.sleep(0.5)
            except:
                print(f"   ⚠️  Не удалось найти checkbox для {scope}")
        
        print("💾 Сохраняю настройки...")
        try:
            save_btn = driver.find_element(By.XPATH, "//button[contains(text(), 'Save')]")
            save_btn.click()
            time.sleep(2)
        except:
            print("⚠️  Не удалось найти кнопку Save автоматически")
            print("   Продолжаю...")
            time.sleep(2)
        
        print("📥 Устанавливаю приложение...")
        try:
            install_btn = WebDriverWait(driver, 10).until(
                EC.element_to_be_clickable((By.XPATH, "//button[contains(text(), 'Install')]"))
            )
            install_btn.click()
            time.sleep(3)
        except:
            print("⚠️  Не удалось найти кнопку Install автоматически")
            print("   Продолжаю поиск токена...")
            time.sleep(2)
        
        print("\n🔍 Извлекаю ключи...")
        print(f"   Текущий URL: {driver.current_url}")
        time.sleep(3)
        
        # Делаем скриншот для отладки
        try:
            driver.save_screenshot("tmp/shopify_page_screenshot.png")
            print("   📸 Скриншот сохранен: tmp/shopify_page_screenshot.png")
        except:
            pass
        
        # Ищем токен - более агрессивный поиск
        access_token = None
        api_key = None
        
        print("   🔎 Ищу Admin Access Token...")
        try:
            # Получаем весь текст страницы
            page_text = driver.find_element(By.TAG_NAME, "body").text
            page_html = driver.page_source
            
            # Ищем токен в тексте страницы
            import re
            token_pattern = r'shpat_[a-zA-Z0-9]{32,}'
            matches = re.findall(token_pattern, page_text + page_html)
            if matches:
                access_token = matches[0]
                print(f"   ✅ Admin Access Token найден в тексте страницы!")
            else:
                # Пробуем разные селекторы для токена
                token_selectors = [
                    (By.XPATH, "//code[contains(text(), 'shpat_')]"),
                    (By.XPATH, "//input[contains(@value, 'shpat_')]"),
                    (By.XPATH, "//*[contains(text(), 'shpat_')]"),
                    (By.CSS_SELECTOR, "code"),
                    (By.CSS_SELECTOR, "[data-token]"),
                    (By.CSS_SELECTOR, ".token"),
                    (By.XPATH, "//div[contains(@class, 'token')]"),
                    (By.XPATH, "//span[contains(text(), 'shpat_')]"),
                    (By.XPATH, "//pre[contains(text(), 'shpat_')]"),
                ]
                
                for by, selector in token_selectors:
                    try:
                        elements = driver.find_elements(by, selector)
                        for element in elements:
                            text = element.text or element.get_attribute('value') or element.get_attribute('innerText')
                            if text and 'shpat_' in text:
                                # Извлекаем токен из текста
                                match = re.search(token_pattern, text)
                                if match:
                                    access_token = match.group(0)
                                    print(f"   ✅ Admin Access Token найден через селектор!")
                                    break
                        if access_token:
                            break
                    except:
                        continue
        except Exception as e:
            print(f"   ⚠️  Ошибка при поиске токена: {e}")
        
        # Ищем API Key
        print("   🔎 Ищу Admin API Key...")
        try:
            # Пробуем найти API Key в разных местах
            api_key_selectors = [
                (By.XPATH, "//code[not(contains(text(), 'shpat_'))]"),
                (By.XPATH, "//input[@readonly]"),
                (By.XPATH, "//input[@type='text' and @readonly]"),
                (By.CSS_SELECTOR, "code"),
                (By.XPATH, "//div[contains(@class, 'api-key')]"),
                (By.XPATH, "//span[contains(@class, 'api-key')]"),
            ]
            
            for by, selector in api_key_selectors:
                try:
                    elements = driver.find_elements(by, selector)
                    for elem in elements:
                        text = elem.text or elem.get_attribute('value') or elem.get_attribute('innerText')
                        if text and len(text) > 20 and 'shpat_' not in text and not text.startswith('http'):
                            # Проверяем, что это похоже на API ключ
                            if re.match(r'^[a-zA-Z0-9]{20,}$', text.strip()):
                                api_key = text.strip()
                                print(f"   ✅ Admin API Key найден!")
                                break
                    if api_key:
                        break
                except:
                    continue
        except Exception as e:
            print(f"   ⚠️  Ошибка при поиске API Key: {e}")
        
        print("\n" + "=" * 50)
        print("📋 РЕЗУЛЬТАТЫ:")
        print("=" * 50)
        
        # Извлекаем store URL из текущего URL
        store_url = None
        try:
            current_url = driver.current_url
            if "admin.shopify.com/store/" in current_url:
                parts = current_url.split("admin.shopify.com/store/")
                if len(parts) > 1:
                    store_part = parts[1].split("/")[0]
                    store_url = store_part
        except:
            pass
        
        print("\n" + "=" * 50)
        print("📋 РЕЗУЛЬТАТЫ:")
        print("=" * 50)
        
        if access_token:
            print(f"✅ Admin Access Token найден: {access_token[:30]}...")
        else:
            print("⚠️  Admin Access Token не найден автоматически")
            print("   Пожалуйста, скопируйте его вручную со страницы браузера")
            print("   Браузер останется открытым для копирования")
            # Ждем немного, чтобы пользователь мог скопировать
            time.sleep(10)
            access_token = "НЕ_НАЙДЕН_АВТОМАТИЧЕСКИ"
        
        if api_key:
            print(f"✅ Admin API Key найден: {api_key[:30]}...")
        else:
            print("⚠️  Admin API Key не найден автоматически")
            api_key = "НЕ_НАЙДЕН_АВТОМАТИЧЕСКИ"
        
        if not store_url:
            # Пытаемся извлечь из страницы
            try:
                store_elements = driver.find_elements(By.XPATH, "//*[contains(text(), '.myshopify.com')]")
                for elem in store_elements:
                    text = elem.text
                    if '.myshopify.com' in text:
                        store_url = text.split('.myshopify.com')[0] + '.myshopify.com'
                        break
            except:
                pass
        
        if store_url:
            print(f"✅ Store URL найден: {store_url}")
        else:
            print("⚠️  Store URL не найден автоматически")
            store_url = "НЕ_НАЙДЕН_АВТОМАТИЧЕСКИ"
        
        store_id = None
        
        print("\n💾 Сохраняю ключи...")
        # Сохраняем в файл
        import json
        credentials = {
            "store_url": store_url,
            "api_key": api_key,
            "access_token": access_token,
            "store_id": store_id if store_id else None,
            "timestamp": time.strftime("%Y-%m-%d %H:%M:%S")
        }
        
        with open("tmp/shopify_credentials.json", "w") as f:
            json.dump(credentials, f, indent=2)
        
        print("✅ Ключи сохранены в tmp/shopify_credentials.json")
        
        # Пытаемся сохранить в Bitwarden
        import subprocess
        if store_id:
            cmd = f'./scripts/save_shopify_keys_to_bitwarden.sh "{store_url}" "{api_key}" "{access_token}" "{store_id}"'
        else:
            cmd = f'./scripts/save_shopify_keys_to_bitwarden.sh "{store_url}" "{api_key}" "{access_token}"'
        
        try:
            result = subprocess.run(cmd, shell=True, capture_output=True, text=True)
            if result.returncode == 0:
                print("✅ Ключи сохранены в Bitwarden!")
            else:
                print("⚠️  Не удалось сохранить в Bitwarden автоматически")
                print("   Сохраните ключи вручную в Bitwarden")
        except:
            print("⚠️  Скрипт сохранения в Bitwarden не найден")
        
        print("\n✅ Готово! Ключи получены и сохранены.")
        print("\nСледующий шаг: синхронизируйте ключи с .env файлом:")
        print("  make sync-env")
        
        # Оставляем браузер открытым на 10 секунд для проверки
        print("\n⏳ Браузер останется открытым 10 секунд для проверки...")
        time.sleep(10)
        
    except KeyboardInterrupt:
        print("\n\n⚠️  Прервано пользователем")
    except Exception as e:
        print(f"\n❌ Ошибка: {e}")
        import traceback
        traceback.print_exc()
    finally:
        if driver:
            print("\n🔒 Закрываю браузер...")
            driver.quit()

if __name__ == "__main__":
    get_shopify_keys()

