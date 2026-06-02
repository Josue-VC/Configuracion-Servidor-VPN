#!/bin/bash

# === SCRIPT DE CONFIGURACIÓN DE DNS CLIENTE ===
# Este script configura un equipo cliente para que use el servidor DNS de Jesús Sánchez Zamora
# Dirección IP del servidor DNS: 25.30.33.168
# El script también realiza pruebas de resolución de nombres usando 'dig' y 'ping'
# Autor: Jesús Sánchez Zamora (servidor DNS)
# Fecha: Mayo 2025

echo "[INFO] Iniciando configuración del DNS cliente..."

# 1. Crear respaldo del archivo original de resolv.conf
echo "[INFO] Haciendo respaldo de /etc/resolv.conf como /etc/resolv.conf.bak"
sudo cp /etc/resolv.conf /etc/resolv.conf.bak

# 2. Configurar el servidor DNS apuntando a Zamora (25.30.33.168)
echo "[INFO] Estableciendo servidor DNS a 25.30.33.168"
echo "nameserver 25.30.33.168" | sudo tee /etc/resolv.conf > /dev/null

# 3. Mostrar la configuración actual de DNS para verificar
echo "[INFO] Contenido actual de /etc/resolv.conf:"
cat /etc/resolv.conf

# 4. Prueba de resolución de nombres con 'dig' consultando directamente a Zamora
echo "[INFO] Realizando pruebas de resolución con 'dig'..."
dig api.josue.universidad.local @25.30.33.168
dig stream.yael.universidad.local @25.30.33.168
dig videos.universidad.local @25.30.33.168

# 5. Prueba con 'ping' a los nombres (puede fallar si el destino no responde ICMP)
echo "[INFO] Haciendo ping a los nombres resueltos..."
ping -c 3 api.josue.universidad.local
ping -c 3 stream.yael.universidad.local

echo "[OK] Configuración de DNS y pruebas completadas exitosamente."
