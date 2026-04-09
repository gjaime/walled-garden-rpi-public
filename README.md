# 🧱 Walled Garden RPi (Captive Portal for Small Business)
[![Open Source](https://badges.frapsoft.com/os/v1/open-source.svg?v=103)](https://opensource.org/)
[![Raspberry Pi](https://img.shields.io/badge/Raspberry%20Pi-OS%20Bookworm-c51a4a?logo=Raspberry%20Pi)](#)

*For Spanish documentation, scroll down.* ⬇️

## 🎯 The Use Case: Solving the "No Data" Problem
You own a small local business (a print shop, a cafe, a local store). Customers arrive, and you need them to scan your QR menu, make a digital payment, or send you a file to print. **But they are out of mobile data or have terrible cell reception.**

You *could* give them your private Wi-Fi password, but that risks your network security and bandwidth. 

**The Solution:** This project turns a **Raspberry Pi 3B+** into a restrictive Access Point (Captive Portal). Clients connect to an open "Free Wi-Fi" network without a password, but **internet access is strictly limited to specific messaging apps (like WhatsApp, Messenger, or Telegram)**. They can send you their files or read your QR codes, but they cannot stream Netflix or browse the web on your dime.

### 🚀 Key Features
*   **Automatic Captive Portal**: Redirects clients to a welcome page with a 1-click WhatsApp/Telegram button as soon as they connect.
*   **Dynamic BGP Updates**: A weekly cronjob updates Meta's ASN (AS32934) IP ranges in the firewall to ensure WhatsApp never goes down.
*   **Zero-Touch Maintenance**: Insert a USB drive, and an automated `udev` daemon will export all rotated historical logs and safely unmount it.
*   **Power-Cut Hardening**: Swap is disabled, tmpfs is used, and telemetry is hard-synced to disk to survive daily sudden power losses without SD corruption.
*   **Usage Telemetry**: Tracks unique MAC connections, page loads, and button conversions to measure business impact.

### ⚠️ Legal and Ethical Use Disclaimer
This project is a network infrastructure solution designed **exclusively for legitimate commercial purposes** (e.g., providing controlled guest Wi-Fi services in local shops, print stores, or cafes). **It is NOT a security auditing tool, ethical hacking framework, nor is it designed for traffic interception or Rogue Access Point deployments.**

All routing and telemetry features are built to operate on networks owned by the administrator, providing a transparent service with local, anonymized data processing.

### 🛡️ Data & Privacy Policy
This open-source version focuses **strictly on anonymized usage statistics** (connections, device OS, and button clicks). **No invasive packet inspection** or DNS sniffing is performed. Data is stored 100% locally on the device with a strict 365-day retention policy (`logrotate`). It complies with general privacy standards by not transmitting PII externally.

---

# 🇪🇸 Documentación en Español

## 🎯 El Caso de Uso: Resolviendo la falta de datos móviles
Tienes un local pequeño (una papelería, una cafetería o un comercio). Los clientes llegan y necesitas que lean un código QR, realicen un pago digital, o te envíen un documento para imprimir. **¿El problema? No tienen datos móviles o la señal dentro del local es pésima.**

Podrías darles la contraseña de tu Wi-Fi privado, pero eso expone tu red y satura tu ancho de banda.

**La Solución:** Este proyecto convierte una **Raspberry Pi 3B+** en un Punto de Acceso restrictivo (Portal Cautivo). Los clientes se conectan a una red Wi-Fi abierta sin contraseña, pero el acceso a internet está **limitado exclusivamente a aplicaciones de mensajería (WhatsApp, Telegram, Messenger)**. Pueden enviarte sus archivos o escanear tus QRs, pero no podrán ver Netflix, YouTube ni navegar por la web usando tu internet.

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
  │  📊 Telemetría de Uso y Extractor USB        │
  └──────┬───────────────────────────────────────┘
         │ (wlan0: 🖨️ Wi-Fi - Solo Impresiones)
     [Clientes]
```

### ⚠️ Disclaimer Legal y de Uso Ético
Este proyecto es una solución de infraestructura de red diseñada **exclusivamente con fines comerciales legítimos** (proveer servicios controlados en comercios locales, como papelerías o cafeterías). **No es una herramienta de auditoría de seguridad, ni de hackeo ético, ni está diseñada para interceptación de tráfico o despliegue de Rogue Access Points.**

Todas las funciones de enrutamiento y telemetría están diseñadas para operar en redes de propiedad del administrador, proporcionando un servicio transparente con procesamiento de datos anónimo y local.

### 🛡️ Política de Datos y Privacidad
Esta versión de código abierto captura **estrictamente métricas de uso del servicio** para medir conversiones del negocio (conexiones únicas vía MAC, visitas al portal y clics en el botón de WhatsApp). **No se realiza inspección de paquetes invasiva** (sniffing) ni se registra a dónde intentan navegar los usuarios. Los datos se mantienen de manera 100% local bajo una política de retención de 365 días mediante `logrotate`, respetando la privacidad del usuario.

## 🛠️ Instalación Rápida
Asegúrate de que la interfaz `eth0` de la Raspberry Pi tenga internet por cable.
```bash
git clone https://github.com/YOUR_USERNAME/walled-garden-rpi-public.git
cd walled-garden-rpi-public
chmod +x setup.sh
sudo ./setup.sh
```
