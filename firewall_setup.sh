#!/bin/bash

# Basic Firewall Setup Script
# This script sets up a basic firewall with internal/external zones, NAT, and logging

# Flush all existing rules and set default policies
echo "[*] Flushing existing rules and setting default policies..."
iptables -F
ip6tables -F

# Set default policies to DROP
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT

# Allow all traffic on loopback interface
iptables -A INPUT -i lo -j ACCEPT
iptables -A OUTPUT -o lo -j ACCEPT

# Allow established and related connections
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

echo "[*] Setting up network zones..."
# Define network interfaces (modify these according to your setup)
INTERNAL_IFACE="Ethernet"    # Internal network interface (VirtualBox Host-Only)
EXTERNAL_IFACE="Wi-Fi"       # External network interface (Wi-Fi)
INTERNAL_NET="192.168.56.0/24"  # Internal network range (VirtualBox network)
# Enable IP forwarding
echo 1 > /proc/sys/net/ipv4/ip_forward

# Configure NAT (Network Address Translation)
echo "[*] Configuring NAT..."
iptables -t nat -A POSTROUTING -o $EXTERNAL_IFACE -j MASQUERADE
iptables -A FORWARD -i $INTERNAL_IFACE -o $EXTERNAL_IFACE -j ACCEPT
iptables -A FORWARD -i $EXTERNAL_IFACE -o $INTERNAL_IFACE -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# Basic security rules
echo "[*] Setting up basic security rules..."
# Allow SSH (modify IP range as needed)
iptables -A INPUT -p tcp --dport 22 -s $INTERNAL_NET -j ACCEPT

# Allow ICMP (ping)
iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT

# Logging
# Create a custom chain for logging
echo "[*] Setting up logging..."
iptables -N LOGGING
iptables -A INPUT -j LOGGING
iptables -A FORWARD -j LOGGING

# Log dropped packets
iptables -A LOGGING -m limit --limit 2/min -j LOG --log-prefix "IPTables-Dropped: " --log-level 4
iptables -A LOGGING -j DROP

# Save rules (this might vary based on your distribution)
echo "[*] Saving rules..."
if command -v iptables-save >/dev/null 2>&1 && [ -d /etc/iptables ]; then
    iptables-save > /etc/iptables/rules.v4
    ip6tables-save > /etc/iptables/rules.v6
fi

echo "[+] Firewall setup complete!"
echo "[!] Don't forget to:"
echo "    1. Update the network interfaces (INTERNAL_IFACE, EXTERNAL_IFACE)"
echo "    2. Adjust the internal network range (INTERNAL_NET)"
echo "    3. Review and modify the allowed services/ports"

echo "\nTo monitor logs, use: journalctl -k -f | grep IPTables"
