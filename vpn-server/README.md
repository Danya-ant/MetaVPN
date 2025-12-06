# WireGuard VPN Server на Python

Простой и безопасный VPN сервер на Python для быстрого развертывания на Debian/Ubuntu.

## Возможности

- ✅ Простая установка на Debian/Ubuntu
- ✅ Генерация ключей WireGuard
- ✅ Управление клиентами через Python скрипт
- ✅ Автоматическая конфигурация iptables
- ✅ Systemd интеграция
- ✅ UFW firewall поддержка

## Требования

- Debian 10+ / Ubuntu 20.04+
- Python 3.7+
- Права администратора (sudo)
- Открытый UDP порт (по умолчанию 51820)

## Быстрая установка

### 1. На вашем локальном компьютере

```bash
# Клонируем или скачиваем проект
git clone <ваш-репозиторий> wireguard-vpn
cd wireguard-vpn
```

### 2. На Debian сервере

#### Способ 1: Автоматическая установка

```bash
# Загрузите файлы на сервер (по SCP или Git)
scp -r wireguard-vpn/ root@YOUR_SERVER:/opt/

# Подключитесь к серверу
ssh root@YOUR_SERVER

# Запустите установщик
cd /opt/wireguard-vpn
sudo bash install_debian.sh
```

#### Способ 2: Ручная установка

```bash
# Обновление системы
sudo apt-get update
sudo apt-get upgrade -y

# Установка WireGuard
sudo apt-get install -y wireguard wireguard-tools linux-headers-$(uname -r)

# Установка Python
sudo apt-get install -y python3 python3-pip

# Клонирование проекта
cd /opt
sudo git clone <ваш-репозиторий> wireguard-vpn
cd wireguard-vpn
sudo pip3 install -r requirements.txt

# Включение IP forwarding
echo "net.ipv4.ip_forward = 1" | sudo tee -a /etc/sysctl.conf
sudo sysctl -p
```

## Использование

### Создание конфигурации сервера

```bash
sudo python3 vpn_server.py
# Выберите опцию 1 и следуйте инструкциям
```

Это создаст:
- `/etc/wireguard/wg0.conf` - конфигурация сервера
- Приватный и публичный ключи

### Добавление клиента

```bash
sudo python3 vpn_server.py
# Выберите опцию 2, введите имя клиента (например "laptop")
```

Конфигурация клиента сохранится в `/etc/wireguard/clients/laptop.conf`

### Запуск VPN сервера

```bash
# Один раз активировать
sudo wg-quick up wg0

# Проверить статус
sudo wg show

# Отключить
sudo wg-quick down wg0
```

### Автоматический запуск при загрузке

```bash
sudo systemctl enable wg-quick@wg0
sudo systemctl start wg-quick@wg0
```

## Настройка клиентов

### Windows

1. Установите WireGuard для Windows: https://www.wireguard.com/install/
2. Откройте конфигурацию `/etc/wireguard/clients/laptop.conf` с сервера
3. Замените `СЕРВЕР_ПУБЛИЧНЫЙ_КЛЮЧ` на публичный ключ сервера
4. Замените `СЕРВЕР_IP` на IP вашего Debian сервера
5. Импортируйте в WireGuard приложение

### Linux

```bash
# Скопируйте конфигурацию с сервера
scp root@YOUR_SERVER:/etc/wireguard/clients/laptop.conf ~/wireguard/

# Установите WireGuard
sudo apt-get install wireguard wireguard-tools

# Активируйте подключение
sudo wg-quick up ~/wireguard/laptop.conf
```

### macOS / iPhone / Android

1. Установите WireGuard из App Store
2. Отредактируйте конфигурацию и скопируйте на устройство
3. Откройте в приложении WireGuard

## Пример конфигурации сервера

```
[Interface]
Address = 10.0.0.1/24
ListenPort = 51820
PrivateKey = KJ7zV7w5...
PostUp = iptables -A FORWARD -i wg0 -j ACCEPT; iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
PostDown = iptables -D FORWARD -i wg0 -j ACCEPT; iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE

[Peer]
PublicKey = xyz123...
AllowedIPs = 10.0.0.2/32
```

## Проблемы и решения

### WireGuard не запускается

```bash
# Проверьте ядро
sudo uname -r

# Переустановите headers
sudo apt-get install linux-headers-$(uname -r)

# Пересоберите модули
sudo modprobe wireguard
```

### Клиент не может подключиться

1. Проверьте открыт ли порт 51820: `sudo nmap -u -p 51820 YOUR_SERVER`
2. Проверьте firewall: `sudo ufw status`
3. Проверьте IP адреса в конфигурации

### Интернет не работает через VPN

```bash
# Убедитесь что IP forwarding включен
sudo sysctl net.ipv4.ip_forward

# Проверьте iptables правила
sudo iptables -L -t nat
```

## Безопасность

- ✅ Все ключи 256-бит (WireGuard стандарт)
- ✅ Конфигурационные файлы защищены (0600)
- ✅ IP forwarding включен только при необходимости
- ✅ Используется UFW firewall по умолчанию

## Дополнительные команды

```bash
# Просмотр всех подключений
sudo wg show all

# Удаление peer'а
sudo wg set wg0 peer <PUBLIC_KEY> remove

# Просмотр трафика в реальном времени
watch -n 1 'sudo wg show'

# Перезагрузка конфигурации
sudo wg-quick down wg0 && sudo wg-quick up wg0
```

## Лицензия

MIT License

## Поддержка

Для вопросов и проблем откройте Issue на GitHub.
