SHELL := /bin/bash
CLUSTER := ascii
REGISTRY := ascii-reg
REG_PORT := 5111

.PHONY: k3d-up k3d-down deploy test destroy kind-up kind-down minikube-up minikube-down argo-install argo-password argo-port-forward

k3d-up:
	k3d cluster create $(CLUSTER) --agents 1 --servers 1 \
	  --port "8080:80@loadbalancer" \
	  --registry-create $(REGISTRY):0.0.0.0:$(REG_PORT)

k3d-down:
	k3d cluster delete $(CLUSTER) || true
	k3d registry delete $(REGISTRY) || true

deploy:
	kubectl apply -f k8s/hello/deployment.yaml
	kubectl apply -f k8s/hello/service.yaml

test:
	kubectl rollout status deploy/hello-deploy --timeout=120s
	kubectl get svc/hello-svc
	@echo "Visit http://localhost:8080 (k3d LB mapped)"
	@curl -sS http://localhost:8080/ | head -n 5 || true

destroy: k3d-down

# Argo CD PoC
argo-install:
	kubectl create namespace argocd || true
	kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

argo-password:
	@kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d; echo

argo-port-forward:
	kubectl -n argocd port-forward svc/argocd-server 8081:443
