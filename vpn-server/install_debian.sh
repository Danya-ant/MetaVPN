#!/bin/bash

# Установка WireGuard VPN на Debian
# Запустить: sudo bash install_debian.sh

echo "=========================================="
echo "WireGuard VPN Installer для Debian"
echo "=========================================="

# Проверка прав администратора
if [[ $EUID -ne 0 ]]; then
   echo "[-] Этот скрипт должен быть запущен от root"
   exit 1
fi

# Обновление системы
echo "[*] Обновление системы..."
apt-get update
apt-get upgrade -y

# Установка WireGuard
echo "[*] Установка WireGuard..."
apt-get install -y wireguard wireguard-tools linux-headers-$(uname -r)

# Установка Python и зависимостей
echo "[*] Установка Python и pip..."
apt-get install -y python3 python3-pip git

# Создание директории для проекта
PROJECT_DIR="/opt/wireguard-vpn"
echo "[*] Создание директории проекта: $PROJECT_DIR"
mkdir -p $PROJECT_DIR
cd $PROJECT_DIR

# Копирование скриптов (если запускаем из той же директории)
if [ -f "vpn_server.py" ]; then
    echo "[+] vpn_server.py найден"
else
    echo "[-] Скопируйте vpn_server.py в $PROJECT_DIR"
    exit 1
fi

# Установка Python зависимостей
echo "[*] Установка Python зависимостей..."
pip3 install -r requirements.txt 2>/dev/null || echo "[*] requirements.txt не найден"

# Создание systemd сервиса (опционально)
echo "[*] Создание systemd сервиса..."
cat > /etc/systemd/system/wireguard-vpn.service << 'EOF'
[Unit]
Description=WireGuard VPN Service
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/opt/wireguard-vpn
ExecStart=/usr/sbin/wg-quick up wg0
ExecStop=/usr/sbin/wg-quick down wg0
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

# Включение IPv4 forwarding
echo "[*] Включение IPv4 forwarding..."
echo "net.ipv4.ip_forward = 1" >> /etc/sysctl.conf
sysctl -p

# Установка firewall правил (если UFW включен)
if command -v ufw &> /dev/null; then
    echo "[*] Настройка UFW firewall..."
    ufw allow 51820/udp
    ufw allow 22/tcp
    echo "[+] Порты открыты в firewall"
fi

echo ""
echo "=========================================="
echo "[+] Установка завершена!"
echo "=========================================="
echo ""
echo "Следующие шаги:"
echo "1. Отредактируйте /etc/wireguard/wg0.conf вручную или используйте:"
echo "   sudo python3 /opt/wireguard-vpn/vpn_server.py"
echo ""
echo "2. Активируйте интерфейс:"
echo "   sudo wg-quick up wg0"
echo ""
echo "3. Для автозагрузки:"
echo "   sudo systemctl enable wireguard-vpn"
echo "   sudo systemctl start wireguard-vpn"
echo ""
echo "4. Проверьте статус:"
echo "   sudo wg show"
echo ""
