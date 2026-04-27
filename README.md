# AWS Kubernetes GitLab CI ECR DevOps Project

This repository is a complete end-to-end DevOps sample that takes a two-tier application from source control to a Kubernetes cluster running on AWS.

It includes:

- `frontend/`: static UI served by NGINX
- `backend/`: Flask API with health and metadata endpoints
- `k8s/`: Kubernetes manifests for frontend, backend, ingress, and namespace setup
- `infra/terraform/`: Terraform to provision an EC2 host for K3s on AWS
- `.gitlab-ci.yml`: GitLab pipeline to test, build, push to Amazon ECR, and deploy
- `docs/architecture.md`: architecture explanation and Mermaid diagram

## Architecture

The project follows this delivery flow:

1. Developers push code to GitLab.
2. GitLab CI tests the backend and builds Docker images for the frontend and backend.
3. The pipeline authenticates with Amazon ECR and pushes versioned images.
4. A deploy stage renders Kubernetes manifests with the new image tags.
5. `kubectl` applies the manifests to a K3s cluster running on AWS EC2.
6. NGINX Ingress exposes the frontend, which talks to the backend service inside the cluster.
7. Prometheus and Grafana can scrape and visualize app and cluster metrics.

See [docs/architecture.md](/Users/srvnypulipaka/Documents/Codex/2026-04-27/files-mentioned-by-the-user-screenshot/aws-k8s-gitlab-ecr-devops/docs/architecture.md) for the full diagram.

## Repository Layout

```text
.
├── backend
│   ├── app.py
│   ├── requirements.txt
│   └── Dockerfile
├── docs
│   └── architecture.md
├── frontend
│   ├── Dockerfile
│   ├── nginx.conf
│   └── src
│       └── index.html
├── infra
│   └── terraform
│       ├── main.tf
│       ├── outputs.tf
│       └── variables.tf
├── k8s
│   ├── base
│   │   ├── backend.yaml
│   │   ├── frontend.yaml
│   │   ├── ingress.yaml
│   │   └── namespace.yaml
│   └── templates
│       ├── backend-deployment.yaml
│       └── frontend-deployment.yaml
├── scripts
│   ├── deploy.sh
│   └── render-manifests.sh
└── .gitlab-ci.yml
```

## Prerequisites

- AWS account
- GitLab project with CI/CD enabled
- Amazon ECR repositories for `frontend` and `backend`
- A GitLab runner with Docker-in-Docker support
- A K3s or Kubernetes cluster reachable by the deploy job
- `kubectl`, `aws`, and `envsubst` available in the deploy environment

## Required GitLab CI/CD Variables

Set these in your GitLab project settings:

- `AWS_ACCOUNT_ID`
- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`
- `AWS_DEFAULT_REGION`
- `ECR_REGISTRY` (example: `123456789012.dkr.ecr.us-east-1.amazonaws.com`)
- `FRONTEND_REPOSITORY` (example: `devops-demo/frontend`)
- `BACKEND_REPOSITORY` (example: `devops-demo/backend`)
- `KUBE_CONFIG_B64` (base64-encoded kubeconfig for the target cluster)
- `APP_HOST` (DNS host for ingress, example: `devops-demo.example.com`)

Optional:

- `K8S_NAMESPACE` defaults to `devops-demo`
- `FRONTEND_REPLICAS` defaults to `2`
- `BACKEND_REPLICAS` defaults to `2`

## Deployment Workflow

### 1. Provision AWS infrastructure

Use the Terraform under [infra/terraform](/Users/srvnypulipaka/Documents/Codex/2026-04-27/files-mentioned-by-the-user-screenshot/aws-k8s-gitlab-ecr-devops/infra/terraform/main.tf) to create:

- an EC2 instance
- a security group
- an IAM role for ECR access
- user data that installs Docker and K3s

### 2. Create ECR repositories

```bash
aws ecr create-repository --repository-name devops-demo/frontend
aws ecr create-repository --repository-name devops-demo/backend
```

### 3. Configure kubeconfig in GitLab

Base64 encode the cluster kubeconfig:

```bash
base64 < ~/.kube/config
```

Paste the result into `KUBE_CONFIG_B64`.

### 4. Run the pipeline

Any push to `main` triggers:

- backend smoke tests
- Docker build and push for frontend/backend
- Kubernetes deployment with the new image tags

## Local Run

### Backend

```bash
cd backend
pip install -r requirements.txt
python app.py
```

### Frontend

Serve `frontend/src/index.html` with any static web server, or build the Docker image:

```bash
docker build -t devops-demo-frontend ./frontend
docker run --rm -p 8080:80 devops-demo-frontend
```

## Monitoring

The cluster design assumes Prometheus and Grafana are installed separately, for example with Helm:

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm upgrade --install kube-prometheus prometheus-community/kube-prometheus-stack -n monitoring --create-namespace
```

## Notes

- The pipeline is intentionally split into test, build, and deploy stages for traceability.
- K3s is used here to match the lightweight EC2-based architecture shown in the reference image.
- For production, you would typically add TLS via cert-manager, secret management via External Secrets or AWS Secrets Manager, and GitOps via Argo CD or Flux.

