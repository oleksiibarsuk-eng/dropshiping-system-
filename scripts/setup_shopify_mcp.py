#!/usr/bin/env python3
import json, time, subprocess
from pathlib import Path

def save_credentials(store_url, api_key, access_token, store_id=None):
    tmp_dir = Path(__file__).parent.parent / "tmp"
    tmp_dir.mkdir(exist_ok=True)
    credentials = {"store_url": store_url, "admin_api_key": api_key, "admin_access_token": access_token, "store_id": store_id, "created_at": time.strftime("%Y-%m-%d %H:%M:%S")}
    with open(tmp_dir / "shopify_credentials.json", 'w') as f:
        json.dump(credentials, f, indent=2)
    print(f"✅ Данные сохранены")

def main():
    print("\n🚀 Автоматизация Shopify через MCP Chrome\n")
    email = input("Email: ").strip()
    password = input("Пароль: ").strip()
    store_name = input("Название магазина: ").strip()
    
    subprocess.run(["open", "-a", "Google Chrome", "https://www.shopify.com/signup"])
    print("✅ Chrome открыт")
    print("\nИспользуйте MCP browser tools для автоматизации:")
    print("1. browser_navigate('https://www.shopify.com/signup')")
    print("2. Заполните форму через browser_type")
    print("3. Создайте API приложение")
    print("4. Извлеките токены")
    
    input("\nНажмите Enter когда получите токены...")
    store_url = input("Store URL: ").strip()
    api_key = input("API Key: ").strip()
    access_token = input("Access Token: ").strip()
    save_credentials(store_url, api_key, access_token)

if __name__ == "__main__":
    main()
