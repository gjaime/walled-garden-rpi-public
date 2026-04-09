#!/bin/bash
# Walled Garden RPi — Master Setup Script
# Basado en Hand-off v1.3

set -e

echo "🚀 Iniciando configuración de Walled Garden RPi..."

# --- VALIDACIÓN INICIAL ---
echo "🔍 Validando conexión WAN (eth0)..."
if ! nmcli device status | grep -q "eth0.*connected"; then
    echo "❌ ERROR: eth0 no está conectado. El proyecto requiere internet por cable para funcionar y probarse."
    exit 1
fi

# --- FASE A: RED ---
echo "📡 Configurando Hotspot con IP Estática Interna..."
sudo raspi-config nonint do_wifi_country MX
# Configurar NetworkManager para no usar su propio dnsmasq interno
sudo tee /etc/NetworkManager/conf.d/dns.conf > /dev/null << 'EOF'
[main]
dns=none
EOF
sudo systemctl reload NetworkManager

# Eliminar conexion previa si existe para evitar conflictos de configuracion de seguridad
sudo nmcli connection delete Hotspot || true

# Crear Hotspot con IP estatica fija para garantizar independencia de la WAN
sudo nmcli device wifi hotspot ssid " 🖨️ Wi-Fi - Solo Impresiones" ifname wlan0
sudo nmcli connection modify Hotspot \
    ipv4.method shared \
    ipv4.addresses 10.42.0.1/24 \
    connection.autoconnect yes
sudo nmcli connection modify Hotspot remove 802-11-wireless-security
sudo nmcli connection up Hotspot

# --- FASE B: DNS ---
echo "🔍 Configurando dnsmasq vía NetworkManager..."
# Desinstalar dnsmasq independiente para evitar conflictos de puerto 53
sudo systemctl stop dnsmasq || true
sudo systemctl disable dnsmasq || true
sudo apt remove -y dnsmasq || true

# Configurar NetworkManager para usar dnsmasq como plugin
sudo tee /etc/NetworkManager/conf.d/00-use-dnsmasq.conf > /dev/null << 'EOF'
[main]
dns=dnsmasq
EOF

# Copiar nuestra whitelist a la carpeta que lee el plugin de NetworkManager
sudo mkdir -p /etc/NetworkManager/dnsmasq.d/
sudo cp src/dnsmasq/papeleria-whitelist.conf /etc/NetworkManager/dnsmasq.d/

# Reiniciar servicios
sudo systemctl reload NetworkManager
sudo nmcli connection up Hotspot

# --- FASE C: FIREWALL ---
echo "🛡️ Configurando nftables..."
sudo apt install -y nftables
sudo cp src/nftables/nftables.conf /etc/nftables.conf
echo "net.ipv4.ip_forward=1" | sudo tee /etc/sysctl.d/99-papeleria.conf
sudo sysctl -p /etc/sysctl.d/99-papeleria.conf
sudo systemctl enable nftables
sudo systemctl start nftables

# --- FASE D: AUTOMATIZACIÓN & TELEMETRÍA DE RED ---
echo "🤖 Configurando actualización de IPs y Telemetría..."
sudo apt install -y whois python3-pip bc
pip3 install requests --break-system-packages || pip3 install requests
sudo cp src/scripts/actualizar-ips-meta.sh /usr/local/bin/
sudo chmod +x /usr/local/bin/actualizar-ips-meta.sh
(crontab -l 2>/dev/null; echo "0 3 * * 0 /usr/local/bin/actualizar-ips-meta.sh") | crontab -

sudo cp src/scripts/mac-telemetry.sh /usr/local/bin/
sudo tee /etc/systemd/system/mac-telemetry.service > /dev/null << 'EOF'
[Unit]
Description=Walled Garden MAC Telemetry Monitor
After=NetworkManager.service
[Service]
ExecStart=/usr/local/bin/mac-telemetry.sh
Restart=always
User=root
[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable mac-telemetry.service
sudo systemctl start mac-telemetry.service

# --- FASE H: MONITOR DE SALUD DE RED ---
echo "🩺 Configurando Monitor de Red (Ping & Speedtest ligher)..."
sudo cp src/scripts/network-health.sh /usr/local/bin/
sudo chmod +x /usr/local/bin/network-health.sh
(crontab -l 2>/dev/null; echo "0,30 * * * * /usr/local/bin/network-health.sh") | crontab -


echo "💾 Configurando extracción Zero-Touch a USB y Logrotate..."
sudo cp src/scripts/log-extractor.sh /usr/local/bin/
sudo tee /etc/udev/rules.d/99-usb-extractor.rules > /dev/null << 'EOF'
ACTION=="add", SUBSYSTEM=="block", KERNEL=="sd[a-z][1-9]", RUN+="/usr/bin/systemd-run --unit=usb-log-extractor --no-block /usr/local/bin/log-extractor.sh"
EOF
sudo udevadm control --reload-rules

sudo tee /etc/logrotate.d/walled-garden-telemetry > /dev/null << 'EOF'
/var/log/nginx/telemetry.json.log {
    daily
    missingok
    rotate 365
    dateext
    dateformat -%Y-%m-%d
    notifempty
    create 0644 www-data adm
    postrotate
        [ ! -f /run/nginx.pid ] || kill -USR1 `cat /run/nginx.pid`
    endscript
}
EOF

# --- FASE E: WEB & TELEMETRÍA WEB ---
echo "🌐 Configurando Portal Cautivo y Logs JSON..."
sudo apt install -y nginx
sudo cp src/web/index.html /var/www/html/
sudo mkdir -p /var/www/html/assets
sudo cp src/web/assets/logo.png /var/www/html/assets/

sudo tee /etc/nginx/conf.d/telemetry_format.conf > /dev/null << 'EOF'
log_format json_telemetry escape=json
  '{'
    '\"timestamp\":\"$time_iso8601\",'
    '\"client_ip\":\"$remote_addr\",'
    '\"action\":\"$uri\",'
    '\"device_details\":\"$query_string\",'
    '\"user_agent\":\"$http_user_agent\"'
  '}';
  '{'
    '"timestamp":"$time_iso8601",'
    '"client_ip":"$remote_addr",'
    '"action":"$uri",'
    '"user_agent":"$http_user_agent"'
  '}';
EOF

sudo tee /etc/nginx/sites-available/default > /dev/null << 'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    root /var/www/html;
    index index.html;
    server_name _;
    access_log /var/log/nginx/telemetry.json.log json_telemetry;
    location / { try_files $uri $uri/ /index.html; }
    location /telemetry/click_whatsapp { return 204; }
    error_page 404 =302 http://10.42.0.1/;
}
EOF
sudo systemctl restart nginx

# --- FASE F: ENDURECIMIENTO ANTI-CORTES DE ENERGÍA ---
echo "🛡️ Aplicando Hardening para sobrevivir a cortes de energía..."
sudo systemctl stop dphys-swapfile || true
sudo systemctl disable dphys-swapfile || true
sudo apt-get purge -y dphys-swapfile || true

sudo systemctl stop apt-daily.timer || true
sudo systemctl disable apt-daily.timer || true
sudo systemctl stop apt-daily-upgrade.timer || true
sudo systemctl disable apt-daily-upgrade.timer || true

if ! grep -q '/tmp tmpfs' /etc/fstab; then
    echo 'tmpfs /tmp tmpfs defaults,noatime,nosuid,size=100m 0 0' | sudo tee -a /etc/fstab
fi
if ! grep -q '/var/tmp tmpfs' /etc/fstab; then
    echo 'tmpfs /var/tmp tmpfs defaults,noatime,nosuid,size=50m 0 0' | sudo tee -a /etc/fstab
fi

# --- FASE G: TELEMETRÍA DE SISTEMA ---
echo "📈 Configurando Boot Logger..."
sudo cp src/scripts/boot-logger.sh /usr/local/bin/
sudo tee /etc/systemd/system/boot-logger.service > /dev/null << 'EOF'
[Unit]
Description=Walled Garden Boot Logger
After=network.target nginx.service

[Service]
Type=oneshot
ExecStart=/usr/local/bin/boot-logger.sh
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable boot-logger.service

echo "✅ Configuración completada con éxito. Por favor reinicia la Raspberry Pi (sudo reboot)."
