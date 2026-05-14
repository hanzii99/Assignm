#!/bin/bash
##########################################################################
# DevOps Blog - VM Setup Script
# This script configures your Azure VM with Apache for deployment
# Usage: chmod +x setup-vm.sh && ./setup-vm.sh
##########################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration variables
DEPLOY_PATH="/var/www/html/devops-blog"
APACHE_SITES_PATH="/etc/apache2/sites-available"
APACHE_CONFIG_FILE="$APACHE_SITES_PATH/devops-blog.conf"
LOG_FILE="/var/log/devops-blog-setup.log"

# Function to print colored output
print_status() {
    echo -e "${GREEN}[✓]${NC} $1" | tee -a $LOG_FILE
}

print_error() {
    echo -e "${RED}[✗]${NC} $1" | tee -a $LOG_FILE
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1" | tee -a $LOG_FILE
}

print_info() {
    echo -e "${YELLOW}[i]${NC} $1" | tee -a $LOG_FILE
}

##########################################################################
# Check if running as root
##########################################################################
if [[ $EUID -ne 0 ]]; then
   print_error "This script must be run as root. Use 'sudo ./setup-vm.sh'"
   exit 1
fi

echo "========================================" | tee -a $LOG_FILE
echo "DevOps Blog - VM Setup Script" | tee -a $LOG_FILE
echo "========================================" | tee -a $LOG_FILE
print_info "Setup started at $(date)" 

##########################################################################
# Step 1: Update System
##########################################################################
print_info "Step 1/6: Updating system packages..."
apt-get update >> $LOG_FILE 2>&1 || print_warning "apt-get update had some warnings"
apt-get upgrade -y >> $LOG_FILE 2>&1 || print_warning "apt-get upgrade had some warnings"
print_status "System packages updated"

##########################################################################
# Step 2: Install Apache
##########################################################################
print_info "Step 2/6: Installing Apache2..."
if dpkg -l | grep -q "apache2"; then
    print_status "Apache2 already installed"
else
    apt-get install -y apache2 >> $LOG_FILE 2>&1
    print_status "Apache2 installed"
fi

##########################################################################
# Step 3: Enable Apache modules
##########################################################################
print_info "Step 3/6: Enabling Apache modules..."

# Enable required modules
a2enmod rewrite >> $LOG_FILE 2>&1 && print_status "mod_rewrite enabled" || print_warning "mod_rewrite enable failed"
a2enmod headers >> $LOG_FILE 2>&1 && print_status "mod_headers enabled" || print_warning "mod_headers enable failed"
a2enmod deflate >> $LOG_FILE 2>&1 && print_status "mod_deflate enabled" || print_warning "mod_deflate enable failed"

##########################################################################
# Step 4: Create deployment directory
##########################################################################
print_info "Step 4/6: Creating deployment directory..."
mkdir -p $DEPLOY_PATH
print_status "Deployment directory created: $DEPLOY_PATH"

##########################################################################
# Step 5: Configure Apache VirtualHost
##########################################################################
print_info "Step 5/6: Configuring Apache VirtualHost..."

cat > $APACHE_CONFIG_FILE << 'EOL'
<VirtualHost *:80>
    ServerName 172.203.227.104
    ServerAlias *.172.203.227.104
    ServerAdmin admin@devopshub.com
    
    DocumentRoot /var/www/html/devops-blog

    <Directory /var/www/html/devops-blog>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    <IfModule mod_rewrite.c>
        RewriteEngine On
        RewriteBase /
        RewriteCond %{REQUEST_FILENAME} !-d
        RewriteRule ^(.*)/$ /$1 [L,R=301]
        RewriteCond %{REQUEST_FILENAME} -d
        RewriteCond %{REQUEST_URI} !/$
        RewriteRule ^(.*)$ $1/ [L,R=301]
    </IfModule>

    <IfModule mod_deflate.c>
        AddOutputFilterByType DEFLATE text/plain text/html text/xml text/css text/javascript application/xml application/xhtml+xml application/rss+xml application/javascript application/x-javascript
    </IfModule>

    <IfModule mod_headers.c>
        <FilesMatch "\.html$">
            Header set Cache-Control "max-age=3600, public"
        </FilesMatch>
        <FilesMatch "\.(css|js)$">
            Header set Cache-Control "max-age=604800, public"
        </FilesMatch>
        Header set X-Frame-Options "SAMEORIGIN"
        Header set X-Content-Type-Options "nosniff"
        Header set X-XSS-Protection "1; mode=block"
    </IfModule>

    ErrorLog ${APACHE_LOG_DIR}/devops-blog-error.log
    CustomLog ${APACHE_LOG_DIR}/devops-blog-access.log combined
    LogLevel warn

    DirectoryIndex index.html index.htm
</VirtualHost>
EOL

print_status "Apache VirtualHost configured"

##########################################################################
# Step 6: Enable site and test configuration
##########################################################################
print_info "Step 6/6: Enabling site and testing configuration..."

# Disable default site if it exists
if [ -f "$APACHE_SITES_PATH/000-default.conf" ]; then
    a2dissite 000-default.conf >> $LOG_FILE 2>&1
    print_status "Default site disabled"
fi

# Enable new site
a2ensite devops-blog.conf >> $LOG_FILE 2>&1
print_status "DevOps Blog site enabled"

# Test Apache configuration
if apache2ctl configtest >> $LOG_FILE 2>&1; then
    print_status "Apache configuration test passed"
else
    print_error "Apache configuration test failed!"
    exit 1
fi

##########################################################################
# Set permissions
##########################################################################
print_info "Setting directory permissions..."

# Get www-data user and group IDs
WWW_DATA_USER="www-data"
WWW_DATA_GROUP="www-data"

# Set ownership and permissions
chown -R $WWW_DATA_USER:$WWW_DATA_GROUP $DEPLOY_PATH
chmod -R 755 $DEPLOY_PATH
print_status "Directory permissions set"

# Create index.html placeholder
cat > "$DEPLOY_PATH/index.html" << 'EOL'
<!DOCTYPE html>
<html>
<head>
    <title>DevOps Blog - Deployment Successful!</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 0;
            padding: 20px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
        }
        .container {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.2);
            text-align: center;
            max-width: 600px;
        }
        h1 { color: #333; margin: 0 0 10px 0; }
        .success { color: #10b981; font-size: 48px; margin: 20px 0; }
        p { color: #666; line-height: 1.6; }
        .info { background: #f0f9ff; padding: 20px; border-left: 4px solid #667eea; margin: 20px 0; text-align: left; }
        .info code { background: #e2e8f0; padding: 2px 6px; border-radius: 3px; }
    </style>
</head>
<body>
    <div class="container">
        <div class="success">✅</div>
        <h1>Apache is Ready!</h1>
        <p>Your deployment directory has been configured successfully.</p>
        <div class="info">
            <strong>Deployment Path:</strong> <code>/var/www/html/devops-blog</code><br/>
            <strong>Apache Status:</strong> Running<br/>
            <strong>Your app will appear here once deployed!</strong>
        </div>
        <p>Push your changes to GitHub to trigger the CI/CD pipeline.</p>
    </div>
</body>
</html>
EOL

print_status "Placeholder index.html created"

##########################################################################
# Restart Apache
##########################################################################
print_info "Restarting Apache service..."
systemctl restart apache2
print_status "Apache restarted successfully"

##########################################################################
# Display Summary
##########################################################################
echo "" | tee -a $LOG_FILE
echo "========================================" | tee -a $LOG_FILE
echo "Setup Completed Successfully!" | tee -a $LOG_FILE
echo "========================================" | tee -a $LOG_FILE
print_status "Deployment path: $DEPLOY_PATH"
print_status "Apache config: $APACHE_CONFIG_FILE"
print_status "Apache status: $(systemctl is-active apache2)"
print_status "Setup log: $LOG_FILE"

echo "" | tee -a $LOG_FILE
print_info "Next steps:"
echo "  1. Verify Apache is running: sudo systemctl status apache2" | tee -a $LOG_FILE
echo "  2. Check Apache logs: sudo tail -f /var/log/apache2/access.log" | tee -a $LOG_FILE
echo "  3. Open your browser: http://172.203.227.104" | tee -a $LOG_FILE
echo "  4. Configure GitHub secrets for CI/CD deployment" | tee -a $LOG_FILE
echo "  5. Push to GitHub to trigger automatic deployment" | tee -a $LOG_FILE
echo "" | tee -a $LOG_FILE

print_status "Setup script completed at $(date)"
