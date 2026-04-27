# Architecture

This project implements an end-to-end DevOps pipeline on AWS using GitLab CI, Docker, Amazon ECR, and Kubernetes.

## High-Level Diagram

```mermaid
flowchart LR
    Dev["Developer Push"] --> GitLab["GitLab Repository"]
    GitLab --> CI["GitLab CI Pipeline"]
    CI --> Test["Backend Smoke Test"]
    CI --> Build["Docker Build"]
    Build --> ECR["Amazon ECR"]
    ECR --> K3s["K3s Cluster on AWS EC2"]

    subgraph Cluster["Kubernetes Cluster"]
        Ingress["NGINX Ingress"]
        Frontend["Frontend Deployment + Service"]
        Backend["Backend Deployment + Service"]
        Ingress --> Frontend
        Frontend --> Backend
    end

    K3s --> Ingress
    Prom["Prometheus"] --> K3s
    Grafana["Grafana"] --> Prom
```

## Component Breakdown

### GitLab CI

- runs tests on the backend
- builds frontend and backend Docker images
- tags images with commit SHA and `latest`
- pushes images to Amazon ECR
- deploys the rendered manifests to the Kubernetes cluster

### Amazon ECR

- stores versioned container images
- acts as the deployment source of truth for the cluster

### AWS EC2 + K3s

- hosts a lightweight Kubernetes cluster
- runs the frontend and backend workloads
- exposes the application through NGINX ingress

### Prometheus and Grafana

- Prometheus scrapes cluster and app metrics
- Grafana provides dashboards for availability and performance

## Request Flow

1. A user request reaches the public DNS name configured for ingress.
2. NGINX Ingress routes `/` to the frontend service.
3. Frontend JavaScript calls `/api/info` and `/api/health`.
4. The backend service returns version, environment, and uptime metadata.

## CI/CD Flow

1. Commit lands on `main`.
2. GitLab CI tests the Python backend.
3. GitLab CI authenticates to ECR.
4. GitLab CI builds and pushes frontend and backend images.
5. GitLab CI renders image tags into Kubernetes templates.
6. GitLab CI applies manifests with `kubectl`.
7. Kubernetes performs a rolling update.

## Production Hardening Ideas

- use a managed database rather than in-container state
- add Horizontal Pod Autoscaler and metrics-server
- enable TLS with cert-manager and Route 53 DNS records
- use IRSA or workload identity if moving to EKS
- deploy via Helm or GitOps for stronger release controls

