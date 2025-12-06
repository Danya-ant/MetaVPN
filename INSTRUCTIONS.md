# 📋 ПОЛНАЯ ИНСТРУКЦИЯ ПО НАСТРОЙКЕ VPN

Этот документ содержит все шаги для полной настройки WireGuard VPN сервера и клиентов.

## 🎯 Общий процесс

```
СЕРВЕР (Debian)           КЛИЕНТ (Windows/Linux/macOS)
    ↓                              ↓
1. Установка ПО          1. Установка WireGuard
2. Создание конфига      2. Создание конфига
3. Добавление клиентов   3. Импорт конфига
4. Запуск VPN            4. Подключение к VPN
```

---

## 📍 ШАГ 1: ПОДГОТОВКА DEBIAN СЕРВЕРА

### 1.1 Подключитесь к серверу

```bash
ssh root@YOUR_SERVER_IP
# Введите пароль root
```

Замените `YOUR_SERVER_IP` на реальный IP адрес вашего сервера (например `192.168.1.100` или `203.0.113.50`)

### 1.2 Обновите систему

```bash
apt-get update
apt-get upgrade -y
```

### 1.3 Установите WireGuard

```bash
apt-get install -y wireguard wireguard-tools linux-headers-$(uname -r)
```

### 1.4 Установите Python

```bash
apt-get install -y python3 python3-pip git
```

### 1.5 Включите IP Forwarding (ОЧЕНЬ ВАЖНО!)

```bash
echo "net.ipv4.ip_forward = 1" >> /etc/sysctl.conf
sysctl -p
```

Проверка:
```bash
sysctl net.ipv4.ip_forward
# Должно вывести: net.ipv4.ip_forward = 1
```

### 1.6 Откройте firewall

```bash
apt-get install -y ufw

# Открыть SSH (чтобы не потерять доступ!)
ufw allow 22/tcp

# Открыть VPN порт
ufw allow 51820/udp

# Включить firewall
ufw enable
```

Проверка:
```bash
ufw status
# Должны увидеть оба правила
```

### 1.7 Загрузите проект на сервер

**На локальной машине (Windows/Linux/macOS):**

```bash
# Скопируйте папку проекта
scp -r C:\Users\danii\Desktop\вся хуйня\123\vpn-server root@YOUR_SERVER_IP:/opt/

# ИЛИ если используете Git
ssh root@YOUR_SERVER_IP
cd /opt
git clone YOUR_REPO wireguard-vpn
```

---

## 📍 ШАГ 2: СОЗДАНИЕ КОНФИГУРАЦИИ СЕРВЕРА

### 2.1 Перейдите в папку проекта

```bash
ssh root@YOUR_SERVER_IP
cd /opt/vpn-server
# или
cd /opt/wireguard-vpn
```

### 2.2 Запустите Python скрипт

```bash
sudo python3 vpn_server.py
```

### 2.3 Выберите опцию 1

```
1. Создать конфигурацию сервера
```

### 2.4 Введите параметры

```
Введите порт (по умолчанию 51820): 
[Нажмите Enter]

Введите IP сервера (по умолчанию 10.0.0.1/24):
[Нажмите Enter]
```

### 2.5 Сохраните публичный ключ!

Скрипт выведет что-то вроде:

```
[+] Конфигурация сервера создана: /etc/wireguard/wg0.conf
[+] Публичный ключ сервера: abc123XYZ...ВАЖНО_СОХРАНИТЬ...
```

**📌 СКОПИРУЙТЕ И СОХРАНИТЕ этот публичный ключ - он будет нужен для всех клиентов!**

---

## 📍 ШАГ 3: ДОБАВЛЕНИЕ КЛИЕНТОВ НА СЕРВЕР

### 3.1 Запустите скрипт заново

```bash
sudo python3 vpn_server.py
```

### 3.2 Выберите опцию 2

```
2. Добавить нового клиента
```

### 3.3 Добавьте первого клиента

```
Введите имя клиента: laptop
Введите IP клиента (по умолчанию 10.0.0.2): 
[Нажмите Enter]
```

Результат:
```
[+] Конфигурация клиента создана: /etc/wireguard/clients/laptop.conf
[+] Публичный ключ клиента: xyz456...
```

### 3.4 Повторите для остальных клиентов

```bash
sudo python3 vpn_server.py
# Опция 2
# Имя: phone, IP: 10.0.0.3
# Имя: tablet, IP: 10.0.0.4
# И так далее...
```

---

## 📍 ШАГ 4: ЗАПУСК VPN СЕРВЕРА

### 4.1 Активируйте WireGuard интерфейс

```bash
sudo wg-quick up wg0
```

Должно вывести что-то вроде:
```
[#] ip link add wg0 type wireguard
[#] ip address add 10.0.0.1/24 dev wg0
[#] ip link set wg0 up
[#] ufw allow in on wg0
```

### 4.2 Проверьте статус

```bash
sudo wg show
```

Должно вывести:
```
interface: wg0
  public key: abc123...
  private key: (hidden)
  listening port: 51820
```

### 4.3 Включите автозагрузку (ВАЖНО!)

Чтобы VPN запускался после перезагрузки сервера:

```bash
sudo systemctl enable wg-quick@wg0
sudo systemctl start wg-quick@wg0
```

Проверка:
```bash
sudo systemctl status wg-quick@wg0
# Должно быть: active (running)
```

---

## 📍 ШАГ 5: ПОДГОТОВКА КЛИЕНТСКИХ КОНФИГОВ

### 5.1 Получите публичный ключ сервера

```bash
sudo cat /etc/wireguard/wg0.conf | grep PrivateKey
```

Выведет:
```
PrivateKey = iJa2...ХХХ...
```

### 5.2 Преобразуйте приватный ключ в публичный

```bash
# Скопируйте приватный ключ и выполните:
echo "iJa2...ХХХ..." | wg pubkey
```

Выведет публичный ключ (используйте его).

### 5.3 Отредактируйте конфиг каждого клиента

```bash
sudo nano /etc/wireguard/clients/laptop.conf
```

Найдите секцию `[Peer]` и замените:

```
[Peer]
PublicKey = СЕРВЕР_ПУБЛИЧНЫЙ_КЛЮЧ        ← ЗАМЕНИТЬ
Endpoint = СЕРВЕР_IP:51820               ← ЗАМЕНИТЬ
```

На:

```
[Peer]
PublicKey = abc123XYZ...                  ← Вставьте публичный ключ сервера
Endpoint = 203.0.113.50:51820             ← Вставьте IP сервера
```

Нажмите `Ctrl+O`, `Enter`, `Ctrl+X` для сохранения в nano.

### 5.4 Скопируйте конфиги на клиентские машины

**На локальной машине (Windows/Linux/macOS):**

```bash
# Скопируйте с сервера на локальную машину
scp root@YOUR_SERVER_IP:/etc/wireguard/clients/laptop.conf ./

# Или для Windows (в PowerShell)
scp -r root@YOUR_SERVER_IP:/etc/wireguard/clients C:\vpn-configs\
```

---

## 📍 ШАГ 6: НАСТРОЙКА КЛИЕНТА

### 6A: Windows

1. **Скачайте WireGuard:**
   - Перейдите на https://www.wireguard.com/install/
   - Скачайте и установите для Windows
   - Перезагрузитесь

2. **Скопируйте конфигурацию:**
   ```
   C:\Program Files\WireGuard\Data\Configurations\laptop.conf
   ```

3. **Откройте WireGuard приложение**

4. **Импортируйте туннель:**
   - Нажмите "Add Tunnel" 
   - "Import tunnel(s) from file"
   - Выберите `laptop.conf`

5. **Подключитесь:**
   - Выберите "laptop"
   - Нажмите "Activate"

6. **Проверка:**
   - Откройте https://whatismyipaddress.com
   - Должен показать IP вашего сервера (а не вашего провайдера)

### 6B: Linux

1. **Установите WireGuard:**
   ```bash
   sudo apt-get install wireguard wireguard-tools
   ```

2. **Скопируйте конфиг:**
   ```bash
   scp root@YOUR_SERVER_IP:/etc/wireguard/clients/laptop.conf ~/
   ```

3. **Подключитесь:**
   ```bash
   sudo wg-quick up ~/laptop.conf
   ```

4. **Проверка:**
   ```bash
   sudo wg show
   curl https://api.ipify.org
   # Должен показать IP сервера
   ```

5. **Отключение:**
   ```bash
   sudo wg-quick down ~/laptop.conf
   ```

### 6C: macOS

1. **Установите WireGuard:**
   ```bash
   brew install wireguard-tools
   brew install --cask wireguard
   ```

2. **Скопируйте конфиг:**
   ```bash
   scp root@YOUR_SERVER_IP:/etc/wireguard/clients/laptop.conf ~/
   ```

3. **Откройте WireGuard приложение**

4. **Добавьте туннель:**
   - Нажмите "+"
   - "Import one or more tunnels"
   - Выберите `laptop.conf`

5. **Подключитесь:**
   - Кликните на "laptop"
   - Нажмите "Activate"

### 6D: iOS/Android

1. **Установите WireGuard:**
   - App Store (iOS)
   - Play Store (Android)

2. **Сгенерируйте QR код на сервере:**
   ```bash
   sudo apt-get install -y qrencode
   sudo qrencode -t ansiutf8 < /etc/wireguard/clients/phone.conf
   ```

3. **В приложении WireGuard:**
   - Нажмите "+"
   - "Create from QR code"
   - Отсканируйте код

4. **Подключитесь:**
   - Включите переключатель

---

## 📍 ШАГ 7: ПРОВЕРКА СОЕДИНЕНИЯ

### На сервере:

```bash
# Посмотрите активные подключения
sudo wg show

# Должны увидеть все подключенные клиенты:
interface: wg0
  public key: abc123...
  private key: (hidden)
  listening port: 51820

peer: laptop_public_key
  endpoint: 192.168.1.50:51234
  allowed ips: 10.0.0.2/32
  latest handshake: 2 seconds ago
  transfer: 1.23 MiB received, 4.56 MiB sent

peer: phone_public_key
  endpoint: 203.0.113.100:45678
  allowed ips: 10.0.0.3/32
  latest handshake: 5 seconds ago
  transfer: 0.50 MiB received, 1.20 MiB sent
```

### На клиенте:

```bash
# Linux: Проверьте IP адрес
ip addr show | grep 10.0.0

# Проверьте интернет через VPN
curl https://api.ipify.org
# Должно показать IP вашего сервера!

# Проверьте скорость (если установлен iperf3)
iperf3 -c 10.0.0.1
```

---

## 🚨 РЕШЕНИЕ ПРОБЛЕМ

### ❌ Проблема: WireGuard не запускается

```bash
# Проверьте ошибки
sudo dmesg | tail -20

# Попробуйте переустановить
sudo apt-get install linux-headers-$(uname -r)
sudo modprobe wireguard
```

### ❌ Проблема: Клиент не может подключиться

```bash
# 1. Проверьте открыт ли порт
sudo nmap -u -p 51820 YOUR_SERVER_IP

# 2. Проверьте firewall
sudo ufw status

# 3. Проверьте конфигурацию клиента
cat /etc/wireguard/clients/laptop.conf
# Убедитесь что Endpoint правильный
```

### ❌ Проблема: Интернет не работает через VPN

```bash
# 1. Проверьте IP forwarding
sudo sysctl net.ipv4.ip_forward
# Должно быть = 1

# 2. Проверьте iptables
sudo iptables -L -t nat

# 3. Добавьте NAT вручную
sudo iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
sudo iptables-save | sudo tee /etc/iptables/rules.v4
```

### ❌ Проблема: Высокая задержка

```bash
# Проверьте пинг до сервера
ping 10.0.0.1

# Проверьте нагрузку на сервер
top

# Проверьте качество сети
mtr YOUR_SERVER_IP
```

---

## 🔒 БЕЗОПАСНОСТЬ

- ✅ Все ключи шифруются (256-бит)
- ✅ Конфиги защищены (0600 permissions)
- ✅ IP forwarding только для VPN трафика
- ✅ UFW firewall блокирует остальное

---

## 📞 КОМАНДЫ ДЛЯ АДМИНИСТРАТОРА

```bash
# Просмотр всех туннелей
sudo wg show all

# Просмотр в реальном времени
watch -n 1 'sudo wg show'

# Удалить peer (клиент)
sudo wg set wg0 peer <CLIENT_PUBLIC_KEY> remove

# Перезагрузить конфигурацию
sudo wg-quick down wg0 && sudo wg-quick up wg0

# Остановить VPN
sudo wg-quick down wg0

# Проверить логи
sudo journalctl -u wg-quick@wg0 -f
```

---

## 🎉 ВСЕ ГОТОВО!

Если вы все сделали правильно:
- ✅ Сервер запущен и слушает порт 51820
- ✅ Клиенты подключены и получили IP адреса 10.0.0.x
- ✅ Весь трафик шифруется
- ✅ VPN работает 24/7

**Поздравляем с успешной настройкой VPN! 🎉**
