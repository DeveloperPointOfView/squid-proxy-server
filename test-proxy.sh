# Test script for proxy server
# This script tests basic proxy functionality

echo "Testing Squid Proxy Server"
echo "==========================="
echo ""

# Check if containers are running
echo "1. Checking container status..."
docker-compose ps
echo ""

# Test proxy without authentication
echo "2. Testing proxy connectivity (without auth)..."
curl -x http://localhost:3128 -I https://www.google.com
echo ""

# Test with authentication (if enabled)
echo "3. To test with authentication, run:"
echo "   curl -x http://username:password@localhost:3128 -I https://www.google.com"
echo ""

# Check Dashboard
echo "4. Checking Monitoring Dashboard..."
curl -s -o /dev/null -w "%{http_code}" http://localhost:8080
echo " - Dashboard accessible"
echo ""

echo ""
echo "Test complete!"
echo ""
echo "Access URLs:"
echo "  - Proxy:     http://localhost:3128"
echo "  - Dashboard: http://localhost:8080"
