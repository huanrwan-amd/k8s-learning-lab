K8S_CONTEXT ?= kind-kind
export K8S_CONTEXT

.PHONY: kind-up kind-down minikube-up minikube-down install-metrics install-ingress install-storage help
.PHONY: demo.01-namespaces.apply demo.01-namespaces.observe demo.01-namespaces.cleanup
.PHONY: demo.02-deployments-and-services.apply demo.02-deployments-and-services.observe demo.02-deployments-and-services.cleanup
.PHONY: demo.03-hpa-autoscaling.apply demo.03-hpa-autoscaling.observe demo.03-hpa-autoscaling.cleanup

# Default help target
help:
	@echo "Kubernetes Learning Lab - Available targets:"
	@echo ""
	@echo "Cluster Management:"
	@echo "  kind-up              Create kind cluster"
	@echo "  kind-down            Delete kind cluster"
	@echo "  minikube-up          Start minikube cluster"
	@echo "  minikube-down        Stop minikube cluster"
	@echo ""
	@echo "Add-on Installation:"
	@echo "  install-metrics      Install metrics-server (required for HPA)"
	@echo "  install-ingress      Install ingress-nginx controller"
	@echo "  install-storage      Install local-path-provisioner (kind only)"
	@echo ""
	@echo "Demos (apply -> observe -> cleanup):"
	@echo "  demo.01-namespaces.*"
	@echo "  demo.02-deployments-and-services.*"
	@echo "  demo.03-hpa-autoscaling.*"
	@echo ""
	@echo "Quick start: make kind-up && make install-metrics install-ingress install-storage"

## Cluster Management
kind-up:
	@echo "Creating kind cluster..."
	./scripts/cluster/create-kind.sh
	@echo "Cluster created. Run 'kubectl cluster-info' to verify."

kind-down:
	@echo "Deleting kind cluster..."
	./scripts/cluster/delete-kind.sh

minikube-up:
	@echo "Starting minikube cluster..."
	./scripts/cluster/create-minikube.sh
	@echo "Cluster started. Run 'kubectl cluster-info' to verify."

minikube-down:
	@echo "Stopping minikube cluster..."
	./scripts/cluster/delete-minikube.sh

## Add-on Installation
install-metrics:
	@echo "Installing metrics-server..."
	./scripts/addons/install-metrics-server.sh
	@echo "Waiting for metrics-server to be ready..."
	kubectl wait --for=condition=ready pod -l k8s-app=metrics-server -n kube-system --timeout=120s
	@echo "metrics-server installed successfully."

install-ingress:
	@echo "Installing ingress-nginx..."
	helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
	helm repo update
	./scripts/addons/install-ingress-nginx.sh
	@echo "Waiting for ingress-nginx to be ready..."
	kubectl wait --namespace ingress-nginx --for=condition=ready pod --selector=app.kubernetes.io/component=controller --timeout=120s
	@echo "ingress-nginx installed successfully."

install-storage:
	@echo "Installing local-path-provisioner..."
	./scripts/addons/install-local-path-storage.sh
	@echo "Waiting for local-path-provisioner to be ready..."
	kubectl wait --for=condition=ready pod -l app=local-path-provisioner -n local-path-storage --timeout=120s
	@echo "local-path-provisioner installed successfully."

## Demo 01: Namespaces
demo.01-namespaces.apply:
	@echo "Applying namespace demo..."
	kubectl apply -f concepts/01-namespaces/ns.yaml
	@echo "Namespaces created. Run 'make demo.01-namespaces.observe' to explore."

demo.01-namespaces.observe:
	@echo "=== Namespace Demo Observations ==="
	@echo ""
	@echo "1. List all namespaces:"
	kubectl get namespaces --show-labels
	@echo ""
	@echo "2. Describe a specific namespace:"
	kubectl describe namespace demo-namespace
	@echo ""
	@echo "3. Get namespaces with specific labels:"
	kubectl get namespaces -l purpose=learning
	@echo ""
	@echo "Next: Try 'kubectl config set-context --current --namespace=demo-namespace'"
	@echo "Then: 'kubectl config view --minify | grep namespace'"

demo.01-namespaces.cleanup:
	@echo "Cleaning up namespace demo..."
	kubectl delete -f concepts/01-namespaces/ns.yaml
	@echo "Namespace demo cleaned up."

## Demo 02: Deployments and Services
demo.02-deployments-and-services.apply:
	@echo "Applying deployments and services demo..."
	kubectl apply -f concepts/02-deployments-and-services/deployment.yaml
	kubectl apply -f concepts/02-deployments-and-services/service-clusterip.yaml
	kubectl apply -f concepts/02-deployments-and-services/service-nodeport.yaml
	@echo "Waiting for deployment to be ready..."
	kubectl wait --for=condition=available --timeout=120s deployment/echo-server
	@echo "Deployment and services created. Run 'make demo.02-deployments-and-services.observe' to explore."

demo.02-deployments-and-services.observe:
	@echo "=== Deployments and Services Demo Observations ==="
	@echo ""
	@echo "1. Check deployment status:"
	kubectl get deployments
	@echo ""
	@echo "2. List pods with labels:"
	kubectl get pods -l app=echo-server
	@echo ""
	@echo "3. Check services:"
	kubectl get services
	@echo ""
	@echo "4. Test ClusterIP service (run in separate terminal):"
	@echo "   kubectl port-forward svc/echo-server-clusterip 8080:80"
	@echo "   curl http://localhost:8080"
	@echo ""
	@echo "5. Scale deployment:"
	@echo "   kubectl scale deployment echo-server --replicas=5"
	@echo "   kubectl get pods -l app=echo-server"

demo.02-deployments-and-services.cleanup:
	@echo "Cleaning up deployments and services demo..."
	kubectl delete -f concepts/02-deployments-and-services/
	@echo "Deployments and services demo cleaned up."

## Demo 03: HPA Autoscaling
demo.03-hpa-autoscaling.apply:
	@echo "Applying HPA autoscaling demo..."
	kubectl apply -f concepts/03-hpa-autoscaling/deployment-with-requests.yaml
	@echo "Waiting for deployment to be ready..."
	kubectl wait --for=condition=available --timeout=120s deployment/echo-server-hpa
	kubectl apply -f concepts/03-hpa-autoscaling/hpa.yaml
	@echo "HPA demo created. Run 'make demo.03-hpa-autoscaling.observe' to explore."

demo.03-hpa-autoscaling.observe:
	@echo "=== HPA Autoscaling Demo Observations ==="
	@echo ""
	@echo "1. Check HPA status:"
	kubectl get hpa
	@echo ""
	@echo "2. Monitor HPA (Ctrl+C to stop):"
	@echo "   kubectl get hpa -w"
	@echo ""
	@echo "3. Generate load to trigger scaling:"
	@echo "   kubectl run -i --tty load-generator --rm --image=busybox --restart=Never -- /bin/sh"
	@echo "   # Inside the pod:"
	@echo "   while true; do wget -q -O- http://echo-server-hpa.default.svc.cluster.local; done"
	@echo ""
	@echo "4. Watch scaling in another terminal:"
	@echo "   kubectl get pods -l app=echo-server-hpa -w"
	@echo ""
	@echo "5. Check pod resource usage:"
	@echo "   kubectl top pods -l app=echo-server-hpa"

demo.03-hpa-autoscaling.cleanup:
	@echo "Cleaning up HPA autoscaling demo..."
	kubectl delete -f concepts/03-hpa-autoscaling/
	@echo "HPA autoscaling demo cleaned up."
