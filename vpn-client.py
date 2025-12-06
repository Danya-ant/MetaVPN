#!/usr/bin/env python3
"""
WireGuard VPN Client - Кроссплатформенный клиент для подключения к VPN
Работает на Windows, Linux, macOS
"""

import os
import sys
import subprocess
import platform
import json
from pathlib import Path
from datetime import datetime
import time

class VPNClient:
    def __init__(self):
        self.system = platform.system()
        self.config_dir = self._get_config_dir()
        self.config_dir.mkdir(parents=True, exist_ok=True)
        
    def _get_config_dir(self):
        """Получить директорию для конфигов в зависимости от ОС"""
        if self.system == "Windows":
            return Path(os.getenv("APPDATA")) / "WireGuard" / "configs"
        elif self.system == "Darwin":  # macOS
            return Path.home() / ".config" / "wireguard"
        else:  # Linux
            return Path.home() / ".config" / "wireguard"
    
    def is_wireguard_installed(self):
        """Проверить установлен ли WireGuard"""
        if self.system == "Windows":
            result = subprocess.run(
                ["powershell", "-Command", "Get-Command wg-quick"],
                capture_output=True
            )
            return result.returncode == 0
        else:
            result = subprocess.run(
                ["which", "wg-quick"],
                capture_output=True
            )
            return result.returncode == 0
    
    def install_wireguard_prompt(self):
        """Предложить установку WireGuard"""
        print("\n" + "="*60)
        print("⚠️  WireGuard не установлен!")
        print("="*60)
        
        if self.system == "Windows":
            print("""
Скачайте WireGuard для Windows:
👉 https://www.wireguard.com/install/

После установки перезагрузитесь и запустите этот скрипт снова.
            """)
        elif self.system == "Darwin":
            print("""
Установите WireGuard для macOS:
👉 https://www.wireguard.com/install/

Или через Homebrew:
  brew install wireguard-tools
  brew install --cask wireguard
            """)
        else:  # Linux
            print(f"""
Установите WireGuard для {self.system}:

Ubuntu/Debian:
  sudo apt-get install wireguard wireguard-tools

Fedora:
  sudo dnf install wireguard-tools

Arch:
  sudo pacman -S wireguard-tools
            """)
        
        input("\nНажмите Enter после установки...")
        return False
    
    def create_client_config(self, name, server_ip, server_port=51820, 
                            client_ip="10.0.0.2", server_public_key=""):
        """Создать конфигурацию клиента"""
        print(f"\n[*] Создание конфигурации клиента '{name}'...")
        
        # Генерируем ключи клиента
        try:
            if self.system == "Windows":
                private_key = subprocess.check_output(
                    ["powershell", "-Command", "wg genkey"],
                    text=True
                ).strip()
            else:
                private_key = subprocess.check_output(
                    ["wg", "genkey"],
                    text=True
                ).strip()
            
            print(f"[+] Приватный ключ клиента сгенерирован")
        except subprocess.CalledProcessError:
            print("[-] Ошибка при генерировании ключа")
            return False
        
        # Создаем конфигурацию
        config_content = f"""# WireGuard Client Configuration
# Клиент: {name}
# Создано: {datetime.now().isoformat()}

[Interface]
# Локальный IP адрес клиента
Address = {client_ip}/32
# Ваш приватный ключ
PrivateKey = {private_key}
# DNS серверы (опционально)
DNS = 8.8.8.8, 8.8.4.4, 1.1.1.1

[Peer]
# Публичный ключ сервера
PublicKey = {server_public_key if server_public_key else "ВСТАВЬТЕ_СЮДА_ПУБЛИЧНЫЙ_КЛЮЧ_СЕРВЕРА"}
# Адрес сервера
Endpoint = {server_ip}:{server_port}
# Какой трафик пропускать через VPN
AllowedIPs = 10.0.0.0/24
# Проверка соединения каждые 25 секунд
PersistentKeepalive = 25
"""
        
        config_file = self.config_dir / f"{name}.conf"
        config_file.write_text(config_content)
        
        if self.system != "Windows":
            config_file.chmod(0o600)
        
        print(f"[+] Конфигурация сохранена: {config_file}")
        print(f"\n⚠️  ВАЖНО: Отредактируйте конфигурацию и вставьте:")
        print(f"   - PublicKey сервера")
        print(f"   - Endpoint (IP:port) вашего сервера")
        
        return True
    
    def list_configs(self):
        """Список всех сохраненных конфигураций"""
        configs = list(self.config_dir.glob("*.conf"))
        
        if not configs:
            print("\n[-] Конфигурации не найдены")
            return []
        
        print(f"\n[+] Найдено {len(configs)} конфигураций:")
        for i, cfg in enumerate(configs, 1):
            print(f"  {i}. {cfg.stem}")
        
        return configs
    
    def connect(self, config_name):
        """Подключиться к VPN"""
        config_file = self.config_dir / f"{config_name}.conf"
        
        if not config_file.exists():
            print(f"[-] Конфигурация '{config_name}' не найдена")
            return False
        
        print(f"\n[*] Подключение к VPN '{config_name}'...")
        
        try:
            if self.system == "Windows":
                # На Windows используем wg-quick
                result = subprocess.run(
                    ["powershell", "-Command", f"wg-quick up {config_file}"],
                    capture_output=True,
                    text=True
                )
            else:
                # На Linux/macOS
                result = subprocess.run(
                    ["sudo", "wg-quick", "up", str(config_file)],
                    capture_output=True,
                    text=True
                )
            
            if result.returncode == 0:
                print(f"[+] ✅ Успешно подключено к VPN!")
                self._show_connection_info(config_name)
                return True
            else:
                print(f"[-] ❌ Ошибка подключения:")
                print(result.stderr)
                return False
                
        except Exception as e:
            print(f"[-] Ошибка: {e}")
            return False
    
    def disconnect(self, config_name):
        """Отключиться от VPN"""
        config_file = self.config_dir / f"{config_name}.conf"
        
        print(f"\n[*] Отключение VPN '{config_name}'...")
        
        try:
            if self.system == "Windows":
                result = subprocess.run(
                    ["powershell", "-Command", f"wg-quick down {config_file}"],
                    capture_output=True,
                    text=True
                )
            else:
                result = subprocess.run(
                    ["sudo", "wg-quick", "down", str(config_file)],
                    capture_output=True,
                    text=True
                )
            
            if result.returncode == 0:
                print(f"[+] ✅ Отключено от VPN")
                return True
            else:
                print(f"[-] Ошибка: {result.stderr}")
                return False
                
        except Exception as e:
            print(f"[-] Ошибка: {e}")
            return False
    
    def get_status(self, config_name):
        """Получить статус соединения"""
        try:
            if self.system == "Windows":
                result = subprocess.run(
                    ["powershell", "-Command", "wg show"],
                    capture_output=True,
                    text=True
                )
            else:
                result = subprocess.run(
                    ["sudo", "wg", "show"],
                    capture_output=True,
                    text=True
                )
            
            if result.stdout:
                print("\n[+] Статус WireGuard:")
                print(result.stdout)
            else:
                print("\n[-] VPN не подключен")
                
        except Exception as e:
            print(f"[-] Ошибка: {e}")
    
    def _show_connection_info(self, config_name):
        """Показать информацию о подключении"""
        try:
            if self.system == "Windows":
                result = subprocess.run(
                    ["powershell", "-Command", "ipconfig"],
                    capture_output=True,
                    text=True
                )
                print("\n[+] Активные адапты:")
                # Ищем WireGuard адаптер
                for line in result.stdout.split('\n'):
                    if 'WireGuard' in line or '10.0.0' in line:
                        print(f"  {line}")
            else:
                result = subprocess.run(
                    ["ip", "addr", "show"],
                    capture_output=True,
                    text=True
                )
                print("\n[+] IP адреса:")
                for line in result.stdout.split('\n'):
                    if '10.0.0' in line or 'wg' in line.lower():
                        print(f"  {line.strip()}")
        except:
            pass
    
    def show_config(self, config_name):
        """Показать содержимое конфигурации"""
        config_file = self.config_dir / f"{config_name}.conf"
        
        if not config_file.exists():
            print(f"[-] Конфигурация '{config_name}' не найдена")
            return
        
        print(f"\n[+] Содержимое конфигурации '{config_name}':")
        print("="*60)
        print(config_file.read_text())
        print("="*60)
    
    def edit_config(self, config_name):
        """Открыть конфигурацию в редакторе"""
        config_file = self.config_dir / f"{config_name}.conf"
        
        if not config_file.exists():
            print(f"[-] Конфигурация '{config_name}' не найдена")
            return
        
        try:
            if self.system == "Windows":
                os.startfile(str(config_file))
            elif self.system == "Darwin":
                subprocess.run(["open", str(config_file)])
            else:
                # Попробуем nano, vim или nano
                editor = os.getenv("EDITOR", "nano")
                subprocess.run([editor, str(config_file)])
        except Exception as e:
            print(f"[-] Ошибка открытия редактора: {e}")

def print_menu():
    print("\n" + "="*60)
    print("🔐 WireGuard VPN Client")
    print("="*60)
    print("1. 📝 Создать новую конфигурацию")
    print("2. 📋 Список конфигураций")
    print("3. ✅ Подключиться к VPN")
    print("4. ❌ Отключиться от VPN")
    print("5. 📊 Статус соединения")
    print("6. 🔍 Просмотреть конфигурацию")
    print("7. ✏️  Редактировать конфигурацию")
    print("8. 🚪 Выход")
    print("="*60)

def main():
    client = VPNClient()
    
    print(f"\n🖥️  Операционная система: {client.system}")
    print(f"📁 Директория конфигов: {client.config_dir}")
    
    # Проверка WireGuard
    if not client.is_wireguard_installed():
        if not client.install_wireguard_prompt():
            sys.exit(1)
    
    while True:
        print_menu()
        choice = input("Выберите опцию (1-8): ").strip()
        
        if choice == "1":
            name = input("Введите имя конфигурации: ").strip()
            if not name:
                print("[-] Имя не может быть пустым")
                continue
            
            server_ip = input("Введите IP адрес сервера: ").strip()
            if not server_ip:
                print("[-] IP сервера не может быть пустым")
                continue
            
            port = input("Введите порт сервера (по умолчанию 51820): ").strip() or "51820"
            client_ip = input("Введите IP клиента (по умолчанию 10.0.0.2): ").strip() or "10.0.0.2"
            server_key = input("Введите публичный ключ сервера (опционально): ").strip()
            
            client.create_client_config(name, server_ip, port, client_ip, server_key)
        
        elif choice == "2":
            configs = client.list_configs()
        
        elif choice == "3":
            configs = client.list_configs()
            if configs:
                try:
                    idx = int(input("Выберите номер конфигурации: ")) - 1
                    if 0 <= idx < len(configs):
                        client.connect(configs[idx].stem)
                    else:
                        print("[-] Неверный номер")
                except ValueError:
                    print("[-] Введите число")
        
        elif choice == "4":
            configs = client.list_configs()
            if configs:
                try:
                    idx = int(input("Выберите номер конфигурации для отключения: ")) - 1
                    if 0 <= idx < len(configs):
                        client.disconnect(configs[idx].stem)
                    else:
                        print("[-] Неверный номер")
                except ValueError:
                    print("[-] Введите число")
        
        elif choice == "5":
            client.get_status("")
        
        elif choice == "6":
            configs = client.list_configs()
            if configs:
                try:
                    idx = int(input("Выберите номер конфигурации: ")) - 1
                    if 0 <= idx < len(configs):
                        client.show_config(configs[idx].stem)
                    else:
                        print("[-] Неверный номер")
                except ValueError:
                    print("[-] Введите число")
        
        elif choice == "7":
            configs = client.list_configs()
            if configs:
                try:
                    idx = int(input("Выберите номер конфигурации: ")) - 1
                    if 0 <= idx < len(configs):
                        client.edit_config(configs[idx].stem)
                    else:
                        print("[-] Неверный номер")
                except ValueError:
                    print("[-] Введите число")
        
        elif choice == "8":
            print("\n👋 До свидания!")
            break
        
        else:
            print("[-] Неверная опция")

if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\n\n⚠️  Программа прервана пользователем")
        sys.exit(0)
    except Exception as e:
        print(f"\n[-] Неожиданная ошибка: {e}")
        sys.exit(1)
