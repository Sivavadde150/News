# ULTIMATE ENTERPRISE NEWS PLATFORM

Complete Enterprise Publishing + Digital Media Ecosystem for AWS Deployment

**Status**: Ready for AWS Deployment  
**Last Updated**: 2026-05-10  
**Version**: 1.0.0

---

## 🚀 Quick Start - AWS Deployment

### Prerequisites
- AWS Account with EC2 access
- RHEL 9 or Ubuntu 24.04 instance (t3.large or larger)
- 8+ CPU cores, 32GB+ RAM, 500GB+ storage
- Security group with ports: 80, 443, 5432, 6379, 9092, 9200, 3000, 8080, 8000 open

### One-Command Setup
```bash
# 1. SSH into your AWS instance
ssh -i your-key.pem ec2-user@your-instance-ip

# 2. Clone repository
git clone https://github.com/Sivavadde150/News.git news-platform
cd news-platform

# 3. Run setup script
chmod +x scripts/setup.sh
./scripts/setup.sh
```

### Manual Setup Steps
```bash
# Update system
sudo dnf update -y  # RHEL
sudo apt update     # Ubuntu

# Run infrastructure setup
docker-compose -f docker-compose.production.yml up -d

# Wait for services
sleep 30

# Initialize database
docker exec postgres-db psql -U admin -c "CREATE DATABASE content_db;"

# Deploy to Kubernetes
kubectl apply -f kubernetes/
```

---

## 📋 Project Structure

```
news-platform/
├── README.md
├── docker-compose.yml                  # Local development
├── docker-compose.production.yml       # AWS production
├── .github/
│   └── workflows/
│       └── deploy.yml                 # CI/CD pipeline
│
├── auth-service/                      # JWT Authentication
│   ├── src/
│   │   ├── app.js
│   │   ├── server.js
│   │   ├── middleware/
│   │   ├── routes/
│   │   └── config/
│   ├── Dockerfile
│   ├── .env.example
│   └── package.json
│
├── cms-service/                       # Content Management
│   ├── src/
│   │   ├── app.js
│   │   ├── server.js
│   │   ├── routes/
│   │   └── services/
│   ├── Dockerfile
│   ├── .env.example
│   └── package.json
│
├── workflow-service/                  # Editorial Workflow
│   ├── src/
│   ├── Dockerfile
│   ├── .env.example
│   └── package.json
│
├── fingerpost-service/                # Feed Processing
├── textwires-service/                 # Wire Distribution
├── webwires-service/                  # HTML Rendering
├── wireserver-service/                # Feed Replication
├── media-service/                     # Image Upload
├── search-service/                    # Elasticsearch
├── pdf-service/                       # PDF Generation
├── print-service/                     # Print Pipeline
│
├── frontend-admin/                    # Admin Portal (Next.js)
│   ├── pages/
│   ├── components/
│   ├── public/
│   ├── next.config.js
│   └── package.json
│
├── frontend-web/                      # Public Website (Next.js)
│   ├── pages/
│   ├── components/
│   ├── public/
│   ├── next.config.js
│   └── package.json
│
├── kubernetes/
│   ├── namespace.yaml
│   ├── configmap.yaml
│   ├── secrets.yaml
│   ├── auth-service/
│   ├── cms-service/
│   ├── ingress.yaml
│   ├── hpa.yaml
│   └── storage.yaml
│
├── docker/
│   ├── Dockerfile.node
│   ├── Dockerfile.spring
│   └── nginx.conf
│
├── monitoring/
│   ├── prometheus.yml
│   ├── alert_rules.yml
│   ├── grafana-dashboards/
│   └── grafana-datasources/
│
├── logging/
│   ├── filebeat.yml
│   ├── logstash.conf
│   └── kibana-dashboards/
│
├── database/
│   ├── schema.sql
│   ├── init.sql
│   └── migrations/
│
├── scripts/
│   ├── setup.sh              # Initial setup
│   ├── backup.sh             # Database backup
│   ├── restore.sh            # Database restore
│   ├── deploy.sh             # Kubernetes deploy
│   └── health-check.sh       # Service health
│
└── docs/
    ├── ARCHITECTURE.md
    ├── DEPLOYMENT.md
    ├── API.md
    ├── TROUBLESHOOTING.md
    └── AWS-SETUP.md
```

---

## 🏗️ Architecture Overview

```
AWS ALB / CloudFront
    ↓
Kubernetes Ingress (Kong API Gateway)
    ↓
Auth Service ← → CMS Service ← → Workflow Service
    ↓                ↓                ↓
   JWT           Articles         Approval
    ↓                ↓
FingerPost → TextWires → WebWires → WireServers
    ↓           (Feed Processing & Distribution)
    ↓
RabbitMQ / Kafka (Event Processing)
    ↓
[Search] [PDF] [Media] [Print] [Analytics] [Notifications]
    ↓
PostgreSQL ← → Redis ← → Elasticsearch ← → MinIO
    ↓                        ↓
CDN Publishing         Frontend Delivery
    ↓
Users (Frontend Web Portal)
```

---

## 📦 Technology Stack

| Component | Technology |
|-----------|-----------|
| **Frontend** | Next.js + React + TailwindCSS |
| **Backend** | Node.js + Express / Spring Boot |
| **Auth** | JWT + Keycloak |
| **Database** | PostgreSQL 16 |
| **Cache** | Redis 7 |
| **Message Queue** | RabbitMQ + Kafka |
| **Search** | Elasticsearch 8 |
| **Storage** | MinIO |
| **API Gateway** | Kong / NGINX |
| **Monitoring** | Prometheus + Grafana |
| **Logging** | ELK Stack (Elasticsearch + Logstash + Kibana) |
| **Orchestration** | Kubernetes (K8s) 1.30+ |
| **Container** | Docker |
| **CI/CD** | GitHub Actions |
| **PDF Rendering** | Gotenberg |
| **CDN** | AWS CloudFront |
| **Load Balancer** | AWS ALB |

---

## 🚀 AWS Deployment Checklist

### Phase 1: Infrastructure
- [ ] Create VPC with 3 subnets (public, private-app, private-db)
- [ ] Create EC2 instance (t3.xlarge, RHEL 9)
- [ ] Attach security group (ports: 80, 443, 5432, 6379, 9092, 9200, 3000, 8080)
- [ ] Attach IAM role (S3, ECR, RDS access)
- [ ] Create RDS PostgreSQL 16 instance
- [ ] Create ElastiCache Redis cluster
- [ ] Create Kubernetes cluster (EKS) - Optional
- [ ] Configure ALB

### Phase 2: Services
- [ ] Build & push Docker images to ECR
- [ ] Deploy services to Kubernetes
- [ ] Configure ingress rules
- [ ] Setup domain with Route 53
- [ ] Configure SSL/TLS certificate (ACM)

### Phase 3: Operations
- [ ] Setup CloudWatch monitoring
- [ ] Configure backup strategy (RDS, S3)
- [ ] Setup disaster recovery
- [ ] Enable logging (CloudWatch Logs)
- [ ] Configure auto-scaling policies

### Phase 4: Go-Live
- [ ] Run smoke tests
- [ ] Performance testing
- [ ] Security scan
- [ ] User acceptance testing
- [ ] Production deployment

---

## 📊 Key Features

✅ **Complete Publishing Workflow**
- Article creation, editing, versioning
- Editorial approval process (multi-tier)
- Legal & compliance review
- Scheduled publishing

✅ **Wire Distribution System**
- FingerPost feed ingestion
- TextWires deduplication
- WebWires HTML rendering
- WireServers replication

✅ **Multi-Channel Publishing**
- Print publishing with PDF rendering
- Digital web publishing
- Mobile-responsive design
- AMP support

✅ **Enterprise Features**
- Role-based access control (RBAC)
- Audit logging
- Content versioning
- Media asset management
- SEO optimization

✅ **Monitoring & Operations**
- Real-time metrics (Prometheus)
- Interactive dashboards (Grafana)
- Centralized logging (ELK)
- Alerting system
- Performance monitoring

✅ **High Availability**
- Kubernetes orchestration
- Horizontal pod autoscaling
- Database replication
- Multi-region failover
- Health checks & recovery

✅ **Security**
- JWT authentication
- Role-based authorization
- HTTPS/TLS encryption
- SQL injection protection
- XSS protection
- Rate limiting
- DDoS protection

---

## 🛠️ Service Details

### Authentication Service (Port 4000)
- User registration & login
- JWT token generation
- Token verification
- Password hashing (bcrypt)
- Role management

### CMS Service (Port 4001)
- Article CRUD operations
- Draft management
- Publishing workflows
- Revision history
- SEO metadata

### Workflow Service (Port 4002)
- Multi-tier approval workflow
- Status tracking
- Audit logging
- Permission checks

### FingerPost Service (Port 4003)
- Feed XML parsing
- Content metadata extraction
- Deduplication logic
- Routing engine

### TextWires Service (Port 4004)
- Feed distribution
- Priority processing
- Regional routing
- Queue management

### WebWires Service (Port 4005)
- HTML generation
- JSON API rendering
- AMP conversion
- SEO processing

### Search Service (Port 4006)
- Article indexing
- Full-text search
- Faceted search
- Real-time index updates

### Media Service (Port 4007)
- Image upload & processing
- Thumbnail generation
- MIME type validation
- S3/MinIO integration

### PDF Service (Port 4008)
- HTML to PDF conversion
- Layout rendering
- Watermarking
- Batch processing

---

## 📡 API Examples

### Authentication
```bash
# Register
curl -X POST http://localhost:4000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"user@example.com","password":"secure123","role":"editor"}'

# Login
curl -X POST http://localhost:4000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"user@example.com","password":"secure123"}'

# Response
{
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "user": {"id": 1, "email": "user@example.com", "role": "editor"}
}
```

### Article Management
```bash
# Create article
curl -X POST http://localhost:4001/api/v1/articles \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Breaking News",
    "body": "Article content",
    "category": "politics",
    "author_id": 1,
    "summary": "Brief summary"
  }'

# Get articles
curl -X GET http://localhost:4001/api/v1/articles

# Publish article
curl -X POST http://localhost:4001/api/v1/articles/1/publish \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Search
```bash
# Search articles
curl -X GET "http://localhost:4006/api/search?q=election&category=politics"
```

---

## 🔧 Environment Configuration

### Development (.env.dev)
```
NODE_ENV=development
LOG_LEVEL=debug
DB_HOST=localhost
REDIS_HOST=localhost
```

### Production (.env.prod)
```
NODE_ENV=production
LOG_LEVEL=info
DB_HOST=postgres-rds.amazonaws.com
REDIS_HOST=elasticache-redis.amazonaws.com
```

---

## 📊 Monitoring Dashboard URLs

After deployment:

| Service | URL |
|---------|-----|
| **Grafana** | http://your-ip:3000 |
| **Prometheus** | http://your-ip:9090 |
| **Kibana** | http://your-ip:5601 |
| **RabbitMQ** | http://your-ip:15672 |
| **MinIO** | http://your-ip:9001 |
| **Frontend Admin** | http://your-domain/admin |
| **Frontend Web** | http://your-domain |

---

## 🚨 Troubleshooting

### Service Health Check
```bash
# Check all services
./scripts/health-check.sh

# Check specific service
curl http://localhost:4000/health
curl http://localhost:4001/health
```

### View Logs
```bash
# Docker logs
docker logs auth-service
docker logs cms-service

# Kubernetes logs
kubectl logs deployment/auth-service
kubectl logs -f deployment/cms-service
```

### Database Issues
```bash
# Connect to PostgreSQL
psql -h localhost -U admin -d content_db

# Check connections
SELECT * FROM pg_stat_activity;

# View table sizes
SELECT schemaname, tablename, pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) 
FROM pg_tables 
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
```

---

## 📚 Documentation

- **[AWS Deployment Guide](docs/AWS-SETUP.md)** - Complete AWS setup instructions
- **[Architecture](docs/ARCHITECTURE.md)** - System architecture details
- **[API Documentation](docs/API.md)** - Complete API reference
- **[Deployment Guide](docs/DEPLOYMENT.md)** - Deployment procedures
- **[Troubleshooting](docs/TROUBLESHOOTING.md)** - Common issues & solutions

---

## 🤝 Contributing

1. Create a feature branch: `git checkout -b feature/your-feature`
2. Commit changes: `git commit -am 'Add your feature'`
3. Push to branch: `git push origin feature/your-feature`
4. Submit pull request

---

## 📝 License

Proprietary - Enterprise License

---

## 📞 Support

For issues, questions, or support:
- Create GitHub Issue
- Email: support@example.com
- Slack: #news-platform-support

---

**Ready for AWS Deployment** ✅
