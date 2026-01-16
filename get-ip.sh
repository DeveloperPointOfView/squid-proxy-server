#!/bin/bash

# Get Server IP Address Script

echo "=========================================="
echo "   Proxy Server Network Information"
echo "=========================================="
echo ""

# Detect OS and get IP
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "🖥️  macOS detected"
    echo ""
    
    # Try to get WiFi IP
    WIFI_IP=$(ipconfig getifaddr en0 2>/dev/null)
    ETHERNET_IP=$(ipconfig getifaddr en1 2>/dev/null)
    
    if [ ! -z "$WIFI_IP" ]; then
        echo "📡 Wi-Fi IP Address: $WIFI_IP"
        SERVER_IP=$WIFI_IP
    fi
    
    if [ ! -z "$ETHERNET_IP" ]; then
        echo "🔌 Ethernet IP Address: $ETHERNET_IP"
        SERVER_IP=$ETHERNET_IP
    fi
    
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    echo "🐧 Linux detected"
    echo ""
    
    # Get primary IP
    SERVER_IP=$(hostname -I | awk '{print $1}')
    echo "🌐 Server IP Address: $SERVER_IP"
else
    echo "❓ Unknown OS"
    echo "Please find your IP manually:"
    echo "  macOS: ipconfig getifaddr en0"
    echo "  Linux: hostname -I"
    exit 1
fi

if [ -z "$SERVER_IP" ]; then
    echo "❌ Could not detect IP address"
    echo "Please check your network connection"
    exit 1
fi

echo ""
echo "=========================================="
echo "   Configuration Instructions"
echo "=========================================="
echo ""
echo "📱 Configure client devices with:"
echo ""
echo "   Proxy Server: $SERVER_IP"
echo "   Port: 3128"
echo ""
echo "🧪 Test from another device:"
echo "   curl -x http://$SERVER_IP:3128 https://www.google.com"
echo ""
echo "🔐 With authentication:"
echo "   curl -x http://username:password@$SERVER_IP:3128 https://www.google.com"
echo ""
echo "📊 Access monitoring:"
echo "   Dashboard: http://$SERVER_IP:8080"
echo ""
echo "=========================================="
echo ""

# Check if Docker is running
if docker ps >/dev/null 2>&1; then
    echo "✅ Docker is running"
    
    # Check if containers are up
    if docker ps | grep -q squid-proxy; then
        echo "✅ Squid proxy is running"
        
        # Check port binding
        PORT_INFO=$(docker ps | grep squid-proxy | grep -o '0.0.0.0:[0-9]*->3128')
        if [ ! -z "$PORT_INFO" ]; then
            echo "✅ Proxy is accessible from network"
            echo "   $PORT_INFO"
        else
            echo "⚠️  Proxy might only be accessible locally"
            echo "   Run: docker-compose down && docker-compose up -d"
        fi
    else
        echo "❌ Squid proxy is not running"
        echo "   Run: docker-compose up -d"
    fi
else
    echo "❌ Docker is not running"
    echo "   Please start Docker first"
fi

echo ""
echo "📄 For detailed instructions, see: NETWORK_ACCESS.md"
echo ""
