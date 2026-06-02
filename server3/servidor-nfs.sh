sudo yum install nfs-utils

sudo systemctl start nfs-server.service
sudo systemctl enable nfs-server.service

sudo systemctl status nfs-server.service

sudo mkdir -p /mnt/contenido-educativo


sudo chmod 777 /mnt/contenido-educativo/

echo "Editar el archivo /etc/exports"
 
sudo exportfs -arv

sudo firewall-cmd --permanent --add-service=nfs
sudo firewall-cmd --permanent --add-service=rpc-bind
sudo firewall-cmd --permanent --add-service=mountd
sudo firewall-cmd --reload
