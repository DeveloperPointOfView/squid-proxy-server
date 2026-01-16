FROM ubuntu:22.04

# Install Squid and dependencies
RUN apt-get update && apt-get install -y \
    squid \
    apache2-utils \
    curl \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Create necessary directories
RUN mkdir -p /var/spool/squid /var/log/squid /etc/squid

# Set proper permissions
RUN chown -R proxy:proxy /var/spool/squid /var/log/squid

# Expose proxy port
EXPOSE 3128

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=30s --retries=3 \
    CMD squidclient -h localhost -p 3128 mgr:info || exit 1

# Create entrypoint script
RUN echo '#!/bin/bash\n\
set -e\n\
# Initialize cache if needed\n\
if [ ! -d /var/spool/squid/00 ]; then\n\
  echo "Initializing Squid cache directories..."\n\
  /usr/sbin/squid -z -N\n\
fi\n\
# Start Squid\n\
echo "Starting Squid..."\n\
exec /usr/sbin/squid -N -d 1\n\
' > /usr/local/bin/start-squid.sh && chmod +x /usr/local/bin/start-squid.sh

# Start Squid with initialization
CMD ["/usr/local/bin/start-squid.sh"]
