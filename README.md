# FinPath Infrastructure - CloudScale

[![Terraform](https://img.shields.io/badge/Terraform-1.6+-purple.svg)](https://www.terraform.io/)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-1.28-blue.svg)](https://kubernetes.io/)
[![Docker](https://img.shields.io/badge/Docker-24+-blue.svg)](https://www.docker.com/)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**Infrastructure as Code for FinPath** — Docker, Kubernetes, Terraform, and CI/CD pipelines.

## 🎯 Overview

This repository contains all infrastructure configuration for the FinPath platform:

- **Docker** — Local development environment
- **Kubernetes** — Production orchestration
- **Terraform** — AWS infrastructure provisioning
- **GitHub Actions** — CI/CD pipelines
- **Monitoring** — Prometheus & Grafana

## 📁 Structure

```
finpath-infra/
├── docker/
│   ├── docker-compose.yml      # Full stack local dev
│   └── init-db.sql             # Database init
├── kubernetes/
│   ├── base/                   # Base K8s manifests
│   │   ├── namespace.yaml
│   │   ├── configmap.yaml
│   │   ├── core-deployment.yaml
│   │   ├── ai-deployment.yaml
│   │   ├── growth-deployment.yaml
│   │   ├── web-deployment.yaml
│   │   ├── ingress.yaml
│   │   └── kustomization.yaml
│   └── overlays/
│       ├── dev/
│       ├── staging/
│       └── prod/
├── terraform/
│   ├── environments/
│   │   ├── dev/
│   │   └── prod/
│   │       ├── main.tf
│   │       └── variables.tf
│   └── modules/
├── github-workflows/
│   ├── core-ci.yml
│   ├── ai-ci.yml
│   ├── growth-ci.yml
│   └── web-ci.yml
├── monitoring/
│   ├── prometheus/
│   │   └── prometheus.yml
│   └── grafana/
│       └── provisioning/
└── scripts/
```

## 🚀 Quick Start

### Local Development

```bash
# Clone all repos into parent directory
cd ..
git clone https://github.com/Vid-02/Finpath_CoreEngine.git finpath-core
git clone https://github.com/Vid-02/Finpath_AI.git finpath-ai
git clone https://github.com/Vid-02/Finpath_Web.git finpath-web
git clone https://github.com/Vid-02/Finpath_Growth.git finpath-growth
cd finpath-infra

# Create .env file
cp docker/.env.example docker/.env
# Edit .env with your API keys

# Start full stack
cd docker
docker-compose up -d

# View logs
docker-compose logs -f

# Access services
# - Web:        http://localhost:3000
# - Core API:   http://localhost:8080
# - AI API:     http://localhost:8000
# - Growth API: http://localhost:8081
# - Grafana:    http://localhost:3001
# - Prometheus: http://localhost:9090
```

### Debug Tools

```bash
# Start with debug tools (Kafka UI, pgAdmin, Redis Commander)
docker-compose --profile debug up -d

# Access debug tools
# - Kafka UI:         http://localhost:8090
# - pgAdmin:          http://localhost:5050
# - Redis Commander:  http://localhost:8082
```

## ☸️ Kubernetes Deployment

### Prerequisites

- kubectl configured
- Kubernetes cluster (EKS, GKE, or local)
- Secrets configured

### Deploy with Kustomize

```bash
# Deploy to development
kubectl apply -k kubernetes/overlays/dev

# Deploy to production
kubectl apply -k kubernetes/overlays/prod

# Check status
kubectl get pods -n finpath
kubectl get services -n finpath
kubectl get ingress -n finpath
```

### Create Secrets

```bash
kubectl create secret generic finpath-secrets -n finpath \
  --from-literal=db-username=finpath \
  --from-literal=db-password=YOUR_DB_PASSWORD \
  --from-literal=auth0-domain=YOUR_AUTH0_DOMAIN \
  --from-literal=auth0-audience=YOUR_AUTH0_AUDIENCE \
  --from-literal=openai-api-key=YOUR_OPENAI_KEY \
  --from-literal=pinecone-api-key=YOUR_PINECONE_KEY \
  --from-literal=posthog-api-key=YOUR_POSTHOG_KEY \
  --from-literal=sendgrid-api-key=YOUR_SENDGRID_KEY
```

## 🏗️ Terraform (AWS)

### Prerequisites

- AWS CLI configured
- Terraform 1.6+
- S3 bucket for state

### Initialize

```bash
cd terraform/environments/prod

# Initialize
terraform init

# Plan
terraform plan -out=tfplan

# Apply
terraform apply tfplan
```

### Resources Created

| Resource | Description |
|----------|-------------|
| VPC | Network with public/private subnets |
| EKS | Kubernetes cluster |
| RDS | PostgreSQL database |
| ElastiCache | Redis cluster |
| S3 | Asset storage |

### Estimated Costs (Production)

| Resource | Monthly Cost |
|----------|--------------|
| EKS | ~$75 |
| RDS (db.t3.medium) | ~$50 |
| ElastiCache | ~$15 |
| NAT Gateway | ~$35 |
| **Total** | **~$175/mo** |

## 🔄 CI/CD Pipelines

### Workflows

| Workflow | Trigger | Actions |
|----------|---------|---------|
| core-ci.yml | Push to finpath-core | Build, Test, Docker, Deploy |
| ai-ci.yml | Push to finpath-ai | Lint, Test, Security, Docker, Deploy |
| growth-ci.yml | Push to finpath-growth | Build, Lint, Security, Docker, Deploy |
| web-ci.yml | Push to finpath-web | Lint, Build, Docker, Deploy |

### Required Secrets

Configure these in GitHub repository settings:

```
KUBE_CONFIG_STAGING    # Kubeconfig for staging
KUBE_CONFIG_PROD       # Kubeconfig for production
OPENAI_API_KEY_TEST    # OpenAI key for tests
PINECONE_API_KEY_TEST  # Pinecone key for tests
```

## 📊 Monitoring

### Prometheus

Scrapes metrics from all services:
- Core Engine: `/actuator/prometheus`
- AI Service: `/metrics`
- Growth Service: `/metrics`

### Grafana

Pre-configured dashboards:
- System Overview
- Service Health
- Database Performance
- API Latency

Access: http://localhost:3001 (admin/finpath_grafana)

## 🔧 Common Operations

### Scale Services

```bash
# Scale core service
kubectl scale deployment finpath-core --replicas=5 -n finpath

# Auto-scaling is configured via HPA
kubectl get hpa -n finpath
```

### Rolling Update

```bash
# Update image
kubectl set image deployment/finpath-core \
  finpath-core=ghcr.io/finpath/core:v1.2.0 -n finpath

# Check rollout status
kubectl rollout status deployment/finpath-core -n finpath

# Rollback if needed
kubectl rollout undo deployment/finpath-core -n finpath
```

### View Logs

```bash
# All pods for a service
kubectl logs -l app=finpath-core -n finpath --tail=100

# Specific pod
kubectl logs finpath-core-xxx-yyy -n finpath -f
```

### Port Forwarding

```bash
# Access service locally
kubectl port-forward svc/finpath-core-service 8080:8080 -n finpath
```

## 🔐 Security

- All secrets in Kubernetes Secrets
- TLS via cert-manager + Let's Encrypt
- Network policies for pod isolation
- RBAC for service accounts
- Container security contexts

## 📄 License

MIT License - see [LICENSE](LICENSE) for details.

---

**Built with ❤️ for FinPath infrastructure**
