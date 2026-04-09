#!/bin/bash
# Extrae logs de Nginx a una USB y los borra localmente
# Ejecutado automáticamente por udev al insertar una USB

LOG_DIR="/var/log/nginx"
MOUNT_POINT="/mnt/usb_extractor"
BACKUP_NAME="telemetry_backup_$(date +%Y%m%d_%H%M%S)"

sleep 2
USB_DEV=$(lsblk -p -o NAME,FSTYPE | grep -v 'mmcblk' | grep -E 'vfat|exfat|ntfs' | head -n 1 | awk '{print $1}')

if [ -z "$USB_DEV" ]; then
    echo "$(date): USB conectada pero sin formato compatible. Cancelando." >> /var/log/usb_extractor.log
    exit 1
fi

echo "$(date): Iniciando extraccion hacia $USB_DEV" >> /var/log/usb_extractor.log
mkdir -p "$MOUNT_POINT"
mount "$USB_DEV" "$MOUNT_POINT"

if [ $? -eq 0 ]; then
    mkdir -p "$MOUNT_POINT/WalledGarden_Logs/$BACKUP_NAME"
    # Mover solo los historicos rotados por logrotate (con fecha en el nombre)
    mv $LOG_DIR/*telemetry.json.log-[0-9]* "$MOUNT_POINT/WalledGarden_Logs/$BACKUP_NAME/" 2>> /var/log/usb_extractor.log
    sync
    umount "$MOUNT_POINT"
    echo "$(date): Extraccion exitosa. USB lista para retirar." >> /var/log/usb_extractor.log
else
    echo "$(date): Error al montar $USB_DEV." >> /var/log/usb_extractor.log
fi
