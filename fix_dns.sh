#!/bin/bash
echo "=== Fixing WSL DNS Issues ==="

# Create resolv.conf if it doesn't exist
if [ ! -f /etc/resolv.conf ]; then
    echo "Creating /etc/resolv.conf..."
    sudo tee /etc/resolv.conf > /dev/null <<EOF
nameserver 8.8.8.8
nameserver 8.8.4.4
nameserver 1.1.1.1
search .
EOF
else
    echo "/etc/resolv.conf already exists, updating..."
    sudo tee /etc/resolv.conf > /dev/null <<EOF
nameserver 8.8.8.8
nameserver 8.8.4.4
nameserver 1.1.1.1
search .
EOF
fi

# Make it immutable
echo "Making /etc/resolv.conf immutable..."
sudo chattr +i /etc/resolv.conf 2>/dev/null || echo "chattr not available, continuing..."

# Create wsl.conf to prevent auto-generation
echo "Configuring WSL to not overwrite DNS..."
sudo mkdir -p /etc
sudo tee /etc/wsl.conf > /dev/null <<EOF
[network]
generateResolvConf = false
EOF

echo "=== Testing DNS ==="
ping -c 2 google.com
ping -c 2 registry.terraform.io

echo "=== Fix Complete ==="
