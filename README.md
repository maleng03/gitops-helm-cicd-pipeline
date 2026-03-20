# GitOps CI/CD Pipeline with Helm and Auto-Rollback

## Overview
This project demonstrates a production-style Kubernetes GitOps pipeline using Helm with environment-specific configurations, zero-downtime rolling deployments, readiness probes, post-deployment validation, and automatic rollback.

## Features
- Helm-based deployments
- Environment-specific configs (dev / prod)
- Zero-downtime rolling updates
- Readiness probes for traffic gating
- Post-deploy validation hooks
- Automatic rollback on failure
- Idempotent deployment script

## Architecture
- Helm Chart (webapp)
- Dev & Prod environments
- Kubernetes Deployment + Service
- Git-driven workflow

## Usage

### Deploy Dev
```bash
./scripts/deploy.sh dev