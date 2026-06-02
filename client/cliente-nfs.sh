showmount --version
showmount -e 172.20.10.3

sudo mkdir -p /mnt/contenido-educativo
sudo mount -t nfs 25.56.179.153:/mnt/contenido-educativo /mnt/contenido-educativo

ls /mnt/contenido-educativo
