#!/bin/bash
# SSH Server Setup for Mac Mini
# Enables Remote Login and prepares Mac for SSH connections
# Run: bash setup-ssh-server.sh

set -e

echo "SSH Server Setup for Mac Mini"
echo "=============================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check if running on macOS
if [[ "$(uname)" != "Darwin" ]]; then
    echo -e "${RED}Error: This script is for macOS only${NC}"
    exit 1
fi

echo "This script will:"
echo "  1. Enable Remote Login (SSH)"
echo "  2. Display your IP address"
echo "  3. Configure SSH for security"
echo "  4. Test the SSH connection locally"
echo ""

read -p "Continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled"
    exit 0
fi

echo ""
echo -e "${GREEN}Step 1: Enabling Remote Login${NC}"
echo ""

# Try to enable SSH via systemsetup
if sudo systemsetup -setremotelogin on 2>/dev/null; then
    echo -e "${GREEN}Remote Login enabled successfully${NC}"
else
    echo -e "${YELLOW}Could not enable Remote Login via command line${NC}"
    echo "Please enable manually:"
    echo "  1. Open System Settings"
    echo "  2. Go to General > Sharing"
    echo "  3. Toggle on 'Remote Login'"
    echo ""
    read -p "Press Enter after enabling Remote Login manually..."
fi

echo ""
echo -e "${GREEN}Step 2: Checking SSH Status${NC}"
echo ""

# Verify SSH is running
if sudo systemsetup -getremotelogin 2>/dev/null | grep -q "On"; then
    echo -e "${GREEN}SSH is running${NC}"
else
    echo -e "${RED}SSH is not running. Please enable it manually.${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}Step 3: Network Information${NC}"
echo ""

# Get IP addresses
echo "Your Mac Mini can be accessed at these addresses:"
echo ""

# Wi-Fi IP
WIFI_IP=$(ipconfig getifaddr en0 2>/dev/null)
if [ -n "$WIFI_IP" ]; then
    echo -e "  Wi-Fi:     ${GREEN}$WIFI_IP${NC}"
fi

# Ethernet IP
ETH_IP=$(ipconfig getifaddr en1 2>/dev/null)
if [ -n "$ETH_IP" ]; then
    echo -e "  Ethernet:  ${GREEN}$ETH_IP${NC}"
fi

# Determine primary IP
if [ -n "$ETH_IP" ]; then
    PRIMARY_IP="$ETH_IP"
    CONNECTION="Ethernet"
elif [ -n "$WIFI_IP" ]; then
    PRIMARY_IP="$WIFI_IP"
    CONNECTION="Wi-Fi"
else
    echo -e "${RED}No network connection found${NC}"
    exit 1
fi

echo ""
echo -e "Primary connection: ${GREEN}$CONNECTION${NC}"
echo -e "Use this IP for SSH: ${GREEN}$PRIMARY_IP${NC}"

# Get username
CURRENT_USER=$(whoami)
echo ""
echo -e "Your username: ${GREEN}$CURRENT_USER${NC}"
echo ""
echo -e "${YELLOW}Save this information for the client setup!${NC}"

echo ""
echo -e "${GREEN}Step 4: Testing SSH Locally${NC}"
echo ""

echo "Testing local SSH connection..."
if ssh -o BatchMode=yes -o ConnectTimeout=5 localhost exit 2>/dev/null; then
    echo -e "${GREEN}SSH is working correctly${NC}"
else
    echo -e "${YELLOW}Local SSH test requires password${NC}"
    echo "This is normal - SSH keys will be set up by the client"
fi

echo ""
echo -e "${GREEN}Step 5: SSH Configuration${NC}"
echo ""

# Create .ssh directory if it doesn't exist
mkdir -p ~/.ssh
chmod 700 ~/.ssh

# Create or update authorized_keys file
touch ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys

echo "SSH directory prepared for key-based authentication"

echo ""
echo -e "${GREEN}Step 6: Security Recommendations${NC}"
echo ""

echo "Consider these security improvements:"
echo ""
echo "1. Set up a static IP address:"
echo "   System Settings > Network > Details > TCP/IP > Configure IPv4: Manually"
echo ""
echo "2. Enable Firewall:"
echo "   System Settings > Network > Firewall > Enable"
echo ""
echo "3. Limit SSH access to specific users:"
echo "   System Settings > General > Sharing > Remote Login > Only these users"
echo ""
echo "4. After SSH keys are working, disable password authentication:"
echo "   sudo nano /etc/ssh/sshd_config"
echo "   Set: PasswordAuthentication no"
echo ""

echo ""
echo -e "${GREEN}Setup Complete!${NC}"
echo ""
echo "========================================="
echo "CONNECTION INFORMATION"
echo "========================================="
echo ""
echo -e "IP Address:  ${GREEN}$PRIMARY_IP${NC}"
echo -e "Username:    ${GREEN}$CURRENT_USER${NC}"
echo -e "Port:        ${GREEN}22${NC} (default)"
echo ""
echo "Next steps:"
echo ""
echo "1. On your MacBook, run:"
echo "   bash setup-ssh-client.sh"
echo ""
echo "2. Enter the following when prompted:"
echo "   Server IP: $PRIMARY_IP"
echo "   Username:  $CURRENT_USER"
echo ""
echo "3. Test connection from MacBook:"
echo "   ssh $CURRENT_USER@$PRIMARY_IP"
echo ""

# Save connection info to file
cat > ~/ssh-server-info.txt << EOF
SSH Server Configuration
========================

Date: $(date)
IP Address: $PRIMARY_IP
Username: $CURRENT_USER
Connection: $CONNECTION

Client Connection Command:
ssh $CURRENT_USER@$PRIMARY_IP

This file can be deleted after client setup is complete.
EOF

echo "Connection info saved to: ~/ssh-server-info.txt"
echo ""
