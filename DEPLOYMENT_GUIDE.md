# DevOps Blog - Complete Deployment Guide

## Table of Contents
1. [Project Overview](#project-overview)
2. [VM Setup](#vm-setup)
3. [GitHub Repository Setup](#github-repository-setup)
4. [CI/CD Pipeline Configuration](#cicd-pipeline-configuration)
5. [Deployment Instructions](#deployment-instructions)
6. [Troubleshooting](#troubleshooting)

---

## Project Overview

You have a complete DevOps blog application ready to deploy:
- **Frontend**: HTML, CSS, JavaScript (no external dependencies)
- **Hosting**: Apache web server on your Azure VM
- **CI/CD**: GitHub Actions automated deployment
- **VM Details**:
  - IP: 172.203.227.104
  - User: azureuser
  - OS: Ubuntu/Debian

---

## VM Setup

### Step 1: Connect to Your VM

```bash
# Using SSH from your local machine
ssh -i /path/to/your/ssh/key azureuser@172.203.227.104
```

### Step 2: Copy and Run Setup Script

The `setup-vm.sh` script automates Apache configuration:

**Option A: Download and run the script**
```bash
# From your local machine, copy the script to VM
scp -i your_key.pem setup-vm.sh azureuser@172.203.227.104:/tmp/

# SSH into VM and run it
ssh -i your_key.pem azureuser@172.203.227.104
sudo chmod +x /tmp/setup-vm.sh
sudo /tmp/setup-vm.sh
```

**Option B: Manual setup (if script doesn't work)**

```bash
# Connect to VM
ssh -i your_key.pem azureuser@172.203.227.104

# Update system
sudo apt-get update
sudo apt-get upgrade -y

# Install Apache
sudo apt-get install -y apache2

# Enable modules
sudo a2enmod rewrite
sudo a2enmod headers
sudo a2enmod deflate

# Create deployment directory
sudo mkdir -p /var/www/html/devops-blog
sudo chown -R azureuser:azureuser /var/www/html/devops-blog
sudo chmod -R 755 /var/www/html/devops-blog

# Create Apache config (see apache-config.conf file)
sudo nano /etc/apache2/sites-available/devops-blog.conf
# Copy content from apache-config.conf and paste

# Enable site
sudo a2ensite devops-blog.conf
sudo a2dissite 000-default.conf
sudo apache2ctl configtest  # Should return OK

# Restart Apache
sudo systemctl restart apache2

# Test Apache
sudo systemctl status apache2
```

### Step 3: Verify Apache is Running

```bash
# Check status
sudo systemctl status apache2

# Visit in browser: http://172.203.227.104
# You should see the welcome page
```

---

## GitHub Repository Setup

### Step 1: Create GitHub Repository

1. Go to [GitHub.com](https://github.com)
2. Click **New repository**
3. Repository name: `devops-blog`
4. Make it **Public** (for easier setup)
5. Click **Create repository**

### Step 2: Initialize Local Git Repository

```bash
cd devops-blog

# Initialize git
git init
git add .
git commit -m "Initial DevOps blog commit"

# Add remote
git remote add origin https://github.com/YOUR_USERNAME/devops-blog.git

# Push to GitHub
git branch -M main
git push -u origin main
```

### Step 3: Generate SSH Key for CI/CD (if you don't have one)

```bash
# Generate SSH key
ssh-keygen -t rsa -b 4096 -f ~/.ssh/deploy_key -N ""

# View the private key (for GitHub secret)
cat ~/.ssh/deploy_key

# View the public key (for VM)
cat ~/.ssh/deploy_key.pub
```

### Step 4: Add SSH Public Key to VM

```bash
# On your LOCAL machine
scp -i /path/to/current/key ~/.ssh/deploy_key.pub azureuser@172.203.227.104:/tmp/

# On the VM
ssh -i /path/to/current/key azureuser@172.203.227.104
mkdir -p ~/.ssh
cat /tmp/deploy_key.pub >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
exit
```

---

## CI/CD Pipeline Configuration

### Step 1: Set GitHub Secrets

1. Go to your GitHub repository
2. Click **Settings** → **Secrets and variables** → **Actions**
3. Click **New repository secret**

Add these secrets:

| Secret Name | Value |
|------------|-------|
| `DEPLOY_HOST` | `172.203.227.104` |
| `DEPLOY_USER` | `azureuser` |
| `DEPLOY_KEY` | Content of `~/.ssh/deploy_key` (entire private key) |

**To get your private key content:**
```bash
cat ~/.ssh/deploy_key
# Copy the entire output including BEGIN and END lines
```

### Step 2: Verify GitHub Actions Workflow

1. Check that `.github/workflows/deploy.yml` exists in your repository
2. Go to your GitHub repo → **Actions** tab
3. You should see "Deploy DevOps Blog to Apache" workflow listed

---

## Deployment Instructions

### Initial Deployment

```bash
# Make a small change to test
echo "<!-- Test deployment -->" >> index.html

# Commit and push
git add .
git commit -m "Test deployment pipeline"
git push origin main
```

### Monitor Deployment

1. Go to GitHub → Your repository
2. Click **Actions** tab
3. Click the latest workflow run
4. Watch the "Deploy DevOps Blog to Apache" job
5. Check for ✅ (success) or ❌ (failure)

### Verify Deployment Success

```bash
# Visit in browser: http://172.203.227.104
# You should see the DevOps blog

# Or check from command line:
curl http://172.203.227.104

# SSH to VM and verify files
ssh -i your_key.pem azureuser@172.203.227.104
ls -la /var/www/html/devops-blog
```

---

## Making Updates

Once deployed, you can update your blog anytime:

```bash
# Edit the blog content
nano index.html  # Update blog posts, links, etc.

# Commit changes
git add .
git commit -m "Update blog content"
git push origin main

# GitHub Actions automatically deploys!
# Check Actions tab to monitor
```

---

## Troubleshooting

### Issue: "Permission denied" on GitHub Actions

**Solution:**
1. Verify DEPLOY_KEY secret contains entire private key (with BEGIN/END lines)
2. Verify public key is on VM: `cat ~/.ssh/authorized_keys`
3. Check key permissions on VM: `ls -la ~/.ssh/` (authorized_keys should be 600)

```bash
# On VM, fix permissions
chmod 600 ~/.ssh/authorized_keys
chmod 700 ~/.ssh
```

### Issue: "Connection timeout" on GitHub Actions

**Solution:**
1. Verify VM IP is correct (172.203.227.104)
2. Check VM security group allows SSH (port 22)
3. Verify VM is running: Try SSH manually

```bash
# From local machine
ssh -i your_key.pem azureuser@172.203.227.104 "echo OK"
```

### Issue: Apache shows 404 or error page

**Solution:**
1. Check Apache logs:
```bash
sudo tail -50 /var/log/apache2/error.log
sudo tail -50 /var/log/apache2/access.log
```

2. Verify files are in correct location:
```bash
ls -la /var/www/html/devops-blog/
```

3. Restart Apache:
```bash
sudo systemctl restart apache2
sudo systemctl status apache2
```

### Issue: Deployment succeeds but files don't update

**Solution:**
1. Clear browser cache (Ctrl+Shift+Delete)
2. Force refresh: Ctrl+F5
3. Check if files actually updated on VM:
```bash
ssh azureuser@172.203.227.104
cat /var/www/html/devops-blog/index.html | head -20
```

### Issue: GitHub Actions workflow not triggering

**Solution:**
1. Make sure you're pushing to **main** branch
2. Verify workflow file exists: `.github/workflows/deploy.yml`
3. Check GitHub Actions are enabled: Settings → Actions → General

---

## Security Best Practices

✅ **What we're doing right:**
- SSH key-based authentication (no passwords)
- GitHub secrets for sensitive data
- Proper file permissions on server
- Apache configured with security headers

✅ **Additional hardening (optional):**
```bash
# Firewall - allow only necessary ports
sudo ufw enable
sudo ufw allow 22/tcp  # SSH
sudo ufw allow 80/tcp  # HTTP
sudo ufw allow 443/tcp # HTTPS (if you add SSL)

# Disable root login
sudo sed -i 's/^#PermitRootLogin yes/PermitRootLogin no/' /etc/ssh/sshd_config
sudo systemctl restart ssh

# Fail2ban for brute-force protection
sudo apt-get install -y fail2ban
sudo systemctl enable fail2ban
```

---

## Performance Optimization

Your blog is already optimized with:
- Gzip compression (mod_deflate)
- Browser caching headers
- Security headers
- Responsive design

Optional enhancements:
- Add HTTPS/SSL certificate (Let's Encrypt)
- Use CloudFlare CDN
- Add HTTP/2 support
- Minify CSS/JS

---

## Monitoring & Logs

### Real-time logs
```bash
# Watch Apache requests
ssh azureuser@172.203.227.104
sudo tail -f /var/log/apache2/access.log

# Watch errors
sudo tail -f /var/log/apache2/error.log
```

### GitHub Actions logs
- Go to repository → Actions tab
- Click on any workflow run
- Expand "Deploy to Apache Server" step
- View full deployment logs

---

## Support & Resources

- **Apache Documentation**: https://httpd.apache.org/docs/
- **GitHub Actions Docs**: https://docs.github.com/en/actions
- **Git Basics**: https://git-scm.com/book/en/v2
- **SSH Setup**: https://docs.microsoft.com/en-us/azure/virtual-machines/linux/mac-create-ssh-keys

---

## Quick Reference

```bash
# View deployment
curl http://172.203.227.104

# SSH to VM
ssh -i your_key.pem azureuser@172.203.227.104

# Check Apache status
sudo systemctl status apache2

# Restart Apache
sudo systemctl restart apache2

# View deployed files
ls -la /var/www/html/devops-blog/

# View Apache logs
sudo tail -100 /var/log/apache2/access.log
sudo tail -100 /var/log/apache2/error.log

# Restart deployment (push to GitHub)
git push origin main
```

---

**Document Last Updated:** May 14, 2026
**Created for:** Azure VM with Apache & GitHub Actions CI/CD
