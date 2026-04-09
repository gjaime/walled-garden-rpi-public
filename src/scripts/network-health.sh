#!/bin/bash
# Monitor de Salud de Red - Mide latencia y velocidad de bajada
LOG_FILE="/var/log/nginx/telemetry.json.log"
TIMESTAMP=\$(date --iso-8601=seconds)

PING_RESULT=\$(ping -c 5 -q 8.8.8.8 2>/dev/null)
if [ \$? -eq 0 ]; then
    PACKET_LOSS=\$(echo "\$PING_RESULT" | grep -oP '\d+(?=% packet loss)')
    AVG_LATENCY=\$(echo "\$PING_RESULT" | tail -1 | awk -F '/' '{print \$5}')
    STATUS="online"
else
    PACKET_LOSS=100
    AVG_LATENCY=0
    STATUS="offline"
fi

DOWNLOAD_SPEED_MBPS=0
if [ "\$STATUS" = "online" ]; then
    SPEED_BPS=\$(curl -s -w "%{speed_download}" -o /dev/null --connect-timeout 5 --max-time 15 http://speed.cloudflare.com/__down?bytes=10485760 || echo 0)
    DOWNLOAD_SPEED_MBPS=\$(echo "scale=2; \$SPEED_BPS * 8 / 1000000" | bc -l 2>/dev/null || echo 0)
fi

JSON="{\"timestamp\":\"\$TIMESTAMP\",\"action\":\"network_health\",\"status\":\"\$STATUS\",\"packet_loss_percent\":\$PACKET_LOSS,\"latency_ms\":\$AVG_LATENCY,\"download_speed_mbps\":\$DOWNLOAD_SPEED_MBPS}"
echo "\$JSON" >> "\$LOG_FILE"
sync -f "\$LOG_FILE"
