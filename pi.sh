#!/bin/bash

# Exit on any error
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}🚀 Starting Raspberry Pi setup with Tailscale exit node configuration${NC}"

# Check for auth key argument
# if [ -z "$1" ]; then
#     echo -e "${RED}❌ Error: Tailscale auth key is required${NC}"
#     echo -e "${YELLOW}Usage: $0 <tailscale-auth-key>${NC}"
#     echo -e "${YELLOW}Example: $0 tskey-auth-xxxxxxxxxxxxx${NC}"
#     exit 1
# fi

# TAILSCALE_AUTH_KEY="$1"

# Update and upgrade all packages
echo -e "${YELLOW}📦 Updating package lists and upgrading installed packages...${NC}"
sudo apt update
sudo apt upgrade -y
sudo apt autoremove -y
echo -e "${GREEN}✅ Package updates complete${NC}"

# Install Tailscale
echo -e "${YELLOW}🔧 Installing Tailscale...${NC}"
curl -fsSL https://tailscale.com/install.sh | sh
echo -e "${GREEN}✅ Tailscale installed${NC}"

# Enable IP forwarding using sysctl.d
echo -e "${YELLOW}🌐 Enabling IP forwarding...${NC}"
echo 'net.ipv4.ip_forward = 1' | sudo tee /etc/sysctl.d/99-tailscale.conf
echo 'net.ipv6.conf.all.forwarding = 1' | sudo tee -a /etc/sysctl.d/99-tailscale.conf
sudo sysctl -p /etc/sysctl.d/99-tailscale.conf
echo -e "${GREEN}✅ IP forwarding enabled${NC}"

# Start Tailscale and advertise as exit node
echo -e "${YELLOW}🔌 Starting Tailscale and advertising as exit node...${NC}"
sudo tailscale up --authkey="$TAILSCALE_AUTH_KEY" --advertise-exit-node --accept-routes
echo -e "${GREEN}✅ Tailscale started and advertising as exit node${NC}"

# Enable Tailscale to start on boot
echo -e "${YELLOW}⚙️  Enabling Tailscale service on startup...${NC}"
sudo systemctl enable tailscaled
echo -e "${GREEN}✅ Tailscale service enabled on startup${NC}"

# Display Tailscale status
echo -e "${YELLOW}📊 Tailscale status:${NC}"
sudo tailscale status

echo -e "${GREEN}🎉 Setup complete!${NC}"
echo -e "${GREEN}🔄 Tailscale will automatically start on system boot${NC}"