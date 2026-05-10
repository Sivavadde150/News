# 📋 DEPLOYMENT CHECKLIST & FINAL INSTRUCTIONS

## ✅ PART 1: LOCAL SETUP (Your Windows Machine)

- [ ] Navigate to: `C:\Users\vaddes\Desktop\Spring\news`
- [ ] All files are ready (README.md, docker-compose.yml, aws-deploy.sh, etc.)
- [ ] GitHub account: https://github.com/Sivavadde150/News
- [ ] GitHub PAT: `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`

---

## ✅ PART 2: GIT SETUP (First Time)

Run these commands in PowerShell:

```powershell
# Navigate to project
cd C:\Users\vaddes\Desktop\Spring\news

# Configure Git
git config --global user.name "Your Name"
git config --global user.email "your@email.com"

# Initialize repository
git init
git add .

# Make first commit
git commit -m "Initial commit: Enterprise News Platform

- Complete microservices architecture
- Docker Compose infrastructure
- AWS deployment ready
- Monitoring and logging stack
- Security and disaster recovery

Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>"

# Add GitHub remote
git remote add origin https://github.com/Sivavadde150/News.git

# Set main branch and push
git branch -M main
git push -u origin main

# When prompted for password, use your GitHub PAT:
# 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
```

✅ **Verify**: Visit https://github.com/Sivavadde150/News - you should see all files there

---

## ✅ PART 3: AWS SETUP

### 3.1 Create EC2 Instance

**In AWS Console:**
1. EC2 → Instances → Launch Instances
2. **AMI**: RHEL 9 or Ubuntu 24.04 LTS
3. **Instance Type**: `t3.xlarge` (8 vCPU, 32GB RAM)
4. **Storage**: 500GB gp3 SSD
5. **Security Group**: Create new with these inbound rules:
   ```
   SSH (22) - from your IP
   HTTP (80) - from 0.0.0.0/0
   HTTPS (443) - from 0.0.0.0/0
   5432 (PostgreSQL) - from 0.0.0.0/0
   6379 (Redis) - from 0.0.0.0/0
   9092 (Kafka) - from 0.0.0.0/0
   9200 (Elasticsearch) - from 0.0.0.0/0
   3000 (Grafana) - from 0.0.0.0/0
   8080 (Services) - from 0.0.0.0/0
   15672 (RabbitMQ) - from 0.0.0.0/0
   9001 (MinIO) - from 0.0.0.0/0
   ```
6. **IAM Role**: Create with `AmazonEC2ContainerRegistryPowerUser` and `AmazonS3FullAccess`
7. **Elastic IP**: Assign one after launch
8. **Launch**

✅ **Note down your Elastic IP address** (e.g., 52.123.45.67)

### 3.2 Connect to EC2

In PowerShell:
```powershell
# SSH into your instance (replace IP and path)
ssh -i C:\path\to\your-key.pem ec2-user@YOUR_ELASTIC_IP
# OR for Ubuntu
ssh -i C:\path\to\your-key.pem ubuntu@YOUR_ELASTIC_IP
```

✅ **You should now be inside your AWS instance**

### 3.3 Deploy Platform

```bash
# Inside AWS instance, run:

# Clone repository
git clone https://github.com/Sivavadde150/News.git news-platform
cd news-platform

# Make deployment script executable
chmod +x aws-deploy.sh

# Run deployment (this will take 5-10 minutes)
bash aws-deploy.sh

# Watch the logs
tail -f deployment.log
```

✅ **Wait for deployment to complete**

---

## ✅ PART 4: VERIFY DEPLOYMENT

After deployment completes, run:

```bash
# Inside AWS instance:

# Health check
bash scripts/health-check.sh

# This should show:
# ✓ PostgreSQL
# ✓ Redis
# ✓ RabbitMQ
# ✓ Kafka
# ✓ Elasticsearch
# ✓ Prometheus
# ✓ Grafana
# ✓ MinIO
```

---

## ✅ PART 5: ACCESS YOUR SERVICES

From your local machine, use your Elastic IP:

### Dashboards & Admin Panels
```
Grafana Dashboard   : http://52.123.45.67:3000
Prometheus          : http://52.123.45.67:9090
RabbitMQ Management : http://52.123.45.67:15672
MinIO Console       : http://52.123.45.67:9001
Kibana (if enabled) : http://52.123.45.67:5601
```

### Databases & Services
```
PostgreSQL          : 52.123.45.67:5432
Redis               : 52.123.45.67:6379
Elasticsearch       : 52.123.45.67:9200
Kafka               : 52.123.45.67:9092
```

### Default Credentials
```
Grafana:   admin / admin
MinIO:     admin / Password@123
RabbitMQ:  guest / guest
PostgreSQL: admin / admin123
```

---

## ✅ PART 6: CONFIGURE BACKUPS

```bash
# Inside AWS instance, run:

# Add daily backup at 2 AM
(crontab -l 2>/dev/null; echo "0 2 * * * /home/ec2-user/news-platform/scripts/backup.sh") | crontab -

# Verify
crontab -l

# You should see:
# 0 2 * * * /home/ec2-user/news-platform/scripts/backup.sh
```

---

## ✅ PART 7: SETUP SSL CERTIFICATE (OPTIONAL)

```bash
# Inside AWS instance:

# Install Certbot (RHEL)
sudo yum install -y certbot python3-certbot-nginx

# Get certificate for your domain
sudo certbot certonly --standalone -d yourdomain.com

# Auto-renew
sudo systemctl enable certbot-renew.timer
sudo systemctl start certbot-renew.timer
```

---

## ✅ PART 8: FUTURE UPDATES

When you make changes and want to deploy:

```bash
# On your local machine:
cd C:\Users\vaddes\Desktop\Spring\news

# Make changes...
git add .
git commit -m "Update: Description"
git push origin main

# On AWS instance:
cd ~/news-platform
git pull
docker-compose pull
docker-compose up -d
```

---

## 🔧 USEFUL COMMANDS

### Check Status
```bash
# SSH into AWS
ssh -i key.pem ec2-user@YOUR_IP

# Check all services
docker ps

# See what's running
docker-compose ps

# View logs
docker-compose logs -f

# Health check
bash scripts/health-check.sh
```

### Database
```bash
# Connect to PostgreSQL
docker exec -it postgres-db psql -U admin -d content_db

# See tables
\dt

# Query data
SELECT * FROM users;

# Exit
\q
```

### Backups
```bash
# Manual backup
bash scripts/backup.sh

# Restore from backup
docker exec -i postgres-db psql -U admin content_db < backup.sql
```

### Services
```bash
# Restart all services
docker-compose restart

# Restart specific service
docker-compose restart cms-service

# Stop services
docker-compose stop

# Start services
docker-compose up -d

# Full restart
docker-compose down
docker-compose up -d
```

---

## 🚨 TROUBLESHOOTING

### Can't SSH into AWS?
```
1. Check Security Group - SSH (22) rule exists
2. Check key file permissions: chmod 400 your-key.pem
3. Try: ssh -i key.pem -v ec2-user@IP (for verbose output)
4. Check instance is in running state
```

### Services not starting?
```
# Check logs
docker-compose logs postgres-db

# Restart
docker-compose restart

# Check disk space
df -h

# Check memory
free -h
```

### Database connection error?
```
# Wait a bit longer (takes ~30-60 seconds)
sleep 60

# Then check
docker exec postgres-db pg_isready -U admin

# Should say "accepting connections"
```

### Port already in use?
```
# Find what's using the port
lsof -i :5432

# Change port in docker-compose.yml
# Or kill the process
kill -9 PID
```

---

## 📊 MONITORING

### Grafana Dashboards
1. Go to http://your-ip:3000
2. Login: admin / admin
3. Add Prometheus data source (http://prometheus:9090)
4. Create dashboards

### Prometheus Queries
1. Go to http://your-ip:9090
2. Try these queries:
   - `up` - Service status
   - `docker_container_memory_usage_bytes` - Memory usage
   - `rate(docker_container_cpu_usage_seconds_total[5m])` - CPU usage

### View Logs
```bash
# All logs
docker-compose logs

# Specific service
docker-compose logs cms-service

# Follow in real-time
docker-compose logs -f

# Last 100 lines
docker-compose logs --tail=100
```

---

## ✅ FINAL CHECKLIST

- [ ] Files in `C:\Users\vaddes\Desktop\Spring\news`
- [ ] Pushed to GitHub https://github.com/Sivavadde150/News
- [ ] AWS EC2 instance created (t3.xlarge)
- [ ] Security group configured
- [ ] Elastic IP assigned and noted
- [ ] SSH key saved locally
- [ ] Cloned repo on AWS instance
- [ ] Ran `bash aws-deploy.sh` successfully
- [ ] All services showing in `docker ps`
- [ ] Health check passed
- [ ] Grafana accessible at http://ip:3000
- [ ] PostgreSQL shows tables in health check
- [ ] Backups configured in crontab
- [ ] SSL certificate installed (optional)
- [ ] Can access all services from local machine

---

## 🎉 SUCCESS!

Your Enterprise News Platform is now:

✅ **Pushed to GitHub** - Version controlled
✅ **Deployed on AWS** - Running on production server
✅ **Monitored** - Grafana dashboards active
✅ **Backed up** - Daily automatic backups
✅ **Scalable** - Ready to add more services
✅ **Secure** - SSL/TLS ready

---

## 📞 NEXT STEPS

1. **Deploy Your Services**
   - Create Node.js or Spring Boot microservices
   - Dockerize them
   - Add to docker-compose.yml
   - Push and redeploy

2. **Setup Custom Domain**
   - Point DNS to your Elastic IP
   - Install SSL certificate
   - Update application URLs

3. **Enable Auto-scaling** (if using EKS)
   - Deploy to Kubernetes
   - Setup HPA (Horizontal Pod Autoscaler)
   - Configure load balancing

4. **Optimize Performance**
   - Use AWS managed services (RDS, ElastiCache)
   - Enable CloudFront CDN
   - Configure SQS for messaging
   - Use S3 for storage

---

## 💡 TIPS

- **Save your Elastic IP** - You'll need it often
- **Save your SSH key** - Backup multiple copies
- **Monitor costs** - AWS charges per hour
- **Regular backups** - Test restore procedures
- **Security updates** - Keep Docker images updated
- **Document changes** - Commit everything to Git

---

## 🚀 YOU'RE READY!

Your enterprise news platform is now live and ready for:
- Content publishing workflows
- Multi-channel distribution
- Real-time monitoring
- Enterprise-grade operations
- Production deployments

**Happy deploying!** 🎉

---

**Last Updated**: 2026-05-10
**Platform Version**: 1.0.0
**Status**: Production Ready ✅
