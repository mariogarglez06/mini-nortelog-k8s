# Mini NorteLog Kubernetes

[![NorteLog CI](https://github.com/mariogarglez06/mini-nortelog-k8s/actions/workflows/ci.yml/badge.svg)](https://github.com/mariogarglez06/mini-nortelog-k8s/actions/workflows/ci.yml)

## Overview

Mini NorteLog is a reproducible Kubernetes infrastructure
simulating the services of a logistics company.

The project demonstrates container orchestration, networking,
persistent storage, autoscaling, reverse proxy routing,
infrastructure automation and continuous integration.

## Architecture

### Infrastructure

```text
Docker Host
└── k3d Kubernetes Cluster
    ├── Control Plane
    ├── Worker 0
    ├── Worker 1
    └── Load Balancer
```

### Application architecture

```text
Client :8080
      |
k3d Load Balancer
      |
Traefik Ingress Controller
      |
      +--- Web Service ------ Nginx Pods (2)
      |
      +--- Envios Service --- Whoami Pods (HPA 2-5)
      |
      +--- Adminer Service -- Adminer Pod
                                  |
                            PostgreSQL Service
                                  |
                            PostgreSQL Pod
                                  |
                            PVC / PV (1 GiB)
```

## Technologies

| Technology | Version |
|---|---|
| Docker | 29.9.1 |
| k3d | 5.9.0 |
| K3s | 1.35.5 |
| kubectl | 1.35.11 |
| GNU Make | 4.3 |
| Nginx | 1.31.10-alpine |
| Whoami | 1.11.0 |
| PostgreSQL | 17.7-alpine |
| Adminer | 4.8.1 |
| Kubeconform | 0.7.0 |
| Gitleaks | 8.24.2 |

## Features

- Multi-node Kubernetes cluster.
- Control plane scheduling restrictions.
- Internal service discovery with CoreDNS.
- ConfigMap-based web configuration.
- Readiness and liveness probes.
- Horizontal Pod Autoscaling.
- Persistent PostgreSQL storage.
- Credential management with Kubernetes Secrets.
- Host-based routing with Traefik.
- Declarative deployment with Kustomize.
- Infrastructure automation with Makefile.
- Automated validation and deployment with GitHub Actions.

## Requirements

- Docker
- k3d
- kubectl
- GNU Make
- Git
- curl

The project was developed and tested using Ubuntu on WSL2
with 12 logical CPUs and approximately 7.6 GiB of RAM.

## Quick Start

```bash
git clone https://github.com/mariogarglez06/mini-nortelog-k8s.git
cd mini-nortelog-k8s

cp .env.example .env
chmod 600 .env
```

Replace the example password in `.env` before deployment.

```bash
make cluster
make secret
make deploy
make test
```

## Application Access

| Application | URL |
|---|---|
| Corporate website | http://web.nortelog.localhost:8080 |
| Shipment tracking | http://envios.nortelog.localhost:8080 |
| Database administration | http://adminer.nortelog.localhost:8080 |

PostgreSQL is accessible internally through the `postgres` Service.

## Infrastructure Management

| Command | Description |
|---|---|
| make cluster | Create Kubernetes cluster |
| make secret | Create database credentials |
| make deploy | Deploy Kubernetes resources |
| make test | Execute HTTP smoke tests |
| make images | Pull and import container images |
| make stop | Stop the cluster |
| make start | Start the cluster |
| make destroy | Delete the cluster and local data |

## Continuous Integration

The CI pipeline contains two dependent jobs:

1. Validate:
   - YAML syntax validation with yamllint.
   - Kubernetes schema validation with Kubeconform.
   - Git history secret scanning with Gitleaks.

2. Deploy:
   - Create a temporary Kubernetes cluster.
   - Validate control plane taint.
   - Create secrets and deploy applications.
   - Execute PostgreSQL and HTTP tests.
   - Delete the temporary cluster.

## Repository Structure

```text
.
├── .github/workflows/
├── docs/
│   ├── adr/
│   ├── pruebas.md
│   └── runbook.md
├── k3d/
│   └── cluster.yaml
├── k8s/
│   ├── web/
│   ├── envios/
│   ├── postgres/
│   ├── adminer/
│   ├── ingress/
│   ├── namespace.yaml
│   └── kustomization.yaml
├── .env.example
├── .gitignore
├── .yamllint.yml
├── Makefile
├── LICENSE
└── README.md
```

## Test Results

The complete local infrastructure was successfully rebuilt
in 57.232 seconds.

Detailed results are available in [Test documentation](docs/pruebas.md).

Operational instructions are available in [Runbook](docs/runbook.md).

## Known Limitations

- Educational infrastructure, not intended for production.
- Single control plane.
- PostgreSQL and Adminer use a single replica.
- Local storage is not replicated between nodes.
- Deleting the cluster destroys local database storage.
- External HTTP access does not implement TLS.
- Kubernetes Secrets are not an external secret management system.
- Whoami is a demonstration service, not a real shipment application.
- Container images require periodic security reviews.
- HTTP smoke tests do not provide complete application coverage.

## Lessons Learned

- Kubernetes resource lifecycle and reconciliation.
- Service discovery and reverse proxy routing.
- Persistent storage and node affinity.
- Application resilience and autoscaling.
- Infrastructure reproducibility.
- Git-based development and continuous integration.

## Author

Mario García González

## License

MIT
