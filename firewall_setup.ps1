# Windows Firewall Setup Script
# This script configures Windows Firewall with basic rules

# Require Administrator privileges
#Requires -RunAsAdministrator

Write-Host "[*] Configuring Windows Firewall..."

# Enable the firewall for all profiles
Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True

# Set default inbound policy to block
Set-NetFirewallProfile -Profile Domain,Public,Private -DefaultInboundAction Block

# Set default outbound policy to allow
Set-NetFirewallProfile -Profile Domain,Public,Private -DefaultOutboundAction Allow

# Allow loopback traffic
New-NetFirewallRule -DisplayName "Allow Loopback" -Direction Inbound -InterfaceAlias "Loopback Pseudo-Interface 1" -Action Allow

# Allow established connections
New-NetFirewallRule -DisplayName "Allow Established" -Direction Inbound -Action Allow -State ESTABLISHED,RELATED

# Allow ICMP (ping)
New-NetFirewallRule -DisplayName "Allow ICMPv4" -DisplayGroup "Core Networking" -Protocol ICMPv4 -IcmpType 8 -Enabled True -Action Allow

# Allow SSH (if you have OpenSSH Server installed)
# New-NetFirewallRule -DisplayName "Allow SSH" -Direction Inbound -Protocol TCP -LocalPort 22 -Action Allow

# Log dropped packets (Windows logs blocked connections by default in the Windows Firewall log)
# Enable logging for dropped packets
Set-NetFirewallProfile -Profile Domain,Public,Private -LogBlocked True -LogMaxSizeKilobytes 4096

# Display current firewall profile status
Write-Host "`n[*] Current Firewall Profiles Status:"
Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction, DefaultOutboundAction | Format-Table -AutoSize

# Display current rules
Write-Host "`n[*] Current Firewall Rules:"
Get-NetFirewallRule | Where-Object { $_.Enabled -eq 'True' -and $_.Direction -eq 'Inbound' } | 
    Select-Object DisplayName, Enabled, Direction, Action | Format-Table -AutoSize

Write-Host "`n[+] Firewall configuration complete!"
Write-Host "[!] Note: To view firewall logs, check Event Viewer -> Windows Logs -> Security"
