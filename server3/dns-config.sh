#!/bin/bash
# Script para instalar y configurar un servidor DNS BIND con la zona universidad.local en CentOS 9

set -e

ZONE_FILE="/var/named/universidad.local.db"
NAMED_CONF="/etc/named.conf"

echo "Actualizando sistema e instalando bind y bind-utils..."
dnf install -y bind bind-utils

echo "Habilitando y arrancando el servicio named..."
systemctl enable named --now

echo "Configurando named.conf..."

# Hacer backup del archivo original
cp $NAMED_CONF ${NAMED_CONF}.bak

# Configurar named.conf con escucha en cualquier IP y permitir consultas
grep -q 'zone "universidad.local"' $NAMED_CONF || cat << EOF >> $NAMED_CONF

listen-on port 53 { any; };
allow-query     { any; };

zone "universidad.local" IN {
    type master;
    file "$ZONE_FILE";
    allow-update { none; };
};
EOF

echo "Creando archivo de zona universidad.local..."

cat > $ZONE_FILE << EOF
\$TTL 1D
@   IN  SOA ns.universidad.local. admin.universidad.local. (
        2025051804 ; Serial - actualiza si ya existía, incrementa para cambios
        1D         ; Refresh
        1H         ; Retry
        1W         ; Expire
        3H )       ; Negative Cache TTL

@       IN  NS      ns.universidad.local.
ns      IN  A       25.30.33.168
videos  IN  A       25.56.179.153
api     IN  A       25.56.209.98
api.josue   IN  A   25.56.209.98
stream.yael IN  A   25.56.179.153
EOF

echo "Asignando permisos y contexto al archivo de zona..."
chown root:named $ZONE_FILE
chmod 640 $ZONE_FILE
restorecon -v $ZONE_FILE || echo "restorecon no pudo ejecutarse o no está disponible"

echo "Verificando archivo de zona..."
named-checkzone universidad.local $ZONE_FILE

echo "Recargando servicio named..."
systemctl restart named

echo "Configurando firewall para permitir DNS..."
firewall-cmd --add-service=dns --permanent
firewall-cmd --reload

echo "Configuración terminada. Verifique que named esté escuchando en el puerto 53:"
ss -plntu | grep :53

echo "Para probar, desde un cliente use: dig videos.universidad.local @25.30.33.168"
