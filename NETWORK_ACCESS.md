# Network Access Guide for Squid Proxy

## 🌐 Accessing Proxy from Other Devices on Your Network

Your proxy is now configured to accept connections from any device on your local network!

### 1. Find Your Server's IP Address

**On macOS:**

```bash
ipconfig getifaddr en0    # Wi-Fi
# or
ipconfig getifaddr en1    # Ethernet
```

**On Linux:**

```bash
hostname -I
# or
ip addr show
```

**Example output:** `192.168.1.100`

### 2. Configure Client Devices

#### 📱 Mobile Devices (iOS/Android)

**iOS:**

1. Settings → Wi-Fi
2. Tap the (i) icon next to your network
3. Scroll to "HTTP Proxy" → Manual
4. Server: `192.168.1.100` (your server IP)
5. Port: `3128`
6. Authentication: OFF (or add username/password if enabled)

**Android:**

1. Settings → Wi-Fi
2. Long-press your network → Modify Network
3. Advanced Options → Proxy: Manual
4. Proxy hostname: `192.168.1.100`
5. Proxy port: `3128`

#### 💻 Desktop/Laptop

**Windows:**

1. Settings → Network & Internet → Proxy
2. Manual proxy setup → ON
3. Address: `192.168.1.100`
4. Port: `3128`

**macOS:**

1. System Preferences → Network
2. Select your connection → Advanced
3. Proxies tab
4. Check "Web Proxy (HTTP)" and "Secure Web Proxy (HTTPS)"
5. Server: `192.168.1.100`, Port: `3128`

**Linux:**

```bash
export http_proxy="http://192.168.1.100:3128"
export https_proxy="http://192.168.1.100:3128"
export HTTP_PROXY="http://192.168.1.100:3128"
export HTTPS_PROXY="http://192.168.1.100:3128"
```

#### 🌐 Browsers

**Firefox:**

1. Settings → Network Settings
2. Manual proxy configuration
3. HTTP Proxy: `192.168.1.100`, Port: `3128`
4. Check "Use this proxy server for all protocols"

**Chrome/Edge:**

```bash
# Launch with proxy
chrome --proxy-server="http://192.168.1.100:3128"
```

### 3. Test Connection from Client Device

```bash
# From any device on the network
curl -x http://192.168.1.100:3128 https://www.google.com

# With authentication
curl -x http://username:password@192.168.1.100:3128 https://www.google.com
```

### 4. With Authentication

If authentication is enabled:

- **Mobile:** Enter username/password in proxy settings
- **Desktop:** Use format `http://username:password@192.168.1.100:3128`
- **Browser:** Will prompt for credentials on first connection

## 🔒 Security Recommendations

### 1. Enable Authentication (Highly Recommended)

```bash
./setup.sh  # Will prompt for authentication setup
```

### 2. Firewall Rules

```bash
# macOS - Allow only local network
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --add /usr/local/bin/docker

# Linux - UFW
sudo ufw allow from 192.168.1.0/24 to any port 3128
```

### 3. Restrict by IP Range

Edit `squid/squid.conf` to limit access:

```
# Only allow specific IP range
acl allowed_network src 192.168.1.0/24
http_access allow allowed_network

# Or specific devices
acl allowed_devices src 192.168.1.10 192.168.1.20 192.168.1.30
http_access allow allowed_devices
```

Then restart: `docker-compose restart squid`

### 4. Monitor Usage

Watch who's using the proxy:

```bash
# Real-time access logs
docker exec squid-proxy tail -f /var/log/squid/access.log

# Check Grafana dashboard
http://your-server-ip:3000
```

## 🚫 Blocking Specific Devices

Add to `squid/squid.conf`:

```
# Block specific IP
acl blocked_ip src 192.168.1.99
http_access deny blocked_ip
```

## 📊 Viewing Connected Clients

Check Grafana at `http://192.168.1.100:3000` to see:

- Request rates per client
- Bandwidth usage
- Cache efficiency
- Active connections

## 🔍 Troubleshooting Network Access

### Cannot Connect from Other Devices

1. **Check firewall:**

   ```bash
   # macOS
   sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate
   
   # Linux
   sudo ufw status
   ```

2. **Verify proxy is listening on all interfaces:**

   ```bash
   docker exec squid-proxy netstat -tlnp | grep 3128
   # Should show 0.0.0.0:3128
   ```

3. **Test connectivity:**

   ```bash
   # From client device
   telnet 192.168.1.100 3128
   # Should connect
   ```

4. **Check docker port binding:**

   ```bash
   docker ps | grep squid
   # Should show 0.0.0.0:3128->3128/tcp
   ```

5. **Verify network accessibility:**

   ```bash
   # From another device
   ping 192.168.1.100
   ```

### Connection Refused

- Ensure Docker is running: `docker-compose ps`
- Check squid logs: `docker-compose logs squid`
- Verify ACLs in squid.conf allow your network range

### Authentication Issues

1. Check password file exists: `cat squid/passwords`
2. Verify auth lines are uncommented in squid.conf
3. Restart squid: `docker-compose restart squid`

## 📱 Example: Setting Up Family Devices

```bash
# 1. Find your server IP
ipconfig getifaddr en0
# Output: 192.168.1.100

# 2. Enable authentication
./setup.sh
# Create users: dad, mom, kid1, kid2

# 3. Configure each device:
# - Dad's laptop: http://dad:password@192.168.1.100:3128
# - Mom's phone: Manual proxy 192.168.1.100:3128 (with mom/password)
# - Kid1 iPad: Manual proxy 192.168.1.100:3128 (with kid1/password)
# - Kid2 tablet: Manual proxy 192.168.1.100:3128 (with kid2/password)

# 4. Monitor usage in Grafana
open http://192.168.1.100:3000
```

## 🎯 Quick Reference Card

Print this for device setup:

```
╔════════════════════════════════════╗
║     PROXY SERVER SETTINGS          ║
╠════════════════════════════════════╣
║ Server IP: 192.168.1.100          ║
║ Port: 3128                         ║
║ Username: _____________           ║
║ Password: _____________           ║
╠════════════════════════════════════╣
║ Monitoring: :3000                  ║
╚════════════════════════════════════╝
```

## 🔄 Restart After Configuration Changes

```bash
docker-compose restart squid
```
