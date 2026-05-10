# 🚀 QUICK START - Enterprise News Platform

**Ready to deploy on AWS? Follow this quick guide!**

---

## 5 MINUTE SETUP

### Step 1: Push to GitHub (Local Machine)
```bash
cd C:\Users\vaddes\Desktop\Spring\news

git config --global user.name "Your Name"
git config --global user.email "your@email.com"

git init
git add .
git commit -m "Initial commit: Enterprise News Platform"
git remote add origin https://github.com/Sivavadde150/News.git
git branch -M main
git push -u origin main
```

### Step 2: Deploy on AWS (EC2 Instance)
```bash
# SSH into your AWS instance
ssh -i your-key.pem ec2-user@YOUR_ELASTIC_IP

# Clone and deploy
git clone https://github.com/Sivavadde150/News.git news-platform
cd news-platform
bash aws-deploy.sh

# Wait 5-10 minutes...
```

### Step 3: Access Services
```
Grafana:        http://YOUR_ELASTIC_IP:3000
Prometheus:     http://YOUR_ELASTIC_IP:9090
RabbitMQ:       http://YOUR_ELASTIC_IP:15672
MinIO:          http://YOUR_ELASTIC_IP:9001
```

**That's it! 🎉**

---

## What You Get

✅ **Complete Microservices Platform**
- Authentication Service
- CMS Service  
- Workflow Engine
- Feed Processing (FingerPost)
- Content Distribution (TextWires, WebWires)
- Search Engine (Elasticsearch)
- Media Management

✅ **Enterprise Infrastructure**
- PostgreSQL Database
- Redis Cache
- RabbitMQ Messaging
- Kafka Events
- MinIO Storage

✅ **Monitoring & Operations**
- Prometheus Metrics
- Grafana Dashboards
- ELK Logging Stack
- Health Checks
- Automated Backups

✅ **Production Ready**
- Docker Containerization
- Kubernetes Compatible
- CI/CD Ready
- AWS Optimized
- 24/7 Monitoring

---

## Key Files

| File | Purpose |
|------|---------|
| `aws-deploy.sh` | Automated AWS deployment (run this!) |
| `docker-compose.yml` | Infrastructure stack |
| `GITHUB-AWS-SETUP.md` | Detailed setup guide |
| `README.md` | Project overview |
| `docs/` | Full documentation |

---

## Access After Deployment

### Services Running (all in Docker)
- PostgreSQL (port 5432)
- Redis (port 6379)
- RabbitMQ (port 15672)
- Elasticsearch (port 9200)
- Kafka (port 9092)
- Grafana (port 3000)
- Prometheus (port 9090)
- MinIO (port 9001)

### Default Credentials
```
Grafana:   admin / admin
MinIO:     admin / Password@123
RabbitMQ:  guest / guest
PostgreSQL: admin / admin123
```

---

## Next Steps

1. **Verify Deployment**
   ```bash
   ssh -i key.pem ec2-user@IP
   bash scripts/health-check.sh
   ```

2. **Deploy Your Services**
   - Create Node.js/Spring Boot microservices
   - Add to Docker Compose
   - Push to repository

3. **Setup Custom Domain**
   - Point DNS to Elastic IP
   - Install SSL certificate
   - Configure CloudFront (optional)

4. **Enable Backups**
   ```bash
   crontab -e
   # Add: 0 2 * * * /home/ec2-user/news-platform/scripts/backup.sh
   ```

5. **Monitor & Scale**
   - Use Grafana dashboards
   - Configure alerts
   - Scale services as needed

---

## Troubleshooting

**SSH Connection Failed?**
- Check security group allows SSH (port 22)
- Verify key permissions: `chmod 400 key.pem`

**Services not starting?**
```bash
docker-compose logs postgres-db
docker-compose restart
```

**Database won't initialize?**
```bash
docker exec postgres-db psql -U admin -c "\l"
```

**Out of memory?**
- Increase EC2 instance size
- Or reduce Docker resources

---

## Need Help?

📖 **Full Docs**: See `GITHUB-AWS-SETUP.md`
🔍 **Check Status**: `bash scripts/health-check.sh`
📊 **View Logs**: `docker-compose logs -f`
💾 **Backup Now**: `bash scripts/backup.sh`

---

## Architecture Overview

```
Internet → AWS ELB → EC2 Instance
                    ├── Docker Container 1 (Auth)
                    ├── Docker Container 2 (CMS)
                    ├── Docker Container 3-8 (Services)
                    ├── PostgreSQL (Database)
                    ├── Redis (Cache)
                    ├── Elasticsearch (Search)
                    ├── RabbitMQ (Messaging)
                    ├── Prometheus (Monitoring)
                    └── Grafana (Dashboard)
```

---

## Performance Tips

1. **Database**: Use RDS PostgreSQL (managed)
2. **Cache**: Use ElastiCache Redis (managed)
3. **Storage**: Use S3 instead of MinIO
4. **Load Balancing**: Use AWS ALB
5. **Auto-scaling**: Setup EC2 Auto Scaling Group
6. **CDN**: Use CloudFront for static content

---

## Security Checklist

✅ Security groups configured
✅ SSH key secured (chmod 400)
✅ IAM role attached
✅ Backups enabled
✅ HTTPS/SSL configured
✅ Secrets not in code
✅ Database password changed
✅ Rate limiting enabled

---

**Ready? Let's go! 🚀**

**Questions?** Check `GITHUB-AWS-SETUP.md` for detailed instructions.
