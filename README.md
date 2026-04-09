# 🧱 Walled Garden RPi (Captive Portal for Small Business)
[![Open Source](https://badges.frapsoft.com/os/v1/open-source.svg?v=103)](https://opensource.org/)
[![Raspberry Pi](https://img.shields.io/badge/Raspberry%20Pi-OS%20Bookworm-c51a4a?logo=Raspberry%20Pi)](#)

*For Spanish documentation, scroll down.* ⬇️

## 🎯 The Use Case: Solving the "No Data" Problem
You own a small local business (a print shop, a cafe, a local store). Customers arrive, and you need them to scan your QR menu, make a digital payment, or send you a file to print. **But they are out of mobile data or have terrible cell reception.**

You *could* give them your private Wi-Fi password, but that risks your network security and bandwidth. 

**The Solution:** This project turns a **Raspberry Pi 3B+** into a restrictive Access Point (Captive Portal). Clients connect to an open "Free Wi-Fi" network without a password, but **internet access is strictly limited to specific messaging apps (like WhatsApp or Messenger)**. They can send you their files or read your QR codes, but they cannot stream Netflix or browse the web on your dime.

### 🏗️ Architecture

```text
  [Internet (ISP)]
         │ (eth0)
  ┌──────┴───────────────────────────────────────┐
  │ 🍓 Raspberry Pi 3B+ (Bookworm Lite 64-bit)   │
  │                                              │
  │  1. NetworkManager (Hotspot & DNS)           │
  │  2. dnsmasq (Meta Domain Whitelist)          │
  │  3. nftables (Strict Firewall / NAT)         │
  │  4. Nginx (Captive Portal HTTP 302)          │
  │                                              │
  │  ⚙️ Hardening (No Swap, tmpfs in RAM)        │
  │  📊 Telemetry (Connections, Clicks, Health)  │
  └──────┬───────────────────────────────────────┘
         │ (wlan0:  🖨️ Wi-Fi - Solo Impresiones)
     [Clients]
```

### 🚀 Key Features
*   **Automatic Captive Portal**: Redirects clients to a welcome page with a 1-click WhatsApp button.
*   **Dynamic BGP Updates**: A weekly cronjob updates Meta's ASN (AS32934) IP ranges in the firewall.
*   **Zero-Touch Maintenance**: Insert a USB drive, and an automated `udev` daemon will export all logs and safely unmount it.
*   **Power-Cut Hardening**: Swap is disabled, tmpfs is used, and telemetry is hard-synced to disk to survive daily sudden power losses.
*   **Network Health Monitor**: Continuous monitoring of latency and packet loss.

### 📊 Data Governance & Telemetry
The system collects local business intelligence:
*   **Web & Network Telemetry**: Anonymized JSON logs (`telemetry.json.log`) tracking page loads, WhatsApp clicks, and device details.
*   **Security Sniffing**: Logs connection attempts to non-Meta IPs for network behavior analysis.
*   **Retention Policy**: 365-day local history managed by `logrotate`.

### ⚠️ Legal & Ethical Use Disclaimer
This project is a network infrastructure solution designed **exclusively for legitimate commercial purposes**. It is **NOT** a security auditing tool, ethical hacking framework, nor is it designed for traffic interception or Rogue Access Point deployments.

---

# 🇪🇸 Documentación en Español (Tu Negocio Aquí)

## 🎯 El Caso de Uso: Resolviendo la falta de datos móviles
Tienes un local pequeño (una papelería, una cafetería o un comercio). Los clientes llegan y necesitas que lean un código QR, realicen un pago digital, o te envíen un documento para imprimir. **¿El problema? No tienen datos móviles o la señal dentro del local es pésima.**

Podrías darles la contraseña de tu Wi-Fi privado, pero eso expone tu red y satura tu ancho de banda.

**La Solución:** Este proyecto convierte una **Raspberry Pi 3B+** en un Punto de Acceso restrictivo (Portal Cautivo). Los clientes se conectan a una red Wi-Fi abierta sin contraseña, pero el acceso a internet está **limitado exclusivamente a aplicaciones de mensajería (WhatsApp, Messenger)**. Pueden enviarte sus archivos o escanear tus QRs, pero no podrán ver Netflix, YouTube ni navegar por la web usando tu internet.

### 🏗️ Arquitectura del Sistema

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

### 🚀 Características Principales
*   **Portal Cautivo Automático**: Redirige al cliente a una página de bienvenida con un botón directo a WhatsApp.
*   **Actualización BGP Dinámica**: Un cronjob semanal actualiza los rangos IP del ASN de Meta (AS32934).
*   **Mantenimiento Zero-Touch**: Al insertar una memoria USB, un daemon `udev` exporta todos los logs históricos y limpia el buffer.
*   **Hardening Anti-Apagones**: Swap desactivado y logs forzados físicamente a disco (`sync`) para sobrevivir a cortes de energía diarios.
*   **Monitor de Salud de Red**: Monitoreo continuo de latencia y pérdida de paquetes.

### 📊 Gobernanza de Datos y Telemetría
El sistema recolecta inteligencia de negocio guardada localmente:
*   **Telemetría Web y de Red**: Esquema JSON guardado diariamente con clics y detalles del dispositivo.
*   **Sniffing de Seguridad**: Registra intentos de conexión a IPs fuera del ecosistema Meta.
*   **Política de Retención**: Máximo de 365 días de historial local.

### ⚠️ Disclaimer Legal y de Uso Ético
Este proyecto es una solución de infraestructura de red diseñada **exclusivamente con fines comerciales legítimos**. No es una herramienta de auditoría de seguridad, ni de hackeo ético, ni está diseñada para interceptación de tráfico o despliegue de Rogue Access Points.

## 🛠️ Despliegue
```bash
chmod +x setup.sh
sudo ./setup.sh
```
