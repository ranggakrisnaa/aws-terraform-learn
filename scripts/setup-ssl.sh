#!/bin/bash
# SSL Setup Script for EC2 with Let's Encrypt
# Run this on EC2 instance after it's running

set -e

DOMAIN=$1
EMAIL=$2

if [ -z "$DOMAIN" ] || [ -z "$EMAIL" ]; then
    echo "Usage: $0 <domain> <email>"
    echo "Example: $0 myapp.duckdns.org admin@example.com"
    exit 1
fi

echo "=== Installing Certbot for Let's Encrypt SSL ==="
yum install -y python3-pip
pip3 install certbot certbot-apache

echo "=== Configuring Apache for domain: $DOMAIN ==="
cat > /etc/httpd/conf.d/$DOMAIN.conf <<EOF
<VirtualHost *:80>
    ServerName $DOMAIN
    DocumentRoot /var/www/html
    
    <Directory /var/www/html>
        AllowOverride All
        Require all granted
    </Directory>
    
    ErrorLog /var/log/httpd/${DOMAIN}-error.log
    CustomLog /var/log/httpd/${DOMAIN}-access.log combined
</VirtualHost>
EOF

# Restart Apache
systemctl restart httpd

echo "=== Requesting SSL Certificate from Let's Encrypt ==="
certbot --apache \
    --non-interactive \
    --agree-tos \
    --email "$EMAIL" \
    --domains "$DOMAIN" \
    --redirect

echo "=== Setting up Auto-Renewal ==="
# Add cron job for auto-renewal
(crontab -l 2>/dev/null; echo "0 3 * * * certbot renew --quiet --post-hook 'systemctl reload httpd'") | crontab -

echo ""
echo "================================"
echo "SSL Setup Complete!"
echo "================================"
echo "Your site is now available at:"
echo "  http://$DOMAIN  (redirects to HTTPS)"
echo "  https://$DOMAIN (SSL enabled)"
echo ""
echo "Certificate will auto-renew every 90 days"
