# HOW TO PUSH TO GITHUB AND DEPLOY TO AWS

This guide will help you push this enterprise platform to your GitHub repository and deploy it to AWS.

---

## 📤 STEP 1: Configure Git Locally

```bash
# Navigate to project directory
cd C:\Users\vaddes\Desktop\Spring\news

# Configure git
git config --global user.name "Your Name"
git config --global user.email "your-email@example.com"

# Verify configuration
git config --list
```

---

## 🔑 STEP 2: Setup GitHub Authentication

### Option A: Using Personal Access Token (PAT) - RECOMMENDED

```bash
# You already have the PAT from earlier
# Store it securely in Windows Credential Manager:

# In PowerShell (as Administrator):
[cmdletobinding()]
param()

$gitHubPat = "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"
$userName = "Sivavadde150"

# Store credential
$credential = New-Object System.Management.Automation.PSCredential($userName, (ConvertTo-SecureString $gitHubPat -AsPlainText -Force))
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12

# Configure Git
git config --global credential.helper wincred
```

### Option B: Using SSH (Alternative)

```bash
# Generate SSH key (if not already done)
ssh-keygen -t ed25519 -C "your-email@example.com"

# Add SSH key to SSH agent
ssh-add ~/.ssh/id_ed25519

# Copy public key to GitHub: Settings → SSH Keys → New SSH key
```

---

## 📂 STEP 3: Initialize Git Repository (First Time Only)

```bash
# Navigate to your project
cd C:\Users\vaddes\Desktop\Spring\news

# Initialize git
git init

# Add all files
git add .

# Create initial commit
git commit -m "Initial commit: Enterprise News Platform

- Complete microservices architecture
- Docker Compose infrastructure
- AWS deployment ready
- Monitoring and logging stack
- Security and disaster recovery

Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>"

# Add remote repository
git remote add origin https://github.com/Sivavadde150/News.git

# Verify remote
git remote -v
```

---

## 🚀 STEP 4: Push to GitHub

```bash
# Push to GitHub (enter PAT when prompted for password)
git branch -M main
git push -u origin main

# Verify push was successful
git log --oneline origin/main
```

---

## ☁️ STEP 5: Deploy to AWS EC2

### Step 5.1: SSH into Your AWS Instance

```bash
# Replace your-elastic-ip with your actual Elastic IP
ssh -i C:\path\to\your-key.pem ec2-user@your-elastic-ip

# For Ubuntu instances
ssh -i C:\path\to\your-key.pem ubuntu@your-elastic-ip
```

### Step 5.2: Clone Repository on AWS

```bash
# On AWS instance, clone the repository
git clone https://github.com/Sivavadde150/News.git news-platform
cd news-platform

# Verify files are present
ls -la
```

### Step 5.3: Run Deployment Script

```bash
# Make script executable
chmod +x aws-deploy.sh

# Run deployment (this will take 5-10 minutes)
bash aws-deploy.sh

# Watch progress
tail -f deployment.log
```

### Step 5.4: Verify Deployment

```bash
# Run health check
bash scripts/health-check.sh

# Check Docker containers
docker ps

# Check logs
docker-compose logs -f

# Test services
curl http://localhost:5432   # PostgreSQL
curl http://localhost:6379   # Redis
curl http://localhost:9200   # Elasticsearch
curl http://localhost:3000   # Grafana
```

---

## 🌐 STEP 6: Access Your Services

### From Your Local Machine

After deployment, access services using your AWS instance's Elastic IP:

```
Grafana Dashboard   : http://YOUR_ELASTIC_IP:3000
Prometheus          : http://YOUR_ELASTIC_IP:9090
RabbitMQ Management : http://YOUR_ELASTIC_IP:15672
MinIO Console       : http://YOUR_ELASTIC_IP:9001
Elasticsearch       : http://YOUR_ELASTIC_IP:9200
PostgreSQL          : YOUR_ELASTIC_IP:5432
Redis               : YOUR_ELASTIC_IP:6379
```

### Default Credentials

```
Grafana:   admin / admin
MinIO:     admin / Password@123
RabbitMQ:  guest / guest
PostgreSQL: admin / admin123
```

---

## 📝 STEP 7: Setup Scheduled Backups

```bash
# SSH into AWS instance
ssh -i your-key.pem ec2-user@your-elastic-ip

# Add backup to crontab (runs daily at 2 AM)
(crontab -l 2>/dev/null; echo "0 2 * * * /home/ec2-user/news-platform/scripts/backup.sh") | crontab -

# Verify crontab
crontab -l
```

---

## 🔄 STEP 8: Setup CI/CD (Optional)

Create `.github/workflows/deploy.yml` for automatic deployment:

```yaml
name: Deploy to AWS

on:
  push:
    branches: [ main ]

jobs:
  deploy:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Deploy to AWS
      env:
        EC2_HOST: ${{ secrets.EC2_HOST }}
        EC2_KEY: ${{ secrets.EC2_KEY }}
        EC2_USER: ${{ secrets.EC2_USER }}
      run: |
        mkdir -p ~/.ssh
        echo "$EC2_KEY" > ~/.ssh/id_rsa
        chmod 600 ~/.ssh/id_rsa
        ssh -i ~/.ssh/id_rsa -o StrictHostKeyChecking=no $EC2_USER@$EC2_HOST << 'EOF'
        cd ~/news-platform
        git pull
        docker-compose pull
        docker-compose up -d
        EOF
```

Then add secrets to GitHub:
1. Go to: Settings → Secrets and variables → Actions
2. Add:
   - `EC2_HOST`: Your Elastic IP
   - `EC2_USER`: ec2-user (RHEL) or ubuntu (Ubuntu)
   - `EC2_KEY`: Your private key content

---

## 🛠️ STEP 9: Make Updates and Push

```bash
# After making changes locally:
git add .
git commit -m "Update: Description of changes"
git push origin main

# On AWS (automatic or manual pull):
cd ~/news-platform
git pull
docker-compose pull
docker-compose up -d
```

---

## 📊 STEP 10: Monitor Deployment

### Check Service Status

```bash
# SSH into AWS
ssh -i your-key.pem ec2-user@your-elastic-ip

# Check all services
docker ps

# View specific service logs
docker-compose logs cms-service

# Follow logs in real-time
docker-compose logs -f

# Check resource usage
docker stats

# Database status
docker exec postgres-db psql -U admin -c "SELECT version();"
```

### Access Monitoring Dashboards

- **Grafana**: http://YOUR_IP:3000
  - Check system metrics
  - Setup alerts
  - Create custom dashboards

- **Prometheus**: http://YOUR_IP:9090
  - Query metrics
  - View scrape targets
  - Check alert status

---

## 🔐 STEP 11: Setup SSL Certificate (HTTPS)

```bash
# SSH into AWS
ssh -i your-key.pem ec2-user@your-elastic-ip

# Install Certbot
sudo yum install certbot python3-certbot-nginx  # RHEL
# OR
sudo apt install certbot python3-certbot-nginx  # Ubuntu

# Get certificate
sudo certbot certonly --standalone -d yourdomain.com

# Verify certificate
sudo certbot certificates

# Auto-renew setup
sudo systemctl enable certbot-renew.timer
sudo systemctl start certbot-renew.timer
```

---

## 🚨 TROUBLESHOOTING

### Git Authentication Failed

```bash
# Clear cached credentials
git config --global --unauth credential.helper

# Reconfigure with PAT
git config --global credential.helper wincred
```

### SSH Connection Issues

```bash
# Fix permissions on key
chmod 400 your-key.pem

# Test SSH connection
ssh -i your-key.pem -v ec2-user@your-elastic-ip

# Add security group rule for SSH if needed
# Inbound Rule: SSH (22) from your IP address
```

### Docker Compose Not Working

```bash
# Make sure docker is running
docker --version

# Check if docker service is running
sudo systemctl status docker

# Restart docker
sudo systemctl restart docker
```

### Services Not Starting

```bash
# Check logs
docker-compose logs postgres-db

# Try restart
docker-compose restart

# Full rebuild
docker-compose down
docker-compose up -d

# Check disk space
df -h
```

---

## 📊 USEFUL COMMANDS

### Git Commands
```bash
git status                    # Check status
git log                       # View commit history
git branch                    # List branches
git checkout -b feature-name  # Create new branch
git merge feature-name        # Merge branch
```

### AWS Commands
```bash
# View your instances
aws ec2 describe-instances

# Get instance IP
aws ec2 describe-instances --query 'Reservations[0].Instances[0].PublicIpAddress'

# SSH with key
ssh -i key.pem ec2-user@IP
```

### Docker Commands
```bash
docker ps                     # List running containers
docker logs container-name    # View logs
docker exec -it container bash  # Enter container
docker-compose restart        # Restart services
docker-compose down           # Stop all services
```

### PostgreSQL Commands
```bash
# Connect to database
docker exec -it postgres-db psql -U admin -d content_db

# Inside PostgreSQL:
\l                            # List databases
\dt                           # List tables
\du                           # List users
SELECT * FROM users;          # Query users
```

---

## ✅ DEPLOYMENT CHECKLIST

- [ ] Git repository configured
- [ ] AWS EC2 instance created (t3.xlarge)
- [ ] Security group configured with required ports
- [ ] Elastic IP assigned
- [ ] Repository cloned on AWS
- [ ] aws-deploy.sh executed successfully
- [ ] All services running (docker ps)
- [ ] Health check passed
- [ ] Grafana accessible
- [ ] PostgreSQL initialized
- [ ] Backups configured
- [ ] SSL certificate installed
- [ ] DNS/Domain configured
- [ ] CI/CD pipeline setup (optional)
- [ ] Monitoring alerts configured

---

## 🎉 YOU'RE DONE!

Your Enterprise News Platform is now:
- ✅ Pushed to GitHub
- ✅ Deployed to AWS EC2
- ✅ Running with Docker Compose
- ✅ Monitored with Grafana
- ✅ Backed up regularly
- ✅ Ready for production!

---

## 📞 QUICK SUPPORT

**Grafana Dashboard**: http://YOUR_IP:3000
**Logs**: `docker-compose logs -f`
**Status**: `bash scripts/health-check.sh`
**Backup**: `bash scripts/backup.sh`

---

**Happy deploying! 🚀**
