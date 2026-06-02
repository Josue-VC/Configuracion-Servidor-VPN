#!/bin/bash

# === SCRIPT DE INSTALACIÓN Y UNIÓN A RED HAMACHI ===
# Este script descarga, instala y configura LogMeIn Hamachi en CentOS/RHEL/Stream
# Luego se une automáticamente a la red 'equipo1ASI' con contraseña '123asd'

echo "[INFO] Iniciando instalación de LogMeIn Hamachi..."

# 1. Descargar paquete .rpm de Hamachi
cd /tmp
wget https://www.vpn.net/installers/logmein-hamachi-2.1.0.203-1.x86_64.rpm -O hamachi.rpm

# 2. Instalar Hamachi
sudo dnf install -y ./hamachi.rpm

# 3. Habilitar y arrancar el servicio de Hamachi
sudo systemctl enable logmein-hamachi --now

# 4. Aceptar licencia
sudo hamachi login
sleep 2
sudo hamachi attach $(whoami)
sleep 2
sudo hamachi set-nick $(hostname)

# 5. Unirse a la red del equipo
sudo hamachi join equipo1ASI 123asd

echo "[OK] Hamachi instalado, activado y unido a la red equipo1ASI."
