echo "Instalando NGINX..."
sudo apt update  #Actualiza la lista de los paquetes con los que se cuentan
sudo apt install -y nginx #Instalcion de nginx en el servidor

echo "Habilitando y arrancando NGINX..."
sudo systemctl enable nginx #Habilita Nginx automaticamente al arrancar el sistema
sudo systemctl start nginx  #Inicia el servicio Nginx

echo "NGINX instalado y corriendo. Revisa con: systemctl status nginx"


