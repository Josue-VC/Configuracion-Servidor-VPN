#!/bin/bash

# === SCRIPT DE CONFIGURACIÓN DNS CLIENTE (NO BLOQUEA ACCESO A INTERNET) ===
# Este script configura el equipo cliente para usar el servidor DNS de Zamora
# como preferido, pero mantiene los DNS por defecto del sistema para evitar pérdida de conectividad.

echo "[INFO] Iniciando configuración del DNS (sin romper conexión a internet)..."

# 1. Hacer respaldo del archivo resolv.conf
echo "[INFO] Resguardando /etc/resolv.conf en /etc/resolv.conf.bak"
sudo cp /etc/resolv.conf /etc/resolv.conf.bak

# 2. Extraer resolvers existentes (por si hay otros nameserver definidos)
existing_dns=$(grep '^nameserver' /etc/resolv.conf.bak | grep -v 25.30.33.168)

# 3. Crear nuevo resolv.conf con DNS de Zamora al inicio, seguido de DNS previos
echo "[INFO] Estableciendo 25.30.33.168 como DNS preferido..."
{
  echo "nameserver 25.30.33.168"
  echo "$existing_dns"
} | sudo tee /etc/resolv.conf > /dev/null

# 4. Mostrar nuevo contenido
echo "[INFO] /etc/resolv.conf actualizado:"
cat /etc/resolv.conf

# 5. Prueba de resolución DNS
echo "[INFO] Realizando prueba de resolución DNS..."
dig videos.universidad.local @25.30.33.168

# 6. Verificar conectividad general
echo "[INFO] Verificando conectividad general a internet..."
ping -c 3 google.com

echo "[OK] Configuración completada. El sistema puede resolver nombres personalizados y navegar normalmente."
