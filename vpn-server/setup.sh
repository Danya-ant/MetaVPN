#!/bin/bash

# Быстрая установка на локальной машине для тестирования

echo "WireGuard VPN Setup Script"
echo "=========================="

# Проверка Python
if ! command -v python3 &> /dev/null; then
    echo "[-] Python3 не установлен"
    exit 1
fi

# Установка зависимостей
echo "[*] Установка зависимостей Python..."
pip3 install -r requirements.txt

echo "[+] Готово!"
echo ""
echo "Для запуска:"
echo "  python3 vpn_server.py"
echo ""
echo "Для установки на сервер:"
echo "  scp -r . root@YOUR_SERVER:/opt/wireguard-vpn/"
echo "  ssh root@YOUR_SERVER"
echo "  cd /opt/wireguard-vpn"
echo "  sudo bash install_debian.sh"
