#!/usr/bin/env python3
"""Автоматизированная настройка Shopify через Chrome с Selenium"""
import time, json, sys
from pathlib import Path
try:
    from selenium import webdriver
    from selenium.webdriver.common.by import By
    from selenium.webdriver.support.ui import WebDriverWait
    from selenium.webdriver.support import expected_conditions as EC
    from selenium.webdriver.chrome.service import Service
    from selenium.webdriver.chrome.options import Options
    from webdriver_manager.chrome import ChromeDriverManager
except ImportError:
    print("Установка зависимостей...")
    import subprocess
    subprocess.check_call([sys.executable, "-m", "pip", "install", "selenium", "webdriver-manager", "--quiet"])
    from selenium import webdriver
    from selenium.webdriver.common.by import By
    from selenium.webdriver.support.ui import WebDriverWait
    from selenium.webdriver.support import expected_conditions as EC
    from selenium.webdriver.chrome.service import Service
    from selenium.webdriver.chrome.options import Options
    from webdriver_manager.chrome import ChromeDriverManager

def save_credentials(store_url, api_key, access_token, store_id=None):
    tmp_dir = Path(__file__).parent.parent / "tmp"
    tmp_dir.mkdir(exist_ok=True)
    credentials = {"store_url": store_url, "admin_api_key": api_key, "admin_access_token": access_token, "store_id": store_id, "created_at": time.strftime("%Y-%m-%d %H:%M:%S")}
    with open(tmp_dir / "shopify_credentials.json", 'w') as f:
        json.dump(credentials, f, indent=2)
    print(f"✅ Данные сохранены в: {tmp_dir / 'shopify_credentials.json'}")

def main():
    print("\n🚀 Автоматизированная настройка Shopify через Chrome\n")
    email = input("Email: ").strip()
    password = input("Пароль: ").strip()
    store_name = input("Название магазина: ").strip()
    
    chrome_options = Options()
    chrome_options.add_argument("--start-maximized")
    service = Service(ChromeDriverManager().install())
    driver = webdriver.Chrome(service=service, options=chrome_options)
    
    try:
        print("\n▶ Открываем страницу регистрации...")
        driver.get("https://www.shopify.com/signup")
        time.sleep(3)
        print("✅ Страница открыта")
        print("\n⚠️ Пожалуйста, заполните форму регистрации в браузере")
        print("После регистрации и создания API приложения:")
        print("1. Settings → Apps → Develop apps → Create app")
        print("2. Название: 'Dropshipping System Integration'")
        print("3. API credentials → настройте scopes")
        print("4. Install app → скопируйте токены")
        input("\nНажмите Enter когда все будет готово...")
        
        store_url = input("Store URL (например: mystore.myshopify.com): ").strip()
        api_key = input("Admin API Key: ").strip()
        access_token = input("Admin Access Token: ").strip()
        store_id = input("Store ID (опционально): ").strip() or None
        
        save_credentials(store_url, api_key, access_token, store_id)
        print("\n✅ Настройка завершена!")
        input("Нажмите Enter чтобы закрыть браузер...")
    finally:
        driver.quit()

if __name__ == "__main__":
    main()
