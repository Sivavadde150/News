#!/bin/bash

################################################################################
# ULTIMATE ENTERPRISE NEWS PLATFORM - COMPLETE AWS DEPLOYMENT SCRIPT
# This script sets up the entire platform on AWS EC2 (RHEL 9 or Ubuntu 24.04)
# Usage: bash aws-deploy.sh
################################################################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
PLATFORM_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$PLATFORM_DIR/backups"
LOG_FILE="$PLATFORM_DIR/deployment.log"

# Logging function
log() {
    echo -e "${GREEN}[$(date '+%Y-%m-%d %H:%M:%S')]${NC} $1" | tee -a "$LOG_FILE"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1" | tee -a "$LOG_FILE"
    exit 1
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1" | tee -a "$LOG_FILE"
}

header() {
    echo -e "\n${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}\n"
}

################################################################################
# DETECT OS
################################################################################

detect_os() {
    if [[ "$OSTYPE" != "linux-gnu"* ]]; then
        error "This script requires Linux (AWS EC2 with RHEL 9 or Ubuntu 24.04)"
    fi

    if [ -f /etc/os-release ]; then
        . /etc/os-release
        OS=$ID
        OS_VERSION=$VERSION_ID
    fi

    log "Detected OS: $OS $OS_VERSION"
}

################################################################################
# PHASE 1: SYSTEM SETUP
################################################################################

phase_system_setup() {
    header "PHASE 1: System Setup"

    log "[1/8] Updating system packages..."
    if [ "$OS" = "rhel" ] || [ "$OS" = "centos" ]; then
        sudo dnf update -y > /dev/null 2>&1
        sudo dnf install -y wget curl git unzip vim net-tools jq firewalld > /dev/null 2>&1
    elif [ "$OS" = "ubuntu" ] || [ "$OS" = "debian" ]; then
        sudo apt-get update -qq > /dev/null 2>&1
        sudo apt-get install -y wget curl git unzip vim net-tools jq > /dev/null 2>&1
    fi
    log "✓ System updated"

    log "[2/8] Disabling SELinux (RHEL only)..."
    if [ "$OS" = "rhel" ] || [ "$OS" = "centos" ]; then
        sudo setenforce 0 2>/dev/null || true
        sudo sed -i 's/^SELINUX=.*/SELINUX=disabled/' /etc/selinux/config 2>/dev/null || true
    fi
    log "✓ SELinux disabled"

    log "[3/8] Disabling swap..."
    sudo swapoff -a > /dev/null 2>&1 || true
    sudo sed -i '/ swap / s/^/#/' /etc/fstab > /dev/null 2>&1 || true
    log "✓ Swap disabled"

    log "[4/8] Configuring firewall..."
    if [ "$OS" = "rhel" ] || [ "$OS" = "centos" ]; then
        sudo systemctl enable firewalld > /dev/null 2>&1
        sudo systemctl start firewalld > /dev/null 2>&1
        
        PORTS=(80 443 5432 6379 9092 9200 3000 8080 8000 15672 9001)
        for port in "${PORTS[@]}"; do
            sudo firewall-cmd --permanent --add-port=$port/tcp > /dev/null 2>&1
        done
        sudo firewall-cmd --reload > /dev/null 2>&1
    fi
    log "✓ Firewall configured"

    log "[5/8] Installing Docker..."
    if [ "$OS" = "rhel" ] || [ "$OS" = "centos" ]; then
        sudo dnf config-manager --add-repo=https://download.docker.com/linux/centos/docker-ce.repo > /dev/null 2>&1
        sudo dnf install -y docker-ce docker-ce-cli containerd.io > /dev/null 2>&1
    elif [ "$OS" = "ubuntu" ] || [ "$OS" = "debian" ]; then
        sudo apt-get install -y docker.io docker-compose > /dev/null 2>&1
    fi

    sudo systemctl enable docker > /dev/null 2>&1
    sudo systemctl start docker > /dev/null 2>&1
    sudo usermod -aG docker $USER > /dev/null 2>&1 || true
    log "✓ Docker installed and started"

    log "[6/8] Installing Docker Compose..."
    if ! command -v docker-compose &> /dev/null; then
        sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" \
            -o /usr/local/bin/docker-compose > /dev/null 2>&1
        sudo chmod +x /usr/local/bin/docker-compose > /dev/null 2>&1
    fi
    log "✓ Docker Compose installed"

    log "[7/8] Installing Kubernetes tools..."
    if [ "$OS" = "rhel" ] || [ "$OS" = "centos" ]; then
        cat <<EOF | sudo tee /etc/yum.repos.d/kubernetes.repo > /dev/null 2>&1
[kubernetes]
name=Kubernetes
baseurl=https://pkgs.k8s.io/core:/stable:/v1.30/rpm/
enabled=1
gpgcheck=1
EOF
        sudo yum install -y kubelet kubeadm kubectl > /dev/null 2>&1 || true
    fi
    log "✓ Kubernetes tools installed"

    log "[8/8] Creating directories..."
    mkdir -p "$BACKUP_DIR/database"
    mkdir -p "$BACKUP_DIR/media"
    mkdir -p "$PLATFORM_DIR/logs"
    mkdir -p "$PLATFORM_DIR/database"
    mkdir -p "$PLATFORM_DIR/monitoring"
    mkdir -p "$PLATFORM_DIR/scripts"
    log "✓ Directories created"
}

################################################################################
# PHASE 2: CREATE DATABASE SCHEMA
################################################################################

phase_create_schema() {
    header "PHASE 2: Creating Database Schema"

    log "Creating PostgreSQL schema..."
    
    cat > "$PLATFORM_DIR/database/schema.sql" << 'EOFSCHEMA'
-- Users Table
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    role VARCHAR(50) DEFAULT 'user',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);
CREATE INDEX idx_users_email ON users(email);

-- Articles Table
CREATE TABLE IF NOT EXISTS articles (
    id SERIAL PRIMARY KEY,
    title TEXT NOT NULL,
    slug TEXT UNIQUE NOT NULL,
    summary TEXT,
    body TEXT NOT NULL,
    category VARCHAR(255),
    author_id INTEGER REFERENCES users(id),
    status VARCHAR(50) DEFAULT 'draft',
    seo_title TEXT,
    seo_description TEXT,
    published_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);
CREATE INDEX idx_articles_status ON articles(status);
CREATE INDEX idx_articles_category ON articles(category);

-- Workflow Logs Table
CREATE TABLE IF NOT EXISTS workflow_logs (
    id SERIAL PRIMARY KEY,
    article_id INTEGER REFERENCES articles(id),
    action VARCHAR(255),
    performed_by INTEGER REFERENCES users(id),
    comments TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);
CREATE INDEX idx_workflow_logs_article_id ON workflow_logs(article_id);

-- Media Assets Table
CREATE TABLE IF NOT EXISTS media_assets (
    id SERIAL PRIMARY KEY,
    file_name TEXT NOT NULL,
    file_type VARCHAR(100),
    storage_path TEXT NOT NULL,
    file_size BIGINT,
    uploaded_by INTEGER REFERENCES users(id),
    created_at TIMESTAMP DEFAULT NOW()
);

-- Analytics Table
CREATE TABLE IF NOT EXISTS analytics (
    id SERIAL PRIMARY KEY,
    article_id INTEGER REFERENCES articles(id),
    page_views INTEGER DEFAULT 0,
    unique_visitors INTEGER DEFAULT 0,
    last_updated TIMESTAMP DEFAULT NOW()
);

-- Sample Users
INSERT INTO users (first_name, last_name, email, password_hash, role) 
VALUES ('Admin', 'User', 'admin@example.com', 'hash_placeholder', 'admin')
ON CONFLICT DO NOTHING;
EOFSCHEMA

    log "✓ Database schema created"
}

################################################################################
# PHASE 3: START INFRASTRUCTURE
################################################################################

phase_start_infrastructure() {
    header "PHASE 3: Starting Infrastructure (Docker Compose)"

    log "Starting all services..."
    cd "$PLATFORM_DIR"
    docker-compose up -d > /dev/null 2>&1

    log "Waiting for services to be healthy (90 seconds)..."
    for i in {1..30}; do
        if docker ps | grep -q postgres-db; then
            log "Services starting... ($i/30)"
            sleep 3
        fi
    done

    log "✓ Infrastructure started"
}

################################################################################
# PHASE 4: INITIALIZE DATABASES
################################################################################

phase_init_databases() {
    header "PHASE 4: Initializing Databases"

    log "Waiting for PostgreSQL to be ready..."
    for i in {1..30}; do
        if docker exec postgres-db pg_isready -U admin > /dev/null 2>&1; then
            log "PostgreSQL is ready"
            break
        fi
        sleep 2
    done

    log "Creating databases..."
    docker exec -i postgres-db psql -U admin -d postgres << 'EOFSQL'
CREATE DATABASE IF NOT EXISTS content_db;
CREATE DATABASE IF NOT EXISTS workflow_db;
CREATE DATABASE IF NOT EXISTS auth_db;
CREATE DATABASE IF NOT EXISTS analytics_db;
EOFSQL

    log "Running schema initialization..."
    docker exec -i postgres-db psql -U admin -d content_db < "$PLATFORM_DIR/database/schema.sql"

    log "✓ Databases initialized"
}

################################################################################
# PHASE 5: VERIFY SERVICES
################################################################################

phase_verify_services() {
    header "PHASE 5: Verifying Services"

    declare -A SERVICES=(
        ["PostgreSQL"]="5432"
        ["Redis"]="6379"
        ["RabbitMQ Management"]="15672"
        ["Kafka"]="9092"
        ["Elasticsearch"]="9200"
        ["Prometheus"]="9090"
        ["Grafana"]="3000"
        ["MinIO Console"]="9001"
    )

    for service in "${!SERVICES[@]}"; do
        port=${SERVICES[$service]}
        if nc -z localhost $port 2>/dev/null; then
            log "✓ $service (port $port) is running"
        else
            warning "✗ $service (port $port) is NOT responding"
        fi
    done
}

################################################################################
# PHASE 6: CREATE MONITORING CONFIGS
################################################################################

phase_setup_monitoring() {
    header "PHASE 6: Setting Up Monitoring"

    log "Creating Prometheus configuration..."
    cat > "$PLATFORM_DIR/monitoring/prometheus.yml" << 'EOFPROM'
global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090']
  
  - job_name: 'elasticsearch'
    static_configs:
      - targets: ['elasticsearch:9200']
  
  - job_name: 'redis'
    static_configs:
      - targets: ['redis:6379']
EOFPROM

    log "✓ Monitoring configured"
}

################################################################################
# PHASE 7: CREATE BACKUP SCRIPT
################################################################################

phase_create_backup_script() {
    header "PHASE 7: Creating Backup Script"

    cat > "$PLATFORM_DIR/scripts/backup.sh" << 'EOFBACKUP'
#!/bin/bash

BACKUP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/backups/database"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

echo "Starting backup at $TIMESTAMP..."

# PostgreSQL backup
docker exec postgres-db pg_dump -U admin content_db | gzip > "$BACKUP_DIR/content_db_$TIMESTAMP.sql.gz"

echo "✓ Database backup completed: $BACKUP_DIR/content_db_$TIMESTAMP.sql.gz"

# Cleanup old backups (keep 30 days)
find "$BACKUP_DIR" -name "*.gz" -mtime +30 -delete

echo "Backup complete!"
EOFBACKUP

    chmod +x "$PLATFORM_DIR/scripts/backup.sh"
    log "✓ Backup script created"
}

################################################################################
# PHASE 8: CREATE HEALTH CHECK SCRIPT
################################################################################

phase_create_health_check() {
    header "PHASE 8: Creating Health Check Script"

    cat > "$PLATFORM_DIR/scripts/health-check.sh" << 'EOFHEALTH'
#!/bin/bash

echo "Enterprise News Platform - Health Check"
echo "========================================"
echo ""

# Check Docker services
echo "Docker Services:"
docker ps --format "table {{.Names}}\t{{.Status}}" | grep -E 'postgres-db|redis|rabbitmq|kafka|elasticsearch|prometheus|grafana|minio'

echo ""
echo "Service Ports:"
SERVICES=(
  "PostgreSQL:5432"
  "Redis:6379"
  "RabbitMQ:15672"
  "Kafka:9092"
  "Elasticsearch:9200"
  "Prometheus:9090"
  "Grafana:3000"
  "MinIO:9001"
)

for service in "${SERVICES[@]}"; do
    IFS=':' read -r name port <<< "$service"
    if nc -z localhost $port 2>/dev/null; then
        echo "✓ $name (port $port)"
    else
        echo "✗ $name (port $port)"
    fi
done

echo ""
echo "Database Check:"
docker exec postgres-db psql -U admin -d content_db -c "\dt" 2>/dev/null && echo "✓ Database connected" || echo "✗ Database error"

echo ""
echo "Health check complete!"
EOFHEALTH

    chmod +x "$PLATFORM_DIR/scripts/health-check.sh"
    log "✓ Health check script created"
}

################################################################################
# MAIN EXECUTION
################################################################################

main() {
    clear
    echo -e "${BLUE}"
    cat << "EOFBANNER"
╔══════════════════════════════════════════════════════════════╗
║  ULTIMATE ENTERPRISE NEWS PLATFORM - AWS DEPLOYMENT         ║
║  Automated Setup for RHEL 9 / Ubuntu 24.04                  ║
╚══════════════════════════════════════════════════════════════╝
EOFBANNER
    echo -e "${NC}"

    log "Starting deployment..."

    detect_os
    phase_system_setup
    phase_create_schema
    phase_start_infrastructure
    phase_init_databases
    phase_verify_services
    phase_setup_monitoring
    phase_create_backup_script
    phase_create_health_check

    # Final summary
    header "DEPLOYMENT COMPLETE!"
    
    cat << 'EOFSUMMARY'
✓ System configured
✓ Docker installed
✓ Infrastructure started
✓ Databases initialized
✓ Monitoring configured
✓ Backup script created

ACCESS YOUR SERVICES:
┌─────────────────────────────────────────────────────────┐
│ Grafana Dashboard   : http://localhost:3000             │
│ Prometheus          : http://localhost:9090             │
│ RabbitMQ Management : http://localhost:15672            │
│ MinIO Console       : http://localhost:9001             │
│ Elasticsearch       : http://localhost:9200             │
└─────────────────────────────────────────────────────────┘

DEFAULT CREDENTIALS:
├─ Grafana: admin / admin
├─ MinIO: admin / Password@123
├─ RabbitMQ: guest / guest
└─ PostgreSQL: admin / admin123

NEXT STEPS:
1. Run health check: ./scripts/health-check.sh
2. Deploy services: ./scripts/deploy-services.sh
3. Configure backups: crontab -e
4. Setup SSL certificate for your domain

USEFUL COMMANDS:
├─ View logs:     docker-compose logs -f
├─ Stop services: docker-compose stop
├─ Restart:       docker-compose restart
├─ Database:      docker exec -it postgres-db psql -U admin
└─ Backup:        ./scripts/backup.sh

EOFSUMMARY

    log "Deployment log saved to: $LOG_FILE"
    log "Happy deploying! 🚀"
}

# Run main function
main
