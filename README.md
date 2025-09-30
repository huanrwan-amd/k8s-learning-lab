# Kubernetes Learning Lab

A comprehensive hands-on learning environment for Kubernetes concepts with interactive demos that run on local clusters.

## Introduction

This repository provides a practical learning path through Kubernetes fundamentals and advanced concepts. Each demo is self-contained with clear instructions, observable outcomes, and easy cleanup. Perfect for developers, DevOps engineers, and anyone wanting to understand Kubernetes through hands-on experience.

## Quick Start

### Prerequisites
Check `requirements.md` for detailed tool requirements. You'll need:
- kubectl >= 1.28
- Docker (or Podman)
- kind >= 0.23 OR minikube
- Helm >= 3.12

### Setup Your Environment

1. **Choose your platform**: kind (recommended) or minikube
2. **Create a cluster**:
   ```bash
   # For kind
   make kind-up
   
   # For minikube
   make minikube-up
   ```

3. **Install essential add-ons**:
   ```bash
   make install-metrics    # For HPA demos
   make install-ingress    # For Ingress demos  
   make install-storage    # For StatefulSet demos
   ```

4. **Run your first demo**:
   ```bash
   make demo.01-namespaces.apply
   make demo.01-namespaces.observe
   make demo.01-namespaces.cleanup
   ```

## Guided Learning Path

Work through these concepts in order for the best learning experience:

### Foundation (Start Here)
1. **[Namespaces](#1-namespaces)** - Resource isolation and organization
2. **[Deployments & Services](#2-deployments--services)** - Application deployment and networking
3. **[ConfigMaps & Secrets](#3-configmaps--secrets)** - Configuration management

### Scaling & Performance
4. **[Horizontal Pod Autoscaling](#4-horizontal-pod-autoscaling)** - Automatic scaling based on metrics
5. **[Ingress](#5-ingress)** - External access and load balancing

### Stateful Applications
6. **[StatefulSets & Storage](#6-statefulsets--storage)** - Persistent workloads and data

### Workload Types
7. **[DaemonSets](#7-daemonsets)** - Node-level services
8. **[Jobs & CronJobs](#8-jobs--cronjobs)** - Batch processing and scheduled tasks

### Security & Governance
9. **[Network Policies](#9-network-policies)** - Network security (requires compatible CNI)
10. **[RBAC](#10-rbac)** - Role-based access control

### Advanced Scheduling
11. **[Affinity & Topology](#11-affinity--topology)** - Pod placement control
12. **[Pod Disruption Budgets](#12-pod-disruption-budgets)** - Availability during updates

### Application Patterns
13. **[Init Containers & Sidecars](#13-init-containers--sidecars)** - Application lifecycle patterns

### Tools & Packaging
14. **[Kustomize](#14-kustomize)** - Configuration management
15. **[Helm](#15-helm)** - Package management
16. **[Observability Basics](#16-observability-basics)** - Monitoring and debugging

## Demo Concepts

### 1. Namespaces
**Learning Goals**: Understand resource isolation, multi-tenancy basics
**Location**: `concepts/01-namespaces/`

```bash
# Apply demo namespaces
make demo.01-namespaces.apply
# or: kubectl apply -f concepts/01-namespaces/ns.yaml

# Observe the namespaces
kubectl get namespaces --show-labels
kubectl describe namespace demo-namespace

# Cleanup
make demo.01-namespaces.cleanup
# or: kubectl delete -f concepts/01-namespaces/ns.yaml
```

**What you'll learn**: How namespaces provide logical separation, labeling strategies, and resource organization.

### 2. Deployments & Services
**Learning Goals**: Deploy applications, expose them internally and externally
**Location**: `concepts/02-deployments-and-services/`

```bash
# Deploy echo server application
kubectl apply -f concepts/02-deployments-and-services/deployment.yaml
kubectl apply -f concepts/02-deployments-and-services/service-clusterip.yaml

# Watch deployment progress
kubectl get deployments -w
kubectl get pods -l app=echo-server

# Test ClusterIP service
kubectl port-forward svc/echo-server-clusterip 8080:80
curl http://localhost:8080

# Try NodePort service
kubectl apply -f concepts/02-deployments-and-services/service-nodeport.yaml
# For kind: kubectl port-forward svc/echo-server-nodeport 30080:80
# For minikube: minikube service echo-server-nodeport

# Scale the deployment
kubectl scale deployment echo-server --replicas=5
kubectl get pods -l app=echo-server

# Cleanup
kubectl delete -f concepts/02-deployments-and-services/
```

**What you'll learn**: Deployment strategies, replica management, service types (ClusterIP, NodePort), load balancing, and health checks.

### 3. Horizontal Pod Autoscaling
**Learning Goals**: Automatic scaling based on CPU metrics
**Location**: `concepts/03-hpa-autoscaling/`
**Prerequisites**: metrics-server must be installed

```bash
# Deploy application with resource requests
kubectl apply -f concepts/03-hpa-autoscaling/deployment-with-requests.yaml

# Create HPA
kubectl apply -f concepts/03-hpa-autoscaling/hpa.yaml

# Watch HPA status
kubectl get hpa -w

# Generate load to trigger scaling
kubectl run -i --tty load-generator --rm --image=busybox --restart=Never -- /bin/sh
# Inside the pod:
while true; do wget -q -O- http://echo-server-hpa.default.svc.cluster.local; done

# In another terminal, watch scaling
kubectl get pods -l app=echo-server-hpa -w
kubectl top pods -l app=echo-server-hpa

# Cleanup
kubectl delete -f concepts/03-hpa-autoscaling/
```

**What you'll learn**: Resource requests/limits, HPA configuration, scaling policies, and metrics-based automation.

### 4. Ingress
**Learning Goals**: External access through Ingress controllers
**Location**: `concepts/04-ingress/`
**Prerequisites**: ingress-nginx must be installed

[Additional demos continue...]

## Makefile Targets

### Cluster Management
- `make kind-up` - Create kind cluster
- `make kind-down` - Delete kind cluster  
- `make minikube-up` - Start minikube
- `make minikube-down` - Stop minikube

### Add-on Installation
- `make install-metrics` - Install metrics-server
- `make install-ingress` - Install ingress-nginx
- `make install-storage` - Install local-path-provisioner

### Demo Operations
- `make demo.<concept>.apply` - Apply demo resources
- `make demo.<concept>.observe` - Show observation commands
- `make demo.<concept>.cleanup` - Clean up demo resources

## Troubleshooting

### Common Issues

**HPA not working**: Ensure metrics-server is installed and pods have resource requests defined.

**Ingress not accessible**: 
- For kind: Use `kubectl port-forward` to ingress-nginx service
- For minikube: Use `minikube tunnel` in a separate terminal

**NetworkPolicy demos**: Requires CNI with policy support (Calico, Cilium). Default CNI may not enforce policies.

**Storage demos on kind**: Local-path-provisioner is installed automatically with `make install-storage`

### Debug Commands
```bash
# Check cluster status
kubectl cluster-info
kubectl get nodes

# Check add-on status  
kubectl get pods -n kube-system
kubectl get pods -n ingress-nginx

# Resource debugging
kubectl describe pod <pod-name>
kubectl logs <pod-name>
kubectl events --sort-by=.metadata.creationTimestamp
```

## Cleanup

### Individual Demos
Each demo includes cleanup instructions. Use:
```bash
make demo.<concept>.cleanup
```

### Full Environment
```bash
# Remove all demo resources
kubectl delete all --all

# Delete cluster
make kind-down    # or make minikube-down
```

## Contributing

Found an issue or want to add a demo? Please open an issue or pull request!

## License

MIT License - feel free to use this for learning and teaching.
