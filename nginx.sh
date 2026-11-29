#!/bin/bash

# Nginx-APP setup is START
echo "****************************************"
echo -e "\e[5mNginx-APP setup is START.!\e[0m"
echo "****************************************"

sudo -i 

# Update package lists
echo "Updating package lists..."
apt update

# Install Nginx
echo "Installing Nginx..."
apt install nginx -y

# Create Nginx configuration file for vproapp
echo "Creating Nginx configuration file for vproapp..."
cat <<EOL > /etc/nginx/sites-available/vproapp
upstream vproapp {
    server app01:8080;
}
server {
    listen 80;
    location / {
        proxy_pass http://vproapp;
    }
}
EOL

# Remove default Nginx configuration
echo "Removing default Nginx configuration..."
rm -rf /etc/nginx/sites-enabled/default

# Create symlink to activate vproapp site
echo "Creating symlink to activate vproapp site..."
ln -s /etc/nginx/sites-available/vproapp /etc/nginx/sites-enabled/vproapp

# Restart Nginx
echo "Restarting Nginx..."
systemctl restart nginx

echo "****************************************"
echo -e "\e[5mNginx setup and configuration is complete.!\e[0m"
echo "****************************************"
echo ""
echo ""
echo "****************************************"
echo -e "\e[5mZabix Agent for Ubuntu setup is Start..\e[0m"
echo "****************************************"
echo ""
echo "Install RPM and DNF package..."
echo ""

wget https://repo.zabbix.com/zabbix/8.0/release/ubuntu/pool/main/z/zabbix-release/zabbix-release_latest_8.0+ubuntu22.04_all.deb

dpkg -i zabbix-release_latest_8.0+ubuntu22.04_all.deb

apt update 

dnf clean all

dnf install zabbix-agent2 -y

apt install zabbix-agent2-plugin-mongodb zabbix-agent2-plugin-mssql zabbix-agent2-plugin-postgresql 

sed -i 's/^Server=.*/Server=192.168.56.100/' /etc/zabbix/zabbix_agent2.conf

sed -i 's/^ServerActive=.*/ServerActive=192.168.56.100/' /etc/zabbix/zabbix_agent2.conf

sed -i 's/^Hostname=.*/Hostname=web01/' /etc/zabbix/zabbix_agent2.conf

systemctl enable zabbix-agent2
systemctl restart zabbix-agent2
systemctl status zabbix-agent2

echo ""
echo "****************************************"
echo -e "\e[5mZabix Agent setup is Complete..\e[0m"
echo "****************************************"