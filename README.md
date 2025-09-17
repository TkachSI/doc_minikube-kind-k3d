# Concept: Local Kubernetes Options for AsciiArtify (minikube vs kind vs k3d)

## Вступ

Мета — вибрати інструмент для локального Kubernetes-кластеру в PoC стартапу **AsciiArtify** (ML‑сервіс перетворення зображень в ASCII‑art). Розглядаємо **minikube**, **kind**, **k3d**; враховуємо ризики ліцензування Docker Desktop та можливість використання **Podman** як альтернативи.

### Огляд інструментів
- **minikube** — single‑node/мульти‑node локальні кластери на різних драйверах (Docker/Podman/HyperKit/VirtualBox/VM/далі). Простий старт, добра документація.
- **kind (Kubernetes in Docker)** — кластери всередині контейнерів. Дуже швидкий для CI, reproducible конфіги кластерів/образів.
- **k3d** — обгортка над **k3s** (легковажний дистрибутив Kubernetes) у Docker‑контейнерах. Мінімальні ресурси, швидкий старт, зручний порт‑маппінг/реєстр.

## Характеристики (таблиця порівняння)

| Критерій | minikube | kind | k3d |
|---|---|---|---|
| Платформи (OS/Arch) | Linux/macOS/Windows; amd64/arm64 | Linux/macOS/Windows; amd64/arm64 | Linux/macOS/Windows; amd64/arm64 |
| Залежність від Docker | Не обов’язково (drivers: Docker/Podman/VM) | Переважно Docker (є експерименти з Podman) | Очікує Docker; з Podman через `podman-docker` — частково |
| Вимоги до ресурсів | Середні; повний kubelet/kube‑stack | Середні; “ванільний” k8s у контейнерах | Низькі; k3s (lightweight) |
| Швидкість старту | Швидко (особл. з Docker/Podman) | Дуже швидко | Дуже швидко |
| Мульти‑node | Так | Так | Так |
| Вбудований реєстр | Addon/окремо | Можна додати локальний registry конфігом | `k3d registry` (дуже просто) |
| Addons/Extras | Багато (ingress, dashboard, metrics‑server) | Мінімум; легко піднімати свої маніфести | Легко вмикати LB/ingress; простий порт‑форвардинг |
| Придатність для CI | Добре, але важчий ніж kind | Чудово (де‑факто стандарт) | Добре (легкий, швидкий) |
| Автоматизація (Make/GHA) | Легка | Легка | Легка |
| Документація/Community | Дуже хороша | Дуже хороша | Дуже хороша |
| Поріг входу | Низький | Низький | Низький |
| Networking/Ingress | Addon‑підхід | Гнучко через маніфести/контейнери | Дуже просто через прапорці/порт‑маппінг |
| Використання Podman | **Підтримується офіційно як драйвер** | Частково/експериментально | Через сумісний шар `podman-docker` (не завжди стабільно) |

## Переваги та недоліки

### minikube
**Плюси**
- Підтримує різні драйвери: Docker, **Podman**, HyperKit, virtualbox, qemu, …
- Багатий набір **addons** (ingress, dashboard, metrics‑server) для демо.
- Добра документація; простий UX (`minikube start`, `minikube addons enable ingress`).

**Мінуси**
- Трохи важчий за k3d (повна kube‑інсталяція).
- Інколи повільніший cold‑start на VM‑драйверах.
- Нетиповий для CI порівняно з kind.

### kind
**Плюси**
- Швидкий, **ідеальний для CI**; reproducible кластери через YAML.
- Чистий “ванільний” Kubernetes — ближче до прод.
- Вбудовані можливості для локального реєстру; легкий контроль topology.

**Мінуси**
- Тісна залежність від **Docker** (з Podman частково).
- Менше «із коробки» (інгреси, дашборди — ставити руками, що не мінус для DevOps, але підвищує поріг для не‑DevOps команд).

### k3d
**Плюси**
- Побудовано на **k3s** → низькі ресурси, дуже швидкі кластери.
- Дуже простий **локальний реєстр** та **порт‑маппінг**.
- Прекрасний DX для локальних PoC та edge‑сценаріїв.

**Мінуси**
- Очікує наявності Docker; з Podman працює через сумісний шар (нестабільно).
- Це **k3s**, а не “ванільний” kube — дрібні відмінності (зазвичай не критичні для PoC).

## Ризики ліцензування Docker та альтернатива Podman

- **Docker Engine (Linux)** — відкритий. **Docker Desktop (macOS/Windows)** — має окремі умови ліцензування для комерційного використання. Для стартапу це може бути додатковою статтею витрат.
- **Альтернатива**: **Podman** + `podman machine` на macOS/Windows і **офіційна підтримка Podman‑драйвера у minikube**. Для **kind** і **k3d** можливий шлях через сумісність `podman-docker`, але це потребує додаткового тестування.
- Рекомендація: якщо ви хочете **уникнути Docker Desktop**, обирайте **minikube + Podman**; якщо Docker Desktop дозволений/зручний — **k3d** або **kind**.

## Рекомендація для PoC AsciiArtify

- Для **найшвидшого локального циклу розробки** та демо з мінімальними ресурсами → **k3d** (рекомендовано).
- Для **CI** і “ванільного” kube‑досвіду → **kind**.
- Якщо **уникаємо Docker Desktop** і хочемо офіційний шлях з Podman → **minikube (driver=podman)**.

---

## Демонстрація (k3d, рекомендовано)

### Попередні вимоги
- Docker (або протестувати `podman-docker`, але рекомендуємо Docker для стабільності з k3d).
- `k3d` та `kubectl` встановлені локально.

### Кроки (автоматизовано в `Makefile`)
```bash
make k3d-up           # створити кластер k3d-ascii (1 сервер, 1 агент, з локальним registry)
make deploy           # застосувати маніфести hello-world (Deployment + Service)
make test             # дочекатися готовності та виконати порт‑форвардинг/перевірку
make destroy          # прибрати кластер та локальний registry
```

### Ручні команди (еквівалент)
```bash
k3d cluster create ascii --agents 1 --servers 1       --port "8080:80@loadbalancer"       --registry-create ascii-reg:0.0.0.0:5111

kubectl apply -f k8s/hello/deployment.yaml
kubectl apply -f k8s/hello/service.yaml

# перевірка
kubectl get pods -n default -w
curl -sS http://localhost:8080/ | head -n 5
```

### Очікуваний результат
- Сторінка NGINX `Welcome to nginx!` доступна на `http://localhost:8080`.

## Висновки

- **k3d** — оптимальний вибір для локального PoC AsciiArtify: мінімальні ресурси, швидкість, простота роботи з портами/реєстром.
- **kind** — обрати для CI та максимально “ванільного” досвіду Kubernetes.
- **minikube** — обрати, якщо потрібно офіційно підтримуваний шлях із **Podman** (уникаючи Docker Desktop) або коли зручно користуватися addons.

---

**Додатки**
- Скрипти: `scripts/k3d-demo.sh`, `scripts/kind-demo.sh`, `scripts/minikube-demo.sh`
- Маніфести: `k8s/hello/deployment.yaml`, `k8s/hello/service.yaml`
- Makefile з таргетами для автоматизації
