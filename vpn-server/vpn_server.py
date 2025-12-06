#!/usr/bin/env python3
"""
Простой VPN сервер на Python с использованием WireGuard
"""

import os
import sys
import subprocess
import json
import socket
from pathlib import Path
from datetime import datetime
import ipaddress

class WireGuardVPN:
    def __init__(self, config_dir="/etc/wireguard", server_name="wg0"):
        self.config_dir = Path(config_dir)
        self.server_name = server_name
        self.config_file = self.config_dir / f"{server_name}.conf"
        self.clients_dir = self.config_dir / "clients"
        self.clients_dir.mkdir(parents=True, exist_ok=True)
        
    def generate_keypair(self):
        """Генерирует публичный и приватный ключи WireGuard"""
        try:
            private_key = subprocess.check_output(
                ["wg", "genkey"],
                text=True
            ).strip()
            
            public_key = subprocess.check_output(
                ["bash", "-c", f"echo {private_key} | wg pubkey"],
                text=True
            ).strip()
            
            return private_key, public_key
        except subprocess.CalledProcessError as e:
            print(f"Ошибка при генерировании ключей: {e}")
            sys.exit(1)
    
    def create_server_config(self, listen_port=51820, server_ip="10.0.0.1/24"):
        """Создает конфигурацию сервера WireGuard"""
        print(f"[*] Создание конфигурации сервера на {listen_port} порту...")
        
        private_key, public_key = self.generate_keypair()
        
        config_content = f"""# WireGuard Server Configuration
# Автоматически создано {datetime.now().isoformat()}

[Interface]
Address = {server_ip}
ListenPort = {listen_port}
PrivateKey = {private_key}

# Включить IP forward (раскомментировать если требуется)
# PostUp = iptables -A FORWARD -i %i -j ACCEPT; iptables -A FORWARD -o %i -j ACCEPT; iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
# PostDown = iptables -D FORWARD -i %i -j ACCEPT; iptables -D FORWARD -o %i -j ACCEPT; iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE

"""
        
        self.config_file.write_text(config_content)
        self.config_file.chmod(0o600)
        
        print(f"[+] Конфигурация сервера создана: {self.config_file}")
        print(f"[+] Публичный ключ сервера: {public_key}")
        
        return public_key
    
    def add_client(self, client_name, client_ip="10.0.0.2"):
        """Добавляет нового клиента к VPN"""
        print(f"[*] Добавление клиента {client_name}...")
        
        # Генерируем ключи клиента
        client_private_key, client_public_key = self.generate_keypair()
        
        # Создаем конфигурацию клиента
        client_config = f"""# WireGuard Client Configuration для {client_name}
# Создано {datetime.now().isoformat()}

[Interface]
Address = {client_ip}/24
PrivateKey = {client_private_key}
DNS = 8.8.8.8, 8.8.4.4

[Peer]
PublicKey = СЕРВЕР_ПУБЛИЧНЫЙ_КЛЮЧ
Endpoint = СЕРВЕР_IP:51820
AllowedIPs = 10.0.0.0/24
PersistentKeepalive = 25
"""
        
        client_file = self.clients_dir / f"{client_name}.conf"
        client_file.write_text(client_config)
        client_file.chmod(0o600)
        
        print(f"[+] Конфигурация клиента создана: {client_file}")
        
        # Добавляем Peer в конфигурацию сервера
        peer_config = f"\n# Peer для {client_name}\n[Peer]\nPublicKey = {client_public_key}\nAllowedIPs = {client_ip}/32\n"
        
        with open(self.config_file, "a") as f:
            f.write(peer_config)
        
        print(f"[+] Клиент {client_name} добавлен. Публичный ключ: {client_public_key}")
        
        return client_private_key, client_public_key
    
    def show_status(self):
        """Показывает статус WireGuard"""
        try:
            output = subprocess.check_output(
                ["wg", "show", self.server_name],
                text=True
            )
            print("[+] Статус WireGuard:")
            print(output)
        except subprocess.CalledProcessError:
            print("[-] WireGuard интерфейс не активен")
    
    def get_config_content(self):
        """Выводит содержимое конфигурации"""
        if self.config_file.exists():
            return self.config_file.read_text()
        return None

def print_menu():
    print("\n" + "="*50)
    print("WireGuard VPN Manager")
    print("="*50)
    print("1. Создать конфигурацию сервера")
    print("2. Добавить нового клиента")
    print("3. Показать статус")
    print("4. Показать конфигурацию сервера")
    print("5. Выход")
    print("="*50)

def main():
    if os.geteuid() != 0:
        print("[-] Этот скрипт требует прав администратора (sudo)")
        sys.exit(1)
    
    vpn = WireGuardVPN()
    
    while True:
        print_menu()
        choice = input("Выберите опцию (1-5): ").strip()
        
        if choice == "1":
            port = input("Введите порт (по умолчанию 51820): ").strip() or "51820"
            server_ip = input("Введите IP сервера (по умолчанию 10.0.0.1/24): ").strip() or "10.0.0.1/24"
            vpn.create_server_config(int(port), server_ip)
            
        elif choice == "2":
            client_name = input("Введите имя клиента: ").strip()
            if not client_name:
                print("[-] Имя клиента не может быть пустым")
                continue
            
            client_ip = input("Введите IP клиента (по умолчанию 10.0.0.2): ").strip() or "10.0.0.2"
            vpn.add_client(client_name, client_ip)
            
        elif choice == "3":
            vpn.show_status()
            
        elif choice == "4":
            config = vpn.get_config_content()
            if config:
                print("\n[+] Содержимое конфигурации:")
                print(config)
            else:
                print("[-] Конфигурация не найдена")
                
        elif choice == "5":
            print("До свидания!")
            break
        else:
            print("[-] Неверная опция")

if __name__ == "__main__":
    main()
