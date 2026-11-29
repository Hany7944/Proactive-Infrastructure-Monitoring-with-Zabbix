#!/bin/bash

# Memcached setup is START
echo "****************************************"
echo -e "\e[5mMemcached setup is START.!\e[0m"
echo "****************************************"

sudo -i 

# Install EPEL release and Memcached
echo "Installing EPEL release and Memcached..."
dnf install memcached -y

# Start and enable Memcached service
echo "Starting and enabling Memcached service..."
systemctl start memcached
systemctl enable memcached
systemctl status memcached

# Configure Memcached to listen on all interfaces
echo "Configuring Memcached to listen on all interfaces..."
sed -i 's/127.0.0.1/0.0.0.0/g' /etc/sysconfig/memcached

# Restart Memcached service to apply changes
echo "Restarting Memcached service..."
systemctl restart memcached

# Start and configure the firewall to allow access to Memcached on ports 11211 and 11111
# echo "Configuring firewall for Memcached..."
# firewall-cmd --add-port=11211/tcp
# firewall-cmd --runtime-to-permanent
# firewall-cmd --add-port=11111/udp
# firewall-cmd --runtime-to-permanent

# Start Memcached with specific port settings
# echo "Starting Memcached on port 11211 (TCP) and 11111 (UDP)..."
# memcached -p 11211 -U 11111 -u memcached -d

echo "****************************************"
echo -e "\e[5mMemcached setup is complete.!\e[0m"
echo "****************************************"
echo ""
echo ""
echo "****************************************"
echo -e "\e[5mZabix Agent setup is Start..\e[0m"
echo "****************************************"
echo ""

rpm -Uvh https://repo.zabbix.com/zabbix/7.0/rhel/9/x86_64/zabbix-release-latest.el9.noarch.rpm

dnf clean all

dnf install zabbix-agent2 -y

sed -i 's/^Server=.*/Server=192.168.56.100/' /etc/zabbix/zabbix_agent2.conf

sed -i 's/^ServerActive=.*/ServerActive=192.168.56.100/' /etc/zabbix/zabbix_agent2.conf

sed -i 's/^Hostname=.*/Hostname=mc01/' /etc/zabbix/zabbix_agent2.conf

systemctl enable zabbix-agent2
systemctl restart zabbix-agent2
systemctl status zabbix-agent2

echo ""
echo "****************************************"
echo -e "\e[5mZabix Agent setup is Complete..\e[0m"
echo "****************************************"