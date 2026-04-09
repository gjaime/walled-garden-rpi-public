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
echo "📡 Configurando Hotspot..."
sudo raspi-config nonint do_wifi_country MX
sudo nmcli device wifi hotspot ssid "🖨️ Wi-Fi - Solo Impresiones" ifname wlan0
sudo nmcli connection modify Hotspot ipv4.dhcp-lease-time 1800
sudo nmcli connection modify Hotspot connection.autoconnect yes
sudo nmcli connection up Hotspot

# --- FASE B: DNS ---
echo "🔍 Configurando dnsmasq..."
sudo apt update && sudo apt install -y dnsmasq
sudo cp src/dnsmasq/papeleria-whitelist.conf /etc/dnsmasq.d/
sudo systemctl restart dnsmasq

# --- FASE C: FIREWALL ---
echo "🛡️ Configurando nftables..."
sudo apt install -y nftables
sudo cp src/nftables/nftables.conf /etc/nftables.conf
echo "net.ipv4.ip_forward=1" | sudo tee /etc/sysctl.d/99-papeleria.conf
sudo sysctl -p /etc/sysctl.d/99-papeleria.conf
sudo systemctl enable nftables
sudo systemctl start nftables

# --- FASE D: AUTOMATIZACIÓN ---
echo "🤖 Configurando actualización de IPs..."
sudo apt install -y whois python3-pip
pip3 install requests --break-system-packages || pip3 install requests
sudo cp src/scripts/actualizar-ips-meta.sh /usr/local/bin/
sudo chmod +x /usr/local/bin/actualizar-ips-meta.sh
(crontab -l 2>/dev/null; echo "0 3 * * 0 /usr/local/bin/actualizar-ips-meta.sh") | crontab -

# --- FASE E: WEB ---
echo "🌐 Configurando Portal Cautivo..."
sudo apt install -y nginx
sudo cp src/web/index.html /var/www/html/
sudo mkdir -p /var/www/html/assets
sudo cp src/web/assets/logo.png /var/www/html/assets/
sudo systemctl restart nginx

echo "✅ Configuración completada con éxito."
