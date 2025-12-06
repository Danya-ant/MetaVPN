#!/bin/bash

# ============================================================================
# 📋 ПОЛНОЕ РУКОВОДСТВО ПО НАСТРОЙКЕ VPN
# ============================================================================
# Этот скрипт покажет все необходимые шаги для полной настройки VPN

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║        VPN SETUP - ПОШАГОВОЕ РУКОВОДСТВО                      ║"
echo "║        WireGuard Server + Python Client                       ║"
echo "╚════════════════════════════════════════════════════════════════╝"

# Определяем ОС
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    OS="Linux"
elif [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macOS"
else
    OS="Unknown"
fi

echo ""
echo "🖥️  Обнаруженная ОС: $OS"
echo ""

# ============================================================================
# ШАГ 1: ПОДГОТОВКА DEBIAN СЕРВЕРА
# ============================================================================

print_step_1() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║ ШАГ 1: НАСТРОЙКА DEBIAN СЕРВЕРА (выполнять на сервере)        ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "1️⃣  Подключитесь к Debian серверу по SSH:"
    echo "    ssh root@YOUR_SERVER_IP"
    echo ""
    echo "2️⃣  Выполните команды (копируйте по одной):"
    echo ""
    echo "    # Обновление системы"
    echo "    apt-get update && apt-get upgrade -y"
    echo ""
    echo "    # Установка WireGuard"
    echo "    apt-get install -y wireguard wireguard-tools linux-headers-\$(uname -r)"
    echo ""
    echo "    # Установка Python"
    echo "    apt-get install -y python3 python3-pip git"
    echo ""
    echo "    # Включение IP forwarding (ВАЖНО!)"
    echo "    echo 'net.ipv4.ip_forward = 1' >> /etc/sysctl.conf"
    echo "    sysctl -p"
    echo ""
    echo "    # Открытие UDP порта 51820 в firewall"
    echo "    apt-get install -y ufw"
    echo "    ufw allow 51820/udp"
    echo "    ufw allow 22/tcp"
    echo "    ufw enable"
    echo ""
    echo "3️⃣  Загрузите проект VPN на сервер (выполните НА ЛОКАЛЬНОЙ МАШИНЕ):"
    echo ""
    echo "    # Скопируйте папку vpn-server на сервер"
    echo "    scp -r /path/to/vpn-server root@YOUR_SERVER_IP:/opt/"
    echo ""
    echo "    # Или клонируйте через Git"
    echo "    ssh root@YOUR_SERVER_IP"
    echo "    cd /opt && git clone YOUR_REPO wireguard-vpn"
    echo ""
}

# ============================================================================
# ШАГ 2: СОЗДАНИЕ КОНФИГУРАЦИИ СЕРВЕРА
# ============================================================================

print_step_2() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║ ШАГ 2: СОЗДАНИЕ КОНФИГУРАЦИИ СЕРВЕРА (на сервере)             ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "1️⃣  Перейдите в директорию проекта на сервере:"
    echo "    cd /opt/wireguard-vpn"
    echo ""
    echo "2️⃣  Запустите Python скрипт сервера:"
    echo "    sudo python3 vpn_server.py"
    echo ""
    echo "3️⃣  Выберите опцию 1 (Создать конфигурацию сервера)"
    echo ""
    echo "4️⃣  Введите параметры:"
    echo "    - Порт: 51820 (нажмите Enter для стандартного)"
    echo "    - IP сервера: 10.0.0.1/24 (нажмите Enter)"
    echo ""
    echo "5️⃣  Скрипт создаст файлы:"
    echo "    ✅ /etc/wireguard/wg0.conf - конфигурация сервера"
    echo "    ✅ Публичный ключ сервера (СОХРАНИТЕ ЕГО!)"
    echo ""
    echo "⚠️  СОХРАНИТЕ публичный ключ сервера - он нужен для клиентов!"
    echo ""
}

# ============================================================================
# ШАГ 3: ДОБАВЛЕНИЕ КЛИЕНТОВ НА СЕРВЕР
# ============================================================================

print_step_3() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║ ШАГ 3: ДОБАВЛЕНИЕ КЛИЕНТОВ (на сервере)                       ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "1️⃣  Все еще в /opt/wireguard-vpn, запустите:"
    echo "    sudo python3 vpn_server.py"
    echo ""
    echo "2️⃣  Выберите опцию 2 (Добавить нового клиента)"
    echo ""
    echo "3️⃣  Введите параметры:"
    echo "    - Имя клиента: laptop (или другое)"
    echo "    - IP клиента: 10.0.0.2 (для первого клиента)"
    echo ""
    echo "4️⃣  Повторите для каждого клиента:"
    echo "    - Имя: phone -> IP: 10.0.0.3"
    echo "    - Имя: tablet -> IP: 10.0.0.4"
    echo ""
    echo "✅ Результат: /etc/wireguard/clients/laptop.conf"
    echo "             /etc/wireguard/clients/phone.conf"
    echo "             и т.д."
    echo ""
}

# ============================================================================
# ШАГ 4: ЗАПУСК VPN СЕРВЕРА
# ============================================================================

print_step_4() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║ ШАГ 4: ЗАПУСК VPN СЕРВЕРА (на сервере)                        ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "1️⃣  Активируйте интерфейс один раз:"
    echo "    sudo wg-quick up wg0"
    echo ""
    echo "2️⃣  Проверьте статус:"
    echo "    sudo wg show"
    echo ""
    echo "3️⃣  Для автозагрузки при перезагрузке:"
    echo "    sudo systemctl enable wg-quick@wg0"
    echo "    sudo systemctl start wg-quick@wg0"
    echo ""
    echo "4️⃣  Проверьте что WireGuard работает:"
    echo "    sudo systemctl status wg-quick@wg0"
    echo ""
    echo "✅ Должны увидеть: active (running)"
    echo ""
}

# ============================================================================
# ШАГ 5: ПОДГОТОВКА КЛИЕНТСКИХ КОНФИГОВ
# ============================================================================

print_step_5() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║ ШАГ 5: ПОДГОТОВКА КЛИЕНТСКИХ КОНФИГУРАЦИЙ (на сервере)        ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "1️⃣  Получите публичный ключ сервера:"
    echo "    sudo cat /etc/wireguard/wg0.conf | grep PrivateKey"
    echo ""
    echo "2️⃣  Вычислите публичный ключ:"
    echo "    echo 'ПРИВАТНЫЙ_КЛЮЧ_ИЗ_ВЫШЕ' | wg pubkey"
    echo ""
    echo "3️⃣  Просмотрите конфигурацию клиента:"
    echo "    cat /etc/wireguard/clients/laptop.conf"
    echo ""
    echo "4️⃣  ОТРЕДАКТИРУЙТЕ конфиг клиента:"
    echo "    sudo nano /etc/wireguard/clients/laptop.conf"
    echo ""
    echo "5️⃣  Найдите строки и замените:"
    echo ""
    echo "    БЫЛО:"
    echo "    [Peer]"
    echo "    PublicKey = СЕРВЕР_ПУБЛИЧНЫЙ_КЛЮЧ"
    echo "    Endpoint = СЕРВЕР_IP:51820"
    echo ""
    echo "    СТАЛО:"
    echo "    [Peer]"
    echo "    PublicKey = abc123xyz... (публичный ключ сервера)"
    echo "    Endpoint = 192.168.1.100:51820 (IP вашего сервера)"
    echo ""
    echo "6️⃣  Скопируйте конфиг на клиентскую машину (по SCP):"
    echo "    scp root@YOUR_SERVER_IP:/etc/wireguard/clients/laptop.conf ."
    echo ""
}

# ============================================================================
# ШАГ 6: НАСТРОЙКА КЛИЕНТА (WINDOWS)
# ============================================================================

print_step_6_windows() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║ ШАГ 6A: НАСТРОЙКА WINDOWS КЛИЕНТА                             ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "1️⃣  Скачайте и установите WireGuard:"
    echo "    👉 https://www.wireguard.com/install/"
    echo ""
    echo "2️⃣  После установки скопируйте laptop.conf в:"
    echo "    C:\\Program Files\\WireGuard\\Data\\Configurations\\"
    echo ""
    echo "3️⃣  Откройте WireGuard приложение"
    echo ""
    echo "4️⃣  Нажмите 'Add Tunnel' -> 'Import tunnel(s) from file'"
    echo ""
    echo "5️⃣  Выберите laptop.conf"
    echo ""
    echo "6️⃣  Нажмите 'Activate' для подключения"
    echo ""
    echo "✅ Готово! Вы подключены к VPN"
    echo ""
    echo "Проверка:"
    echo "  • Откройте https://whatismyipaddress.com"
    echo "  • Должен отобразиться IP вашего сервера"
    echo ""
}

# ============================================================================
# ШАГ 6: НАСТРОЙКА КЛИЕНТА (LINUX)
# ============================================================================

print_step_6_linux() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║ ШАГ 6B: НАСТРОЙКА LINUX КЛИЕНТА                               ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "1️⃣  Установите WireGuard:"
    echo "    sudo apt-get install wireguard wireguard-tools"
    echo ""
    echo "2️⃣  Скопируйте конфиг:"
    echo "    scp root@YOUR_SERVER_IP:/etc/wireguard/clients/laptop.conf ~/"
    echo ""
    echo "3️⃣  Активируйте подключение:"
    echo "    sudo wg-quick up ~/laptop.conf"
    echo ""
    echo "4️⃣  Проверьте статус:"
    echo "    sudo wg show"
    echo ""
    echo "5️⃣  Для отключения:"
    echo "    sudo wg-quick down ~/laptop.conf"
    echo ""
    echo "✅ Готово!"
    echo ""
}

# ============================================================================
# ШАГ 6: НАСТРОЙКА КЛИЕНТА (macOS)
# ============================================================================

print_step_6_macos() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║ ШАГ 6C: НАСТРОЙКА macOS КЛИЕНТА                               ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "1️⃣  Установите WireGuard через App Store или Homebrew:"
    echo "    brew install wireguard-tools"
    echo "    brew install --cask wireguard"
    echo ""
    echo "2️⃣  Скопируйте конфиг:"
    echo "    scp root@YOUR_SERVER_IP:/etc/wireguard/clients/laptop.conf ~/"
    echo ""
    echo "3️⃣  Откройте WireGuard приложение"
    echo ""
    echo "4️⃣  Нажмите '+' -> 'Add Empty Tunnel'"
    echo ""
    echo "5️⃣  Скопируйте содержимое laptop.conf в текстовое поле"
    echo ""
    echo "6️⃣  Нажмите 'Activate'"
    echo ""
    echo "✅ Готово!"
    echo ""
}

# ============================================================================
# ШАГ 6: НАСТРОЙКА КЛИЕНТА (iOS/Android)
# ============================================================================

print_step_6_mobile() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║ ШАГ 6D: НАСТРОЙКА МОБИЛЬНОГО КЛИЕНТА (iOS/Android)            ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "1️⃣  Установите WireGuard из App Store / Play Store"
    echo ""
    echo "2️⃣  На сервере сгенерируйте QR код конфига:"
    echo "    sudo apt-get install -y qrencode"
    echo "    qrencode -t ansiutf8 < /etc/wireguard/clients/phone.conf"
    echo ""
    echo "3️⃣  В WireGuard приложении нажмите '+'"
    echo ""
    echo "4️⃣  Выберите 'Create from QR code'"
    echo ""
    echo "5️⃣  Отсканируйте QR код со своего сервера"
    echo ""
    echo "✅ Готово!"
    echo ""
}

# ============================================================================
# ШАГ 7: ПРОВЕРКА СОЕДИНЕНИЯ
# ============================================================================

print_step_7() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║ ШАГ 7: ПРОВЕРКА СОЕДИНЕНИЯ                                    ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "На сервере:"
    echo "  # Проверьте активные подключения"
    echo "  sudo wg show"
    echo ""
    echo "  # Должны увидеть:"
    echo "  interface: wg0"
    echo "    public key: abc123..."
    echo "    private key: (hidden)"
    echo "    listening port: 51820"
    echo ""
    echo "    peer: xyz456..."
    echo "    endpoint: 192.168.x.x:xxxxx"
    echo "    allowed ips: 10.0.0.2/32"
    echo "    latest handshake: 5 seconds ago"
    echo "    transfer: 1.23 MiB received, 4.56 MiB sent"
    echo ""
    echo "На клиенте (Linux):"
    echo "  # Проверьте IP адрес"
    echo "  ip addr show"
    echo ""
    echo "  # Должны увидеть 10.0.0.2 (или другой в зависимости от конфига)"
    echo ""
    echo "  # Проверьте интернет"
    echo "  curl https://api.ipify.org"
    echo "  # Должен показать IP вашего сервера"
    echo ""
}

# ============================================================================
# ШАГ 8: РЕШЕНИЕ ПРОБЛЕМ
# ============================================================================

print_troubleshooting() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║ ШАГ 8: РЕШЕНИЕ ПРОБЛЕМ                                        ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "❌ Проблема: WireGuard не запускается"
    echo "   ✅ Решение:"
    echo "      sudo dmesg | tail -20  # Проверьте ошибки"
    echo "      sudo modprobe wireguard"
    echo "      sudo apt-get install linux-headers-\$(uname -r)"
    echo ""
    echo "❌ Проблема: Клиент не может подключиться"
    echo "   ✅ Решение:"
    echo "      1. Проверьте открыт ли порт 51820:"
    echo "         sudo nmap -u -p 51820 YOUR_SERVER_IP"
    echo "      2. Проверьте firewall:"
    echo "         sudo ufw status"
    echo "      3. Проверьте конфигурацию клиента (Endpoint правильный?)"
    echo ""
    echo "❌ Проблема: Интернет не работает через VPN"
    echo "   ✅ Решение:"
    echo "      1. Проверьте IP forwarding на сервере:"
    echo "         sudo sysctl net.ipv4.ip_forward"
    echo "         # Должно быть = 1"
    echo "      2. Проверьте iptables правила:"
    echo "         sudo iptables -L -t nat"
    echo "      3. Добавьте NAT правило вручную:"
    echo "         sudo iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE"
    echo "         sudo iptables-save | sudo tee /etc/iptables/rules.v4"
    echo ""
    echo "❌ Проблема: Высокая задержка / медленно"
    echo "   ✅ Решение:"
    echo "      Проверьте пропускную способность:"
    echo "      • Используйте iperf3"
    echo "      • Проверьте нагрузку на сервер: top"
    echo "      • Проверьте качество сети: ping вашего сервера"
    echo ""
}

# ============================================================================
# ГЛАВНОЕ МЕНЮ
# ============================================================================

print_main_menu() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║                   ВЫБЕРИТЕ ШАГ НАСТРОЙКИ                      ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "1️⃣  Шаг 1: Настройка Debian сервера"
    echo "2️⃣  Шаг 2: Создание конфигурации сервера"
    echo "3️⃣  Шаг 3: Добавление клиентов"
    echo "4️⃣  Шаг 4: Запуск VPN сервера"
    echo "5️⃣  Шаг 5: Подготовка клиентских конфигов"
    echo "6️⃣  Шаг 6: Настройка клиента (выберите ОС)"
    echo "7️⃣  Шаг 7: Проверка соединения"
    echo "8️⃣  Шаг 8: Решение проблем"
    echo "9️⃣  Показать весь путь (быстро)"
    echo "0️⃣  Выход"
    echo ""
}

print_full_path() {
    print_step_1
    read -p "Нажмите Enter для продолжения..."
    print_step_2
    read -p "Нажмите Enter для продолжения..."
    print_step_3
    read -p "Нажмите Enter для продолжения..."
    print_step_4
    read -p "Нажмите Enter для продолжения..."
    print_step_5
    read -p "Нажмите Enter для продолжения..."
    print_step_6_windows
    read -p "Нажмите Enter для продолжения..."
    print_step_7
    read -p "Нажмите Enter для продолжения..."
    print_troubleshooting
}

# ============================================================================
# ОСНОВНОЙ ЦИКЛ
# ============================================================================

while true; do
    clear
    print_main_menu
    read -p "Введите номер (0-9): " choice
    
    case $choice in
        1) clear; print_step_1; read -p "Нажмите Enter для возврата в меню..." ;;
        2) clear; print_step_2; read -p "Нажмите Enter для возврата в меню..." ;;
        3) clear; print_step_3; read -p "Нажмите Enter для возврата в меню..." ;;
        4) clear; print_step_4; read -p "Нажмите Enter для возврата в меню..." ;;
        5) clear; print_step_5; read -p "Нажмите Enter для возврата в меню..." ;;
        6)
            clear
            echo "╔════════════════════════════════════════════════════════════════╗"
            echo "║              ВЫБЕРИТЕ ОПЕРАЦИОННУЮ СИСТЕМУ                    ║"
            echo "╚════════════════════════════════════════════════════════════════╝"
            echo "1️⃣  Windows"
            echo "2️⃣  Linux"
            echo "3️⃣  macOS"
            echo "4️⃣  iOS / Android"
            read -p "Введите номер (1-4): " os_choice
            case $os_choice in
                1) clear; print_step_6_windows; read -p "Нажмите Enter..." ;;
                2) clear; print_step_6_linux; read -p "Нажмите Enter..." ;;
                3) clear; print_step_6_macos; read -p "Нажмите Enter..." ;;
                4) clear; print_step_6_mobile; read -p "Нажмите Enter..." ;;
                *) echo "Неверный выбор" ;;
            esac
            ;;
        7) clear; print_step_7; read -p "Нажмите Enter для возврата в меню..." ;;
        8) clear; print_troubleshooting; read -p "Нажмите Enter для возврата в меню..." ;;
        9) print_full_path; clear ;;
        0) echo "До свидания!"; break ;;
        *) echo "Неверный выбор. Нажмите Enter..."; read ;;
    esac
done
