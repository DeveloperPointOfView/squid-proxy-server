#!/bin/bash

# Squid Proxy Setup Script
# This script initializes the proxy server with optional authentication

set -e

echo "======================================"
echo "  Squid Proxy Server Setup"
echo "======================================"
echo ""

# Create .env file if it doesn't exist
if [ ! -f .env ]; then
    echo "Creating .env file from template..."
    cp .env.example .env
    echo "✓ .env file created. Please edit it with your configuration."
fi

# Ask if user wants to enable authentication
echo ""
read -p "Do you want to enable proxy authentication? (y/n): " enable_auth

if [ "$enable_auth" = "y" ] || [ "$enable_auth" = "Y" ]; then
    echo ""
    echo "Setting up authentication..."
    
    # Check if htpasswd is available
    if ! command -v htpasswd &> /dev/null; then
        echo "htpasswd not found. Installing apache2-utils..."
        if [[ "$OSTYPE" == "darwin"* ]]; then
            brew install httpd
        elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
            sudo apt-get update && sudo apt-get install -y apache2-utils
        fi
    fi
    
    read -p "Enter username for proxy authentication: " username
    
    # Create password file
    htpasswd -c squid/passwords "$username"
    
    # Uncomment authentication lines in squid.conf
    sed -i.bak 's/# auth_param/auth_param/g' squid/squid.conf
    sed -i.bak 's/# acl authenticated/acl authenticated/g' squid/squid.conf
    sed -i.bak 's/# http_access allow authenticated/http_access allow authenticated/g' squid/squid.conf
    
    echo "✓ Authentication enabled for user: $username"
else
    echo "Skipping authentication setup."
fi

echo ""
echo "======================================"
echo "  Building and starting containers..."
echo "======================================"
echo ""

# Build and start containers
docker-compose up -d --build

echo ""
echo "======================================"
echo "  Setup Complete!"
echo "======================================"
echo ""
echo "Services running:"
echo "  - Squid Proxy:    http://localhost:3128"
echo "  - Dashboard:      http://localhost:8080"
echo ""
echo "Dashboard features:"
echo "  - Real-time log viewing"
echo "  - Time-based filtering"
echo "  - Search and status filters"
echo ""
echo "To view logs:"
echo "  docker-compose logs -f squid"
echo ""
echo "To stop services:"
echo "  docker-compose down"
echo ""
echo "To add more users:"
echo "  htpasswd squid/passwords <username>"
echo "  docker-compose restart squid"
echo ""
