# Squid Proxy Server with Real-time Monitoring

A complete Docker-based proxy server setup using Squid with a real-time web dashboard for monitoring.

## Features

- **Squid Proxy Server** - Full-featured HTTP/HTTPS proxy
- **Authentication Support** - Optional user authentication
- **Real-time Dashboard** - Beautiful web-based analytics with filtering
- **Docker-based** - Easy deployment and management
- **Comprehensive Logging** - Detailed access and cache logs
- **Performance Tuning** - Optimized configuration for production use
- **Health Checks** - Automatic service health monitoring

## Architecture

```
┌─────────────┐     ┌──────────────┐     ┌────────────────┐
│   Clients   │────▶│ Squid Proxy  │────▶│   Internet     │
└─────────────┘     └──────────────┘     └────────────────┘
                           │
                           ▼
                    ┌──────────────┐
                    │  Access Logs │
                    └──────────────┘
                           │
                           ▼
                    ┌──────────────┐     ┌────────────────┐
                    │   GoAccess   │────▶│  Nginx Web UI  │
                    └──────────────┘     └────────────────┘
```

## Quick Start

### Prerequisites

- Docker
- Docker Compose
- (Optional) htpasswd for authentication

### Installation

1. **Clone or download this repository**

2. **Run the setup script**:

   ```bash
   chmod +x setup.sh
   ./setup.sh
   ```

3. **Access the services**:
   - Proxy: `http://localhost:3128`
   - Monitoring Dashboard: `http://localhost:8080` (Real-time analytics)

### Manual Setup

1. **Copy environment file**:

   ```bash
   cp .env.example .env
   ```

2. **Edit .env file** with your configuration:

   ```bash
   nano .env
   ```

3. **(Optional) Enable authentication**:

   ```bash
   # Create user
   htpasswd -c squid/passwords username
   
   # Uncomment authentication lines in squid/squid.conf
   # - auth_param lines
   # - acl authenticated line
   # - http_access allow authenticated line
   ```

4. **Start services**:

   ```bash
   docker-compose up -d
   ```

## Usage

### Configure Client to Use Proxy

#### 🌐 Network Access from Other Devices

The proxy is configured to accept connections from any device on your local network!

**Find your server's IP address:**

```bash
./get-ip.sh
```

**Configure any device on your network:**

- Server IP: Use the IP from `get-ip.sh` (e.g., `192.168.1.100`)
- Port: `3128`

📖 **See [NETWORK_ACCESS.md](NETWORK_ACCESS.md) for detailed instructions on configuring:**

- Mobile devices (iOS/Android)
- Other computers (Windows/Mac/Linux)
- Browsers on any device
- Security and monitoring

#### Browser Configuration (Local Machine)

**Firefox**:

1. Settings → Network Settings → Manual proxy configuration
2. HTTP Proxy: `localhost` or `your-server-ip`
3. Port: `3128`
4. Check "Use this proxy server for all protocols"

**Chrome/Edge**:

```bash
# Linux/Mac
google-chrome --proxy-server="http://localhost:3128"

# Windows
chrome.exe --proxy-server="http://localhost:3128"
```

#### System-wide Proxy (Linux/Mac)

```bash
export http_proxy="http://localhost:3128"
export https_proxy="http://localhost:3128"
export HTTP_PROXY="http://localhost:3128"
export HTTPS_PROXY="http://localhost:3128"
```

With authentication:

```bash
export http_proxy="http://username:password@localhost:3128"
export https_proxy="http://username:password@localhost:3128"
```

#### Application Configuration

**curl**:

```bash
curl -x http://localhost:3128 https://example.com

# With authentication
curl -x http://username:password@localhost:3128 https://example.com
```

**wget**:

```bash
wget -e use_proxy=yes -e http_proxy=localhost:3128 https://example.com
```

**Python requests**:

```python
import requests

proxies = {
    'http': 'http://localhost:3128',
    'https': 'http://localhost:3128',
}

response = requests.get('https://example.com', proxies=proxies)
```

## Monitoring

### Real-Time Web Dashboard (GoAccess)

1. **Access the monitoring dashboard** at `http://localhost:8080`
2. View real-time statistics including:
   - **Unique visitors** by IP address
   - **Requested files** and URLs
   - **Static requests** (CSS, JS, images)
   - **HTTP status codes** distribution
   - **Top visitor IPs** and their activity
   - **Operating systems** and browsers
   - **Bandwidth usage** per visitor
   - **Time distribution** of requests
   - **Geographic location** of visitors

The dashboard updates automatically in real-time as requests come through the proxy!

**Features:**

- 📊 Beautiful, responsive web interface
- 🔄 Real-time updates (no refresh needed)
- 📈 Traffic analysis and statistics
- 🌍 Visitor location tracking
- 📱 Mobile-friendly dashboard
- 💾 No database required

### Access Your Dashboard from Network

From any device on your network, visit:

```
http://YOUR-SERVER-IP:8080
```

For example: `http://192.168.1.26:8080`

### Log Access

View real-time logs:

```bash
# All services
docker-compose logs -f

# Squid only
docker-compose logs -f squid

# Access logs
docker exec squid-proxy tail -f /var/log/squid/access.log

# Cache logs
docker exec squid-proxy tail -f /var/log/squid/cache.log
```

## Configuration

### Squid Configuration

Edit `squid/squid.conf` for advanced configuration:

- **Cache size**: Modify `cache_dir` directive
- **Memory cache**: Adjust `cache_mem`
- **ACLs**: Add custom access control lists
- **SSL Bumping**: Uncomment SSL bump section for HTTPS inspection
- **Authentication**: Uncomment auth_param sections

After changes, restart Squid:

```bash
docker-compose restart squid
```

### Port Configuration

Edit `.env` file:

```bash
PROXY_PORT=3128  # Change to desired port
```

Or edit `docker-compose.yml` directly.

### Add More Users

```bash
# Add additional users to password file
htpasswd squid/passwords newuser

# Restart Squid
docker-compose restart squid
```

## Management Commands

### Start services

```bash
docker-compose up -d
```

### Stop services

```bash
docker-compose down
```

### Restart specific service

```bash
docker-compose restart squid
```

### View service status

```bash
docker-compose ps
```

### Check Squid configuration

```bash
docker exec squid-proxy squid -k parse
```

### Reconfigure Squid (reload config)

```bash
docker exec squid-proxy squid -k reconfigure
```

### Clear cache

```bash
docker-compose down
docker volume rm proxy_setup_squid-cache
docker-compose up -d
```

## Troubleshooting

### Proxy not accessible

1. Check if services are running:

   ```bash
   docker-compose ps
   ```

2. Check Squid logs:

   ```bash
   docker-compose logs squid
   ```

3. Verify port is accessible:

   ```bash
   netstat -an | grep 3128
   ```

### Authentication not working

1. Verify password file exists:

   ```bash
   cat squid/passwords
   ```

2. Check authentication is enabled in `squid/squid.conf`:
   - auth_param lines should be uncommented
   - `acl authenticated proxy_auth REQUIRED` should be uncommented
   - `http_access allow authenticated` should be uncommented

3. Restart Squid after changes:

   ```bash
   docker-compose restart squid
   ```

### Grafana not showing data

1. Check if Prometheus is scraping:
   - Go to `http://localhost:9090/targets`
   - Verify squid-exporter target is UP

2. Check datasource in Grafana:
   - Configuration → Data Sources → Prometheus
   - Test connection

3. Restart services:

   ```bash
   docker-compose restart
   ```

### High memory usage

Adjust cache memory in `squid/squid.conf`:

```
cache_mem 128 MB  # Reduce from 256 MB
```

### Cache not working

1. Check cache directory permissions:

   ```bash
   docker exec squid-proxy ls -la /var/spool/squid
   ```

2. Reinitialize cache:

   ```bash
   docker exec squid-proxy squid -z
   docker-compose restart squid
   ```

## Security Considerations

1. **Change default credentials**: Change Grafana admin password immediately
2. **Enable authentication**: Always use authentication in production
3. **Firewall rules**: Restrict proxy access to trusted networks
4. **HTTPS**: Consider putting Grafana/Prometheus behind HTTPS
5. **Regular updates**: Keep Docker images updated
6. **Log monitoring**: Regularly check logs for suspicious activity

## Performance Tuning

### For high traffic

Edit `squid/squid.conf`:

```
# Increase cache size
cache_dir ufs /var/spool/squid 50000 16 256
cache_mem 512 MB

# Increase file descriptors
max_filedescriptors 8192

# Adjust connection limits
client_lifetime 2 days
```

### For low memory systems

```
cache_mem 64 MB
cache_dir ufs /var/spool/squid 5000 16 256
```

## Backup

### Backup configuration

```bash
tar -czf squid-backup.tar.gz squid/ monitoring/ docker-compose.yml .env
```

### Restore configuration

```bash
tar -xzf squid-backup.tar.gz
docker-compose up -d
```

## Advanced Features

### SSL Bumping (HTTPS Inspection)

1. Generate SSL certificate:

   ```bash
   mkdir -p squid/ssl
   openssl req -new -newkey rsa:2048 -days 365 -nodes -x509 \
     -keyout squid/ssl/squid.pem -out squid/ssl/squid.pem
   ```

2. Uncomment SSL bump section in `squid/squid.conf`

3. Initialize SSL database:

   ```bash
   docker exec squid-proxy /usr/lib/squid/ssl_crtd -c -s /var/lib/ssl_db
   ```

4. Restart Squid

### Parent Proxy (Chaining)

Add to `squid/squid.conf`:

```
cache_peer parent.proxy.com parent 8080 0 no-query default
never_direct allow all
```

## License

This configuration is provided as-is for educational and production use.

## Support

For issues and questions:

- Check logs: `docker-compose logs`
- Squid documentation: <http://www.squid-cache.org/Doc/>
- Prometheus: <https://prometheus.io/docs/>
- Grafana: <https://grafana.com/docs/>

## Contributing

Feel free to submit issues and enhancement requests!
