FROM debian:bullseye-slim

# Install necessary packages
RUN apt-get update && \
    apt-get install -y keepalived nginx procps curl && \
    rm -rf /var/lib/apt/lists/*

# Copy keepalived health check script
COPY check_nginx.sh /usr/local/bin/check_nginx.sh
RUN chmod +x /usr/local/bin/check_nginx.sh

# Expose Nginx port
EXPOSE 80

# Start services. Keepalived runs in foreground to keep container alive.
CMD service nginx start; keepalived --dont-fork --dump-conf --log-console --log-detail
