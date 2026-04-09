#!/bin/bash
# Registra el encendido del sistema en el archivo de telemetria

LOG_FILE="/var/log/nginx/telemetry.json.log"
TIMESTAMP=\$(date --iso-8601=seconds)
UPTIME=\$(cut -d. -f1 /proc/uptime)

mkdir -p /var/log/nginx
JSON="{\"timestamp\":\"\$TIMESTAMP\",\"action\":\"system_boot\",\"uptime_seconds\":\$UPTIME}"
echo "\$JSON" >> "\$LOG_FILE"
sync -f "\$LOG_FILE"
