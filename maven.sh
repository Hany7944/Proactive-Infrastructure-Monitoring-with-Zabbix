#!/bin/bash

# Maven setup is START
echo "****************************************"
echo -e "\e[5mMaven setup is START.!\e[0m"
echo "****************************************"



# Run as root
sudo -i

# Update package list and install EPEL release
echo "Installing EPEL release..."
yum install epel-release -y

# Install Git, Maven, and Wget
echo "Installing Git, Maven, and Wget..."
dnf -y install git maven wget

# Code build & deploy
# Download source code
echo "Downloading source code..."
git clone -b main https://github.com/hkhcoder/vprofile-project.git
cd vprofile-project

# Build code
echo "Building code..."
mvn install


echo "****************************************"
echo -e "\e[5mMaven setup and deployment is complete.!\e[0m"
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

sed -i 's/^Hostname=.*/Hostname=mav01/' /etc/zabbix/zabbix_agent2.conf

systemctl enable zabbix-agent2
systemctl restart zabbix-agent2
systemctl status zabbix-agent2

echo ""
echo "****************************************"
echo -e "\e[5mZabix Agent setup is Complete..\e[0m"
echo "****************************************"
echo ""