#!/bin/bash
# Actualiza IPs del ASN de Meta en nftables
# Ejecutar via cron semanalmente

ASN="AS32934"
TEMP_FILE="/tmp/meta_ips.txt"
LOG="/var/log/meta-ip-update.log"
NFT_CONF="/etc/nftables.conf"

echo "$(date): Iniciando actualización ASN $ASN" >> $LOG

# Obtener prefijos del ASN via RIPE API
curl -s "https://stat.ripe.net/data/announced-prefixes/data.json?resource=${ASN}" \
  | python3 -c "
import json, sys
data = json.load(sys.stdin)
prefixes = [p['prefix'] for p in data['data']['prefixes'] if ':' not in p['prefix']]
print('\n'.join(prefixes))
" > $TEMP_FILE 2>> $LOG

if [ ! -s "$TEMP_FILE" ]; then
    echo "$(date): ERROR - No se obtuvieron prefijos" >> $LOG
    exit 1
fi

COUNT=$(wc -l < $TEMP_FILE)
echo "$(date): $COUNT prefijos obtenidos" >> $LOG

# Construir lista para nftables
IP_LIST=$(cat $TEMP_FILE | tr '\n' ',' | sed 's/,$//')

# Actualizar la variable en nftables (sin reiniciar)
if [ -f "$NFT_CONF" ]; then
    sudo sed -i "s|define META_IPS = {.*|define META_IPS = { $IP_LIST }|" $NFT_CONF
    sudo nft -f $NFT_CONF
    echo "$(date): Actualización completada en $NFT_CONF" >> $LOG
else
    echo "$(date): ERROR - No se encontró $NFT_CONF" >> $LOG
fi
