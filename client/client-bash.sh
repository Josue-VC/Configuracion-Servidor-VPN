#!/bin/bash

API_URL="http://api.josue.universidad.local"
TOKEN=""

# Verificar conexión con el servidor
if ! ping -c 1 $(echo $API_URL | awk -F[/:] '{print $4}') &> /dev/null; then
    echo "❌ Error: No se puede conectar al servidor $API_URL"
    echo "Por favor verifica:"
    echo "1. Que la IP $API_URL es correcta"
    echo "2. Que el servidor está en funcionamiento"
    echo "3. Que no hay problemas de red/firewall"
    exit 1
fi

# Check if token was provided as parameter
if [ $# -ge 1 ]; then
    TOKEN="$1"
    echo "✅ Token proporcionado como parámetro"
fi

function login() {
    echo -n "Usuario: "
    read usuario
    echo -n "Contraseña: "
    read -s contrasena
    echo ""

    response=$(curl -s -X POST "$API_URL/login" \
        -H "accept: application/json" \
        -H "Content-Type: application/x-www-form-urlencoded" \
        -d "grant_type=password&username=$usuario&password=$contrasena&scope=&client_id=string&client_secret=string")

    TOKEN=$(echo $response | grep -oP '(?<="access_token":")[^"]+')

    if [ -n "$TOKEN" ]; then
        echo "✅ Login exitoso"
        echo "🔑 Token: $TOKEN"
    else
        echo "❌ Error en login"
        echo "Respuesta del servidor: $response"
    fi
}

function subir_video() {
    if [ -z "$TOKEN" ]; then
        echo "❌ Debes iniciar sesión primero"
        return
    fi

    echo -n "Ruta del video a subir: "
    read ruta_video

    if [ ! -f "$ruta_video" ]; then
        echo "❌ Archivo no encontrado"
        return
    fi
   response=$(curl -X 'POST' \
  "$API_URL/upload" \
  -H "Authorization: Bearer $TOKEN" \
  -H "accept: application/json" \
  -H "Content-Type: multipart/form-data" \
  -F "file=@$ruta_video;type=video/mp4")

    if [[ $response == *"msg"* ]]; then
        echo "✅ Video subido correctamente"
    else
        echo "❌ Error al subir el video"
        echo "$response"
    fi
}

function listar_videos() {
    if [ -z "$TOKEN" ]; then
        echo "❌ Debes iniciar sesión primero"
        return
    fi

    response=$(curl -s -X GET "$API_URL/videos" \
        -H "Authorization: Bearer $TOKEN")

    echo "📋 Videos disponibles:"
    echo "$response" | jq -r '.videos[]' 2>/dev/null || echo "$response"
}

function reproducir_video() {
    if [ -z "$TOKEN" ]; then
        echo "❌ Debes iniciar sesión primero"
        return
    fi

    echo -n "Nombre del video a reproducir (ej. clase1.mp4): "
    read nombre

    echo "🔍 Intentando reproducir $nombre..."
    
    # First check if it's a direct stream or JSON response
    response=$(curl -s -H "Authorization: Bearer $TOKEN" "$API_URL/stream/$nombre")
    
    # If response starts with video bytes (direct stream)
    if [[ "$response" == *"ftypmp42"* ]] || [[ "$(file - <<<"$response")" == *"MP4"* ]]; then
        echo "$response" > "$nombre"
        echo "✅ Video descargado como '$nombre'"
    # If JSON response with stream URL
    elif stream_url=$(echo "$response" | jq -r '.stream_url' 2>/dev/null); then
        echo "✅ URL de streaming: $stream_url"
        echo "📌 Abre VLC y pega esta URL en 'Media' > 'Open Network stream'"
    else
        echo "❌ Error: $response"
    fi
}

# Menú interactivo
while true; do
    echo ""
    echo "=============================="
    echo "   Cliente Bash - Video UNIV"
    echo "=============================="
    echo "Token actual: ${TOKEN:0:10}..."  # Show first 10 chars of token
    echo "1. Iniciar sesión"
    echo "2. Subir un video"
    echo "3. Listar videos disponibles"
    echo "4. Reproducir/Descargar un video"
    echo "5. Salir"
    echo -n "Selecciona una opción: "
    read opcion

    case $opcion in
        1) login ;;
        2) subir_video ;;
        3) listar_videos ;;
        4) reproducir_video ;;
        5) echo "👋 Cerrando cliente..."; break ;;
        *) echo "❗ Opción inválida" ;;
    esac
done
