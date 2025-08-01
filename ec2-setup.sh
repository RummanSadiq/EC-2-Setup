#!/bin/bash

# ChopChop EC2 Setup Script
# This script sets up an EC2 instance for hosting the React Native web app and Express server

echo "🚀 Starting ChopChop EC2 Setup..."

# Update system packages
echo "📦 Updating system packages..."
sudo yum update -y

# Install Node.js 18.x
echo "📦 Installing Node.js 18.x..."
curl -fsSL https://rpm.nodesource.com/setup_18.x | sudo bash -
sudo yum install -y nodejs

# Install PM2 for process management
echo "📦 Installing PM2..."
sudo npm install -g pm2

# Install nginx
echo "📦 Installing nginx..."
sudo yum install -y nginx

# Install MySQL client (for connecting to RDS)
echo "📦 Installing MySQL client..."
sudo yum install -y mysql

# Create application directory
echo "📁 Creating application directory..."
sudo mkdir -p /var/www/chopchop
sudo chown ec2-user:ec2-user /var/www/chopchop

# Configure nginx
echo "⚙️ Configuring nginx..."
sudo tee /etc/nginx/conf.d/chopchop.conf > /dev/null <<EOF
server {
    listen 80;
    server_name _;

    # React Native Web App
    location / {
        root /var/www/chopchop/web;
        try_files \$uri \$uri/ /index.html;
        add_header Cache-Control "no-cache, no-store, must-revalidate";
    }

    # API Proxy
    location /api/ {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_cache_bypass \$http_upgrade;
    }

    # Health check
    location /health {
        proxy_pass http://localhost:3000;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF

# Start nginx
echo "🚀 Starting nginx..."
sudo systemctl enable nginx
sudo systemctl start nginx

# Configure firewall
echo "🔥 Configuring firewall..."
sudo yum install -y firewalld
sudo systemctl enable firewalld
sudo systemctl start firewalld
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --permanent --add-service=https
sudo firewall-cmd --reload

echo "✅ EC2 setup completed!"
echo "📋 Next steps:"
echo "   1. Upload your application files to /var/www/chopchop"
echo "   2. Configure environment variables"
echo "   3. Install application dependencies"
echo "   4. Start the application with PM2" 