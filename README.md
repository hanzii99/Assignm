# DevOps Blog - Frontend Application

A modern, responsive DevOps blog application with information about containerization, CI/CD, Kubernetes, Infrastructure as Code, monitoring, and security practices.

## Features

- 📱 Fully responsive design (mobile, tablet, desktop)
- 🎨 Modern UI with gradient backgrounds and smooth animations
- 📝 DevOps-related blog posts and articles
- 📧 Contact form for visitor inquiries
- ⚡ Fast loading with pure HTML/CSS/JavaScript (no dependencies)
- 🚀 Deployed via GitHub Actions CI/CD pipeline

## Project Structure

```
devops-blog/
├── index.html                 # Main HTML file
├── styles.css                 # CSS styling
├── script.js                  # JavaScript functionality
├── .github/
│   └── workflows/
│       └── deploy.yml         # GitHub Actions CI/CD workflow
├── apache-config.conf         # Apache VirtualHost configuration
├── setup-vm.sh                # VM setup script
└── README.md                  # This file
```

## Local Development

1. Clone the repository:
```bash
git clone https://github.com/yourusername/devops-blog.git
cd devops-blog
```

2. Open `index.html` in your browser or run a local server:
```bash
# Using Python 3
python -m http.server 8000

# Using Python 2
python -m SimpleHTTPServer 8000

# Using Node.js (if http-server is installed)
npx http-server
```

3. Visit `http://localhost:8000` in your browser

## CI/CD Deployment

### Prerequisites

- GitHub Account with repository access
- Azure VM with SSH access
- Apache web server configured on the VM
- SSH key pair for authentication

### Setup Instructions

#### Step 1: Prepare Your VM

1. Connect to your VM:
```bash
ssh -i your_private_key.pem azureuser@172.203.227.104
```

2. Install Apache (if not already installed):
```bash
sudo apt-get update
sudo apt-get install -y apache2
```

3. Enable required Apache modules:
```bash
sudo a2enmod rewrite
sudo a2enmod ssl
sudo systemctl restart apache2
```

4. Create deployment directory:
```bash
sudo mkdir -p /var/www/html/devops-blog
sudo chown azureuser:azureuser /var/www/html/devops-blog
sudo chmod 755 /var/www/html/devops-blog
```

#### Step 2: Configure Apache

1. Create/update Apache configuration file:
```bash
sudo nano /etc/apache2/sites-available/devops-blog.conf
```

2. Add the following configuration:
```apache
<VirtualHost *:80>
    ServerName 172.203.227.104
    ServerAdmin admin@devopshub.com
    DocumentRoot /var/www/html/devops-blog

    <Directory /var/www/html/devops-blog>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog ${APACHE_LOG_DIR}/devops-blog-error.log
    CustomLog ${APACHE_LOG_DIR}/devops-blog-access.log combined
</VirtualHost>
```

3. Enable the site:
```bash
sudo a2ensite devops-blog.conf
sudo systemctl reload apache2
```

#### Step 3: Set Up GitHub Secrets

1. Go to your GitHub repository settings
2. Navigate to **Secrets and variables** → **Actions**
3. Add the following secrets:

| Secret Name | Value |
|------------|-------|
| `DEPLOY_HOST` | `172.203.227.104` |
| `DEPLOY_USER` | `azureuser` |
| `DEPLOY_KEY` | (Your SSH private key - copy entire key content) |

To generate SSH key if you don't have one:
```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/deploy_key
cat ~/.ssh/deploy_key  # Copy this as DEPLOY_KEY secret
cat ~/.ssh/deploy_key.pub  # Add to your VM's ~/.ssh/authorized_keys
```

#### Step 4: Add SSH Key to VM

1. On your local machine, copy your SSH public key:
```bash
cat ~/.ssh/deploy_key.pub
```

2. On your VM, add it to authorized_keys:
```bash
echo "your_public_key_content" >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

#### Step 5: Test and Deploy

1. Make a change to your code and push to GitHub:
```bash
git add .
git commit -m "Test deployment"
git push origin main
```

2. Go to **Actions** tab in GitHub to monitor the workflow
3. Once successful, visit `http://172.203.227.104` to see your blog

## Monitoring Logs

### Check GitHub Actions Logs
- Go to Actions → Latest workflow run
- View deployment logs and errors

### Check Apache Logs on VM
```bash
# Real-time error logs
sudo tail -f /var/apache2/error.log

# Real-time access logs
sudo tail -f /var/apache2/access.log

# Check Apache status
sudo systemctl status apache2
```

## Troubleshooting

### Connection Refused
```bash
# Check if Apache is running
sudo systemctl status apache2

# Restart Apache
sudo systemctl restart apache2

# Check firewall
sudo ufw status
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
```

### Permission Denied
```bash
# Fix directory permissions
sudo chown -R www-data:www-data /var/www/html/devops-blog
sudo chmod -R 755 /var/www/html/devops-blog
```

### SSH Connection Issues
```bash
# Test SSH connection manually
ssh -i ~/.ssh/deploy_key azureuser@172.203.227.104

# Check SSH key permissions
ls -la ~/.ssh/deploy_key  # Should be 600
```

## Content Customization

Edit `index.html` to add your own:
- Blog posts and articles
- Contact information
- Social media links
- Team information

## Performance Optimization

The blog is already optimized with:
- Minified CSS and JavaScript (ready for production)
- Responsive images
- Fast loading times
- No external dependencies

For further optimization:
- Enable gzip compression in Apache
- Add caching headers
- Use CDN for static assets

## Security

- SSH key-based authentication for deployments
- No hardcoded credentials (uses GitHub Secrets)
- Apache configured with proper permissions
- CORS and security headers can be added to Apache config

## Support & Updates

- Check GitHub Issues for bug reports
- Submit PRs for improvements
- Update blog posts regularly
- Monitor Apache logs for issues

## License

This project is open source and available under the MIT License.

## Contributing

Contributions are welcome! Please follow these steps:
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

**Last Updated:** May 14, 2026
**Deployed with:** GitHub Actions + Apache
