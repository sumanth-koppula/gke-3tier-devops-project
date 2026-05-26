# GKE 3-Tier DevOps Project

A production-style three-tier web application deployed on Google Kubernetes Engine using Terraform, Docker, Kubernetes, Kustomize, Artifact Registry, FastAPI, Nginx, and PostgreSQL.

## Overview

This project demonstrates how to provision cloud infrastructure, build container images, and deploy a containerized application to GKE.

The application has three layers:

- Frontend: static HTML/CSS/JavaScript served by Nginx
- Backend: FastAPI REST API for item CRUD operations
- Database: PostgreSQL running inside the Kubernetes cluster

## Architecture

```mermaid
flowchart LR
    User["User"] --> Ingress["GCE Ingress"]
    Ingress --> Frontend["Frontend Service<br/>Nginx"]
    Frontend --> Backend["Backend Service<br/>FastAPI"]
    Backend --> Postgres["PostgreSQL StatefulSet"]

    Terraform["Terraform"] --> GKE["GKE Cluster"]
    Terraform --> VPC["Custom VPC/Subnet"]
    Terraform --> IAM["IAM Service Account"]
    Docker["Docker Build"] --> Registry["Artifact Registry"]
    Registry --> Frontend
    Registry --> Backend
```

## Tech Stack

- Google Kubernetes Engine
- Terraform
- Kubernetes manifests
- Kustomize overlays
- Docker
- Google Artifact Registry
- FastAPI
- PostgreSQL
- Nginx
- Bash deployment scripts

## Project Structure

```text
.
├── backend/                 # FastAPI backend API
├── frontend/                # Static frontend served by Nginx
├── kubernetes/              # Kubernetes base manifests and dev overlay
├── scripts/                 # Build, deploy, and teardown scripts
└── terraform/               # Terraform environments and reusable modules
```

## Features

- Infrastructure as Code for GKE, VPC, NAT, IAM, and node pools
- Private GKE nodes with Workload Identity enabled
- Containerized frontend and backend services
- Kubernetes Deployments, Services, Ingress, ConfigMap, and Secret references
- PostgreSQL StatefulSet with persistent storage
- Kustomize overlay for environment-specific deployment settings
- Build and push automation for Artifact Registry
- Public-repository-safe secret handling with ignored local secret files

## Security Notes

Sensitive and local-only files are intentionally excluded from Git:

- `terraform.tfvars`
- `.terraform/`
- Terraform state files
- Kubernetes secret manifests with real values
- `.env` files
- service account keys and credential files

Use `kubernetes/base/secret.example.yaml` as a template and create a local secret manifest with real values only on your machine.

## Prerequisites

- Google Cloud project
- Google Cloud CLI
- Terraform
- Docker
- kubectl
- A GKE-enabled Google Cloud account

Enable the required Google Cloud APIs:

```bash
gcloud services enable \
  container.googleapis.com \
  artifactregistry.googleapis.com \
  compute.googleapis.com \
  iam.googleapis.com
```

## Terraform Setup

Create a local Terraform variables file. This file is ignored by Git.

```bash
cd terraform/env/dev
cp terraform.tfvars.example terraform.tfvars
```

Example values:

```hcl
project_id   = "your-gcp-project-id"
region       = "us-central1"
zone         = "us-central1-a"
cluster_name = "p2-gke-cluster"
```

Initialize and apply Terraform:

```bash
terraform init
terraform plan
terraform apply
```

## Build and Push Images

Build frontend and backend images and push them to Artifact Registry:

```bash
./scripts/build-push.sh your-gcp-project-id us-central1
```

The script tags images using the current Git commit SHA and also pushes a `latest` tag.

## Kubernetes Secret Setup

Fetch cluster credentials:

```bash
gcloud container clusters get-credentials p2-gke-cluster \
  --region us-central1 \
  --project your-gcp-project-id
```

Create the namespace before applying the local secret:

```bash
kubectl apply -f kubernetes/base/namespace.yaml
```

Create a local secret file from the example:

```bash
cp kubernetes/base/secret.example.yaml kubernetes/base/secret.yaml
```

Update `kubernetes/base/secret.yaml` with real database credentials, then apply it:

```bash
kubectl apply -f kubernetes/base/secret.yaml
```

The local `secret.yaml` file is ignored by Git.

## Deploy to GKE

Deploy the application with the dev Kustomize overlay:

```bash
./scripts/deploy.sh your-gcp-project-id us-central1 p2-gke-cluster
```

Check the application:

```bash
kubectl get pods -n p2-app
kubectl get ingress -n p2-app
```

## API Endpoints

Backend endpoints:

- `GET /health`
- `GET /api/items`
- `POST /api/items`
- `DELETE /api/items/{item_id}`

## Teardown

Remove Kubernetes resources:

```bash
./scripts/teardown.sh your-gcp-project-id us-central1 p2-gke-cluster
```

Destroy Terraform-managed infrastructure:

```bash
cd terraform/env/dev
terraform destroy
```

## Resume Highlights

This project demonstrates practical DevOps and cloud engineering skills:

- Designed a three-tier application architecture on GKE
- Provisioned infrastructure using Terraform modules
- Built and published Docker images to Artifact Registry
- Deployed workloads using Kubernetes and Kustomize
- Configured Ingress, Services, Deployments, StatefulSet, and ConfigMaps
- Applied safe secret-handling practices for a public GitHub repository
