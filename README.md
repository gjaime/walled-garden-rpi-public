# 🧱 Walled Garden RPi (Tu Negocio Aquí)

Sistema de acceso a internet restringido (Captive Portal) optimizado para Raspberry Pi 3B+. Proporciona Wi-Fi gratuito a clientes limitando el acceso **exclusivamente a WhatsApp y Messenger** para el envío de archivos a impresión.

## 🏗️ Arquitectura del Sistema

```text
  [Internet (ISP)]
         │ (eth0)
  ┌──────┴───────────────────────────────────────┐
  │ 🍓 Raspberry Pi 3B+ (Bookworm Lite 64-bit)   │
  │                                              │
  │  1. NetworkManager (Hotspot & DNS)           │
  │  2. dnsmasq (Whitelist de dominios Meta)     │
  │  3. nftables (Firewall estricto / NAT)       │
  │  4. Nginx (Portal Cautivo HTTP 302)          │
  │                                              │
  │  ⚙️ Hardening (No Swap, tmpfs en RAM)        │
  │  📊 Telemetría (Conexiones, Clics, Dropped)  │
  └──────┬───────────────────────────────────────┘
         │ (wlan0:  🖨️ Wi-Fi - Solo Impresiones)
     [Clientes]
```

## ⚠️ Disclaimer Legal y de Uso Ético

Este proyecto es una solución de infraestructura de red diseñada **exclusivamente con fines comerciales legítimos** (proveer servicios controlados en comercios locales, como papelerías o cafeterías). **No es una herramienta de auditoría de seguridad, ni de hackeo ético, ni está diseñada para interceptación de tráfico o despliegue de Rogue Access Points.**

Todas las funciones de enrutamiento y telemetría están diseñadas para operar en redes de propiedad del administrador, con consentimiento implícito del usuario al acceder a un servicio comercial gratuito, y bajo estricto cumplimiento de las leyes de privacidad locales (procesamiento de datos anónimo y retención local).


## 🚀 Características Principales

*   **Portal Cautivo Automático**: Redirige al cliente a una página de bienvenida con un botón directo a WhatsApp.
*   **Actualización BGP Dinámica**: Un cronjob semanal actualiza los rangos IP del ASN de Meta (AS32934).
*   **Mantenimiento Zero-Touch**: Al insertar una memoria USB, un daemon `udev` exporta todos los logs históricos y limpia el buffer.
*   **Hardening Anti-Apagones**: Swap desactivado y logs forzados físicamente a disco (`sync`) para sobrevivir a cortes de energía diarios.

## 📊 Gobernanza de Datos y Telemetría

El sistema recolecta inteligencia de negocio guardada localmente:

### 1. Telemetría Web y de Red (`telemetry.json.log`)
Esquema JSON guardado diariamente:
```json
{
  "timestamp": "ISO-8601",
  "client_ip": "10.42.0.x",
  "mac_address": "xx:xx:xx:xx:xx:xx", // (Solo en evento network_connect)
  "action": "network_connect | system_boot | /telemetry/page_load | /telemetry/click_whatsapp",
  "device_details": "w=X&h=Y&lang=Z&plat=P", // (Resolución, idioma, SO)
  "status": "online | offline", // (Solo en evento network_health)
  "packet_loss_percent": 0,
  "latency_ms": 25.4,
  "download_speed_mbps": 45.2
  "user_agent": "Mozilla/5.0..."
}
```
### 2. Sniffing de Seguridad (`firewall_drops.txt` & `dns_queries.log`)
*   Registra intentos de conexión a IPs fuera del ecosistema Meta (Netflix, TikTok, etc.) para análisis de comportamiento de red.

### 📜 Política de Retención
*   `logrotate` está configurado para mantener un máximo de **365 días** de historial. Los datos más antiguos se eliminan automáticamente.

## 🛠️ Despliegue
```bash
chmod +x setup.sh
sudo ./setup.sh
```
