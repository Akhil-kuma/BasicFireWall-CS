# Basic Firewall Setup

This project provides a basic firewall configuration script that sets up network zones, NAT, and logging on a Linux system using `iptables`.

## Features

- Defines internal and external network zones
- Configures NAT for internet access
- Implements basic security rules
- Enables logging for monitoring
- Includes protection against common threats

## Prerequisites

- Linux system with `iptables` installed
- Root/administrative access
- Basic knowledge of network interfaces and IP addressing

## Configuration

Before running the script, edit the following variables in `firewall_setup.sh` to match your network setup:

```bash
INTERNAL_IFACE="eth1"        # Your internal network interface
EXTERNAL_IFACE="eth0"        # Your external (internet-facing) interface
INTERNAL_NET="192.168.1.0/24" # Your internal network range
```

## Installation

1. Make the script executable:
   ```bash
   chmod +x firewall_setup.sh
   ```

2. Run the script with root privileges:
   ```bash
   sudo ./firewall_setup.sh
   ```

## Usage

### Viewing Current Rules
```bash
sudo iptables -L -v
sudo iptables -t nat -L -v
```

### Monitoring Logs
```bash
# View kernel logs for dropped packets
journalctl -k -f | grep IPTables

# Or check system logs
grep IPTables /var/log/syslog
```

### Saving Rules Permanently
On most distributions, you'll need to install an additional package to make rules persistent across reboots:

For Debian/Ubuntu:
```bash
sudo apt install iptables-persistent
sudo netfilter-persistent save
```

For RHEL/CentOS:
```bash
sudo yum install iptables-services
sudo service iptables save
```

## Security Notes

1. Always test firewall rules before applying them to production systems
2. Consider adding more specific rules based on your needs
3. Regularly monitor logs for suspicious activity
4. Keep your system and firewall rules updated

## Customization

You can add more rules to the script as needed. For example, to allow additional services:

```bash
# Allow HTTP/HTTPS
iptables -A INPUT -p tcp --dport 80 -j ACCEPT
iptables -A INPUT -p tcp --dport 443 -j ACCEPT

# Allow DNS
iptables -A INPUT -p udp --dport 53 -j ACCEPT
```
