# Quick Start Guide - DevOps Blog

## 🚀 5-Minute Setup

### Prerequisites
- GitHub account
- Azure VM running (172.203.227.104)
- SSH access to VM
- SSH key pair

### Step 1: Setup VM (2 min)

```bash
# SSH into your VM
ssh -i your_key azureuser@172.203.227.104

# Copy the setup script (from your local machine, or create it on VM)
# Option: Create setup-vm.sh on VM and run it
sudo bash setup-vm.sh

# Or manually if script fails:
sudo apt-get update && sudo apt-get install -y apache2
sudo a2enmod rewrite headers deflate
sudo mkdir -p /var/www/html/devops-blog
sudo chown azureuser:azureuser /var/www/html/devops-blog
```

### Step 2: Create GitHub Repository (2 min)

```bash
# Create repo on GitHub.com (name: devops-blog)
# Then on local machine:
cd devops-blog
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/YOUR_USERNAME/devops-blog.git
git push -u origin main
```

### Step 3: Configure GitHub Secrets (1 min)

1. Go to GitHub repository → Settings → Secrets and variables → Actions
2. Add 3 secrets:
   - `DEPLOY_HOST`: `172.203.227.104`
   - `DEPLOY_USER`: `azureuser`
   - `DEPLOY_KEY`: (Your SSH private key content)

**Done! 🎉**

---

## ✅ Test Deployment

```bash
# Make a change
echo "<!-- Testing -->" >> index.html

# Push to GitHub
git add . && git commit -m "Test" && git push

# Visit http://172.203.227.104
```

---

## 📁 Project Files

```
devops-blog/
├── index.html              ← Main blog page
├── styles.css              ← Styling
├── script.js               ← Interactivity
├── .github/workflows/
│   └── deploy.yml          ← GitHub Actions (auto-deployment)
├── apache-config.conf      ← Apache VirtualHost config
├── setup-vm.sh             ← VM setup automation
├── README.md               ← Full documentation
├── DEPLOYMENT_GUIDE.md     ← Detailed setup steps
├── QUICK_START.md          ← This file
└── .gitignore              ← Git ignore rules
```

---

## 🆘 Common Issues

| Issue | Fix |
|-------|-----|
| Permission denied | Check SSH key permissions: `chmod 600 ~/.ssh/deploy_key` |
| Connection timeout | Verify VM is running: `ssh azureuser@172.203.227.104` |
| 404 error | Check Apache logs: `sudo tail -f /var/log/apache2/error.log` |
| Deployment not triggering | Push to **main** branch, not master |

---

## 📚 Full Documentation

- **README.md** - Complete project overview
- **DEPLOYMENT_GUIDE.md** - Detailed step-by-step instructions
- **apache-config.conf** - Apache server configuration
- **setup-vm.sh** - Automated VM setup script

---

## 🔗 Useful Commands

```bash
# View your blog
curl http://172.203.227.104

# Check GitHub Actions status
# Go to repository → Actions tab

# SSH to VM
ssh -i your_key azureuser@172.203.227.104

# Apache status
sudo systemctl status apache2

# View deployed files
ls -la /var/www/html/devops-blog/

# Update blog content
git add . && git commit -m "Update" && git push
# GitHub Actions will auto-deploy!
```

---

## 💡 Next Steps

1. ✅ Customize blog content in `index.html`
2. ✅ Add more DevOps articles
3. ✅ Configure HTTPS/SSL (optional)
4. ✅ Add monitoring and analytics
5. ✅ Set up email notifications for deployments

---

**Happy blogging! 🚀📝**
