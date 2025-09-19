# PoC: GitOps з Argo CD на локальному Kubernetes (k3d)

Ціль: розгорнути **Argo CD** на рекомендованому локальному кластері (**k3d**), надати доступ до UI і продемонструвати деплой з репозиторію AsciiArtify.

## Попередні вимоги
- `docker`, `k3d`, `kubectl` (опційно `helm`).

## 1) Кластер k3d
```bash
make k3d-up
kubectl get nodes
```

## 2) Встановити Argo CD
```bash
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl -n argocd get pods -w
```

## 3) Доступ до UI
```bash
make argo-port-forward
# або вручну:
kubectl -n argocd port-forward svc/argocd-server 8081:443
```
Відкрий: https://localhost:8081

## 4) Початковий пароль admin
```bash
make argo-password
# або:
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d; echo
```

## 5) Додати репозиторій та App
UI → Settings → Repositories → CONNECT REPO  
URL: `https://github.com/<username>/AsciiArtify`  
Applications → NEW APP: Name `hello`, Path `k8s/hello`, Cluster `https://kubernetes.default.svc`, Namespace `default` → CREATE → SYNC.

## 6) Перевірити
```bash
kubectl get pods,svc -n default
curl -sS http://localhost:8080/ | head -n 5
```

## Очікуваний результат
- Працюючий Argo CD (UI на https://localhost:8081)
- Синхронізована аплікація `hello` з репозиторію AsciiArtify.
