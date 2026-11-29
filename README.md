<div align="center">

# 🚀 Proactive Infrastructure Monitoring of a Multi-Tier Environment with Zabbix

### Building a Centralized, Automated & Proactive Monitoring Solution

<img src="docs/images/zabbix-project-overview.png" alt="Zabbix infrastructure monitoring project overview and architecture" width="100%">

[![Zabbix](https://img.shields.io/badge/Monitoring-Zabbix-red?style=for-the-badge&logo=zabbix)](https://www.zabbix.com/)
[![Linux](https://img.shields.io/badge/OS-Linux-orange?style=for-the-badge&logo=linux)](https://www.linux.org/)
[![MySQL](https://img.shields.io/badge/Database-MySQL%20%2F%20MariaDB-blue?style=for-the-badge&logo=mysql)](https://www.mysql.com/)
[![VirtualBox](https://img.shields.io/badge/Virtualization-VirtualBox-blue?style=for-the-badge&logo=virtualbox)](https://www.virtualbox.org/)
[![Vagrant](https://img.shields.io/badge/Automation-Vagrant-purple?style=for-the-badge&logo=vagrant)](https://www.vagrantup.com/)

</div>

---

## 📌 Project Overview

This hands-on DevOps project focuses on designing, deploying, and configuring a centralized infrastructure monitoring solution using **Zabbix**.

A dedicated Zabbix monitoring server (`zabbix01`), integrated with a MySQL/MariaDB database and the Zabbix Web Interface, monitors five virtual machines in a multi-tier VProfile environment.

The solution helps engineers move from reactive troubleshooting to **proactive infrastructure management** through centralized visibility, automated host registration, continuous metric collection, and real-time failure detection.

## 🎯 Project Objectives

- Build a centralized monitoring platform using Zabbix.
- Monitor all servers across a multi-tier application environment.
- Collect system metrics using Zabbix Agents with active and passive checks.
- Automate server onboarding using Zabbix Auto Registration.
- Standardize monitoring through predefined templates.
- Monitor critical infrastructure and application services.
- Detect service failures and troubleshoot issues before they affect availability.

## 🏗️ Infrastructure Architecture

The monitoring server runs on the same private network as the VProfile environment. Zabbix Agents on the monitored nodes provide host and service metrics to the central monitoring platform.

### Environment Topology

| Hostname | Tier / Role | Monitored Service |
|---|---|---|
| `zabbix01` | Central monitoring server | Zabbix Server, Web Interface, MySQL/MariaDB |
| `web01` | Web tier | Nginx |
| `app01` | Application tier | Apache Tomcat |
| `db01` | Database tier | MariaDB |
| `mc01` | Caching tier | Memcached |
| `rmq01` | Messaging tier | RabbitMQ |

### Monitoring Flow

1. Engineers access the Zabbix Web Interface.
2. The Zabbix Server processes monitoring configuration and collected data.
3. MySQL/MariaDB stores Zabbix configuration and monitoring history.
4. Zabbix Agents collect operating-system and service metrics from the five monitored nodes.
5. Auto Registration onboards eligible hosts based on their configured metadata.
6. Dashboards, triggers, and the Problems view provide centralized visibility into infrastructure health.

## 🛠️ Technologies & Tools

| Component | Technology |
|---|---|
| Monitoring platform | Zabbix Server |
| Visualization and management | Zabbix Web Interface |
| Monitoring database | MySQL / MariaDB |
| Data collection | Zabbix Agent (active and passive checks) |
| Operating systems | CentOS Stream 9 / Ubuntu |
| Virtualization | Oracle VirtualBox |
| Environment provisioning | Vagrant |
| Web service | Nginx |
| Application service | Apache Tomcat |
| Database service | MariaDB |
| Caching service | Memcached |
| Message broker | RabbitMQ |

## 📋 Prerequisites

- Linux system administration fundamentals.
- Basic networking knowledge, including IP addresses, routing, and TCP ports.
- Familiarity with multi-tier application architectures.
- Basic understanding of databases, caching systems, and message brokers.
- The VProfile multi-tier environment provisioned with Vagrant and Oracle VirtualBox.

## ⚙️ Implementation

### 1. Deploy the Zabbix Monitoring Server

Provision a dedicated VM named `zabbix01` on the same private network as the VProfile nodes.

Implementation tasks:

- Configure a static private IP address.
- Add the official Zabbix package repository.
- Install Zabbix Server, the frontend, and required agent packages.
- Install and configure MySQL/MariaDB.
- Create the Zabbix database using the required character set and collation.
- Create a dedicated database user and import the initial Zabbix schema.
- Configure database connection parameters in `zabbix_server.conf`.
- Start and enable the Zabbix Server, database, and web server services.
- Complete the frontend setup wizard and change the default administrator password.
- Configure firewall access for the required services.

### 2. Install and Configure Zabbix Agents

Deploy the Zabbix Agent on:

- `web01`
- `app01`
- `db01`
- `mc01`
- `rmq01`

Configure the agent on each node. Replace the placeholders with the actual monitoring server IP and the exact VM hostname.

```ini
Server=<ZABBIX_SERVER_IP>
ServerActive=<ZABBIX_SERVER_IP>
Hostname=<VM_HOSTNAME>
```

Start and enable the agent service. Configure the host firewall to permit TCP port `10050` from the Zabbix Server when passive checks are used.

Validate agent connectivity from the monitoring server with `zabbix_get`:

```bash
zabbix_get -s <AGENT_IP> -k agent.ping
```

A response of `1` indicates that the agent responded successfully.

### 3. Register Hosts and Apply Templates

Manually add `app01` and `db01` through the Zabbix Web Interface.

- Configure each host's Zabbix Agent interface using its IP address and port `10050`.
- Create a host group named `VProfile Servers`.
- Link the **Linux by Zabbix agent** template.
- Add the **ICMP Ping** template for network availability checks.
- Where compatible templates and service-specific credentials are configured, apply Nginx, MySQL/MariaDB, and RabbitMQ templates to their corresponding hosts.
- Verify agent availability and confirm that metrics appear in **Monitoring → Latest data**.

### 4. Configure Automated Host Registration

Use Auto Registration to onboard the remaining nodes (`web01`, `mc01`, and `rmq01`) without manually creating each host.

Set the following metadata on each applicable agent:

```ini
HostMetadata=vprofile-linux
```

Create an Auto Registration action on the Zabbix Server with a condition matching the host metadata value `vprofile-linux`.

Configure the action operations to:

1. Add the discovered host.
2. Assign it to the `VProfile Servers` host group.
3. Link the `Linux by Zabbix agent` template.

Verify that the hosts appear automatically in the Zabbix host inventory and begin sending data.

### 5. Monitor Infrastructure and Troubleshoot Failures

Use the Global view dashboard and the **Monitoring → Problems** view as the central location for infrastructure health and alerts.

Monitor:

- CPU, memory, disk, and network utilization.
- Host and ICMP availability.
- Linux system health.
- Nginx, Tomcat, MariaDB, Memcached, and RabbitMQ service health where service checks are configured.

#### Failure Simulation: Nginx

Stop Nginx on `web01`:

```bash
sudo systemctl stop nginx
```

Confirm that the configured Zabbix service check or trigger raises a problem. Restore the service:

```bash
sudo systemctl start nginx
```

Confirm that the problem clears after the service recovers and the trigger's recovery condition is met.

#### Failure Simulation: RabbitMQ

Stop RabbitMQ on `rmq01`:

```bash
sudo systemctl stop rabbitmq-server
```

Verify the corresponding alert, then restore the service:

```bash
sudo systemctl start rabbitmq-server
```

Confirm that Zabbix detects recovery.

#### Troubleshoot Time Synchronization

Investigate the **System time is out of sync** problem on affected nodes. Verify that Chrony/NTP is installed, enabled, and synchronizing with valid time sources.

On systems using Chrony:

```bash
sudo systemctl enable --now chronyd
chronyc tracking
chronyc sources -v
```

Service names can differ by Linux distribution. Verify the appropriate time synchronization service for the target operating system.

## 🔌 Network Ports

| Port | Protocol | Purpose |
|---|---|---|
| `80` | TCP | Zabbix Web Interface when served over HTTP |
| `10050` | TCP | Zabbix Agent passive checks |
| `10051` | TCP | Zabbix Server; receives active agent connections |

> **Security note:** Restrict agent and server ports to the required private network sources. Use HTTPS for the web interface in a production deployment. If HTTPS is enabled, allow TCP port `443` instead of exposing HTTP publicly.

## ✅ Acceptance Criteria & Validation

| Validation | Expected result |
|---|---|
| Zabbix Server | Running and accessible |
| Database integration | Zabbix connects successfully to MySQL/MariaDB |
| Web Interface | Setup completed and dashboard accessible |
| Environment coverage | All five monitored nodes are registered |
| Agent availability | Agents are reachable and metrics are collected |
| Linux template | Linked to all five monitored hosts |
| Auto Registration | At least one host is onboarded automatically |
| Nginx failure | A problem is raised when the configured check detects failure |
| RabbitMQ failure | A problem is raised when the configured check detects failure |
| Service recovery | Problems resolve when recovery conditions are satisfied |
| Time synchronization | Time drift is corrected and the alert clears |

## 📸 Project Screenshots

Add screenshots captured from your own Zabbix environment to the `docs/images/` directory. Replace the filenames below with your actual screenshots as needed.

| Screenshot | Description |
|---|---|
| `zabbix-dashboard.png` | Global monitoring dashboard |
| `monitored-hosts.png` | Registered VProfile hosts |
| `latest-data.png` | Latest collected metrics |
| `auto-registration.png` | Auto Registration configuration or discovered hosts |
| `zabbix-problems.png` | Active problems and alerts |
| `service-monitoring.png` | Nginx and RabbitMQ service monitoring |

<!-- Uncomment these image links after adding your screenshots.
### Global Dashboard
![Zabbix Global Dashboard](docs/images/zabbix-dashboard.png)

### Monitored Hosts
![Monitored Hosts](docs/images/monitored-hosts.png)

### Latest Data
![Latest Data](docs/images/latest-data.png)

### Auto Registration
![Auto Registration](docs/images/auto-registration.png)

### Problems and Alerts
![Zabbix Problems](docs/images/zabbix-problems.png)

### Service Monitoring
![Service Monitoring](docs/images/service-monitoring.png)
-->

## 💡 Key Learning Outcomes

Through this project, I developed practical experience in:

- Designing a centralized infrastructure monitoring architecture.
- Deploying Zabbix Server and integrating it with MySQL/MariaDB.
- Installing and configuring Zabbix Agents on Linux servers.
- Understanding active and passive monitoring checks.
- Registering hosts and organizing infrastructure with host groups.
- Applying templates for consistent metric collection.
- Automating host onboarding using Auto Registration.
- Monitoring Linux resources and critical application services.
- Configuring and validating service availability checks and triggers.
- Detecting failures and troubleshooting infrastructure issues.
- Investigating time synchronization problems.
- Improving service reliability through proactive monitoring.

## 🏁 Project Outcome

This project demonstrates a centralized Zabbix monitoring solution for a multi-tier application environment. It brings infrastructure metrics and service health into one monitoring platform, automates host onboarding, and validates failure detection and recovery for critical services.

The result is a practical foundation for proactive infrastructure operations, faster troubleshooting, and improved visibility across application infrastructure.

---

## 👨‍💻 Author

**DevOps Engineer**

Interested in Linux Administration, Infrastructure Automation, Monitoring, Cloud Technologies, and DevOps Engineering.

<div align="center">

### 🚀 Automate. Monitor. Detect. Troubleshoot. Improve.

</div>
