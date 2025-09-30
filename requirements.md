# Kubernetes Learning Lab - Requirements

## System Requirements

### Operating System
- **Linux**: Ubuntu 20.04+, CentOS 8+, or similar
- **macOS**: 10.15+ (Catalina or newer)
- **Windows**: Windows 10/11 with WSL2 (recommended) or native Docker Desktop

### Hardware
- **CPU**: 2+ cores recommended (4+ cores for better performance)
- **Memory**: 4GB RAM minimum, 8GB+ recommended
- **Disk Space**: 10GB available space
- **Network**: Internet access for downloading images and charts

## Required Tools

### Core Dependencies

#### kubectl >= 1.28
Kubernetes command-line tool for cluster interaction.

**Installation:**
```bash
# Linux (x86_64)
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# macOS (Homebrew)
brew install kubectl

# Windows (Chocolatey)
choco install kubernetes-cli
```

#### Container Runtime
Choose one:

**Docker Desktop** (Recommended for beginners)
- Linux/macOS/Windows: https://www.docker.com/products/docker-desktop/
- Includes Docker Engine + GUI management
- Pre-configured for local development

**Podman** (Alternative)
```bash
# Linux (most distributions)
sudo apt-get install podman  # Debian/Ubuntu
sudo dnf install podman      # Fedora/RHEL

# macOS
brew install podman
```

#### Kubernetes Cluster (Choose One)

**kind >= 0.23** (Recommended)
Kubernetes in Docker - fastest setup, great for CI/CD.

```bash
# Linux (x86_64)
[ $(uname -m) = x86_64 ] && curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.23.0/kind-linux-amd64
chmod +x ./kind
sudo mv ./kind /usr/local/bin/kind

# macOS (Homebrew)
brew install kind

# Windows (Chocolatey)
choco install kind
```

**minikube** (Alternative)
Full-featured local Kubernetes with add-on ecosystem.

```bash
# Linux (x86_64)
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube

# macOS (Homebrew)
brew install minikube

# Windows (Chocolatey)
choco install minikube
```

#### Helm >= 3.12
Kubernetes package manager for complex applications.

```bash
# Linux/macOS (script)
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# macOS (Homebrew)
brew install helm

# Windows (Chocolatey)
choco install kubernetes-helm
```

## Optional Tools (Recommended)

### Command Line Utilities

#### watch
Monitor command output in real-time.
```bash
# Most Linux distributions (pre-installed)
sudo apt-get install procps  # Ubuntu/Debian
sudo dnf install procps-ng   # Fedora/RHEL

# macOS
brew install watch
```

#### curl
HTTP client for testing services.
```bash
# Usually pre-installed on Linux/macOS
# Windows: included in Windows 10 1803+
```

#### Load Testing Tools
Choose one for HPA demos:

**hey** (Recommended)
```bash
# Go install (all platforms)
go install github.com/rakyll/hey@latest

# macOS
brew install hey
```

**wrk** (Alternative)
```bash
# Linux
sudo apt-get install wrk  # Ubuntu/Debian

# macOS
brew install wrk
```

#### jq
JSON processor for parsing kubectl output.
```bash
# Linux
sudo apt-get install jq   # Ubuntu/Debian
sudo dnf install jq       # Fedora/RHEL

# macOS
brew install jq

# Windows
choco install jq
```

#### kustomize
Configuration management (optional - kubectl has built-in support).
```bash
# All platforms (Go install)
go install sigs.k8s.io/kustomize/kustomize/v5@latest

# macOS
brew install kustomize
```

## Cluster Add-ons

These are installed automatically via the Makefile targets.

### metrics-server
Required for HPA (Horizontal Pod Autoscaler) demos.
- **Installation**: `make install-metrics`
- **Purpose**: Provides CPU/memory metrics for scaling decisions
- **Note**: Pre-configured for local clusters (insecure TLS)

### ingress-nginx
Required for Ingress demos.
- **Installation**: `make install-ingress`
- **Purpose**: HTTP/HTTPS load balancing and routing
- **Access**: Port-forwarding for kind, `minikube tunnel` for minikube

### local-path-provisioner
Required for StatefulSet/Storage demos (kind only).
- **Installation**: `make install-storage`
- **Purpose**: Provides local persistent volumes
- **Note**: Minikube has built-in storage provisioner

### Network Policy Support (Optional)
Required for NetworkPolicy demos - **most local setups skip this**.

**Compatible CNIs:**
- Calico
- Cilium
- Weave Net

**Note**: Default CNI plugins (kindnet, bridge) don't enforce NetworkPolicy rules.

## Resource Requirements by Demo

### Minimal Setup (Namespaces, basic Deployments)
- **CPU**: 1 core
- **Memory**: 2GB
- **Pods**: ~10

### Full Demo Suite
- **CPU**: 2+ cores
- **Memory**: 4GB
- **Pods**: ~50 (including system pods)
- **Persistent Volumes**: 5-10 (1Gi each)

### Load Testing (HPA demos)
- **CPU**: Additional 1-2 cores during load generation
- **Memory**: Additional 1GB during load spikes

## Port Requirements

### kind (Docker-based)
- **API Server**: Random high port (auto-configured)
- **NodePort Services**: 30000-32767 range
- **Port Forwarding**: As needed (8080, 3000, etc.)

### minikube
- **API Server**: Usually 8443
- **NodePort Services**: Direct access via `minikube service`
- **Ingress**: `minikube tunnel` exposes services on localhost

### Host Ports Used
- **8080**: Common for port-forwarding demos
- **3000**: Helm chart demos
- **30080**: NodePort service example

## Network Requirements

### Internet Access Needed For:
- Downloading container images (Docker Hub, etc.)
- Installing Helm charts
- Pulling Kubernetes manifests from GitHub

### Offline Considerations:
- Pre-pull images: `docker pull <image>` or `minikube cache add <image>`
- Download Helm charts locally
- Use `--image-pull-policy=Never` for local images

## Verification Commands

### Cluster Health
```bash
kubectl cluster-info
kubectl get nodes
kubectl get pods -A
```

### Tool Versions
```bash
kubectl version --client
helm version
kind version     # or minikube version
docker version   # or podman version
```

### Add-on Status
```bash
# After installing add-ons
kubectl get pods -n kube-system
kubectl get pods -n ingress-nginx
kubectl top nodes  # Should work after metrics-server
```

## Troubleshooting

### Common Issues

**Docker not running**: Start Docker Desktop or systemd service
```bash
# Linux systemd
sudo systemctl start docker

# Check status
docker ps
```

**kubectl connection refused**: Cluster not running or wrong context
```bash
kubectl config current-context
kubectl config get-contexts
```

**Image pull errors**: Check internet connectivity and Docker Hub access
```bash
docker pull hello-world
```

**Port conflicts**: Check for existing services on required ports
```bash
# Linux/macOS
netstat -tulpn | grep :8080

# Kill conflicting processes if safe
sudo lsof -ti:8080 | xargs kill -9
```

### Performance Tuning

**For kind:**
```bash
# Create cluster with more resources
kind create cluster --config=- <<EOF
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
- role: control-plane
- role: worker
- role: worker
EOF
```

**For minikube:**
```bash
# Start with more resources
minikube start --cpus=4 --memory=8192 --disk-size=20g
```

**Docker Desktop Resource Limits:**
- Go to Docker Desktop → Settings → Resources
- Increase CPU/Memory allocation as needed
- Restart Docker Desktop after changes
