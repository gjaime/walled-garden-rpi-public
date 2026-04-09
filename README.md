# 🧱 Walled Garden RPi (WhatsApp Only)

Este proyecto convierte una **Raspberry Pi 3B+** en un punto de acceso (Access Point) restrictivo diseñado para papelerías. Los clientes pueden conectarse al Wi-Fi de forma gratuita, pero el acceso a Internet está limitado exclusivamente a **WhatsApp** y **Facebook Messenger**.

## 🚀 Características

- **Hotspot Abierto**: SSID "🖨️ Wi-Fi - Solo Impresiones".
- **Filtrado DNS**: Bloqueo total mediante `dnsmasq` excepto para dominios de Meta.
- **Firewall Estricto**: Reglas de `nftables` basadas en el ASN de Meta (AS32934).
- **Actualización Dinámica**: Script semanal para actualizar rangos de IP de Meta.
- **Portal Cautivo**: Página local de bienvenida con información de contacto.

## 📂 Estructura del Proyecto

- `setup.sh`: Script maestro de instalación.
- `HANDOFF.md`: Documentación técnica detallada.
- `src/`:
  - `dnsmasq/`: Configuración de lista blanca de dominios.
  - `nftables/`: Reglas de firewall y NAT.
  - `scripts/`: Automatización (actualización de IPs).
  - `web/`: Archivos para el portal cautivo (Nginx).

## 🛠️ Instalación Rápida

1. Flashea Raspberry Pi OS Lite (64-bit) en una SD.
   - Configura Usuario: `pi`
   - Configura Contraseña: (la que elegiste)
   - Activa SSH.
2. Clona este repositorio en la RPi.
3. Ejecuta el instalador:
   ```bash
   chmod +x setup.sh
   sudo ./setup.sh
   ```

## 📝 Notas
Este proyecto está optimizado para Raspberry Pi OS (Bookworm). Asegúrate de que la interfaz `eth0` tenga acceso a Internet antes de iniciar la configuración.
La validación inicial del script verificará que `eth0` esté conectado.
