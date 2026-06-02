sudo dnf install nginx -y
sudo systemctl enable nginx
sudo systemctl start nginx

sudo setenforce 0

sudo nginx -t
