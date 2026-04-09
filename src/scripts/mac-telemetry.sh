#!/bin/bash
# Monitor de conexiones Wi-Fi - Guarda MAC Address e IP en formato JSON
# Lee el evento 'RTM_NEWNEIGH' del kernel cuando un dispositivo se asocia

LOG_FILE="/var/log/nginx/telemetry.json.log"

ip monitor neigh dev wlan0 | grep --line-buffered 'lladdr' | while read -r line; do
    IP=\$(echo \$line | awk '{print \$1}')
    MAC=\$(echo \$line | grep -oE '([[:xdigit:]]{1,2}:){5}[[:xdigit:]]{1,2}')
    
    if [ ! -z "\$MAC" ] && [ ! -z "\$IP" ]; then
        TIMESTAMP=\$(date --iso-8601=seconds)
        JSON="{\"timestamp\":\"\$TIMESTAMP\",\"client_ip\":\"\$IP\",\"mac_address\":\"\$MAC\",\"action\":\"network_connect\"}"
        
        if ! tail -n 100 "$LOG_FILE" | grep -q "\"mac_address\":\"$MAC\".*\"action\":\"network_connect\""; then
            echo "$JSON" >> "$LOG_FILE" && sync -f "$LOG_FILE"
        fi
    fi
done
