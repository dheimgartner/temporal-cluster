# Roadmap

> https://claude.ai/share/0a6872fa-adb5-4410-8d27-d01154dfc33d

> Tools: docker, kind, kubernetes (kubectl), temporal, systemd & systemctl

Build a kubernetes cluster for temporal. It should 1. contain the temporal
host and 2. be able to hold the workers that I deploy.

## 1. Cluster
- [ ] Install `docker`, `kind`, `kubectl` and the `temporal` CLI
- [ ] `sudo usermod -aG docker $USER`, then log out and back in
- [ ] Check: `docker ps` works without sudo
- [ ] Create `kind.yaml` (below)
- [ ] `kind create cluster --name temporal-lab --config kind.yaml`
- [ ] Check: `kubectl get nodes` shows `Ready`

## 2. Temporal host
- [ ] Create `temporal.yaml` (below)
- [ ] `kubectl apply -f temporal.yaml`
- [ ] Check: `kubectl get pods` shows `temporal` as `Running`
- [ ] Check: `temporal operator cluster health`
- [ ] Check: UI opens at http://localhost:8080

## 3. Workers
- [ ] Write the worker code, with the CRM call stubbed
- [ ] Create `requirements.txt` and `Dockerfile` (below)
- [ ] `docker build -t orders-worker:dev .`
- [ ] `kind load docker-image orders-worker:dev --name temporal-lab`
- [ ] Create `worker.yaml` (below), then `kubectl apply -f worker.yaml`
- [ ] Check: `kubectl logs deploy/orders-worker` shows no errors
- [ ] Start a test workflow and check it in the UI:
      `temporal workflow start --type ApprovalWorkflow --task-queue orders --workflow-id test-1 --input '"crm-123"'`

After each code change:
- `docker build -t orders-worker:dev .`
- `kind load docker-image orders-worker:dev --name temporal-lab`
- `kubectl rollout restart deployment/orders-worker`

## 4. Start on boot
- [ ] `sudo systemctl enable docker`
- [ ] `docker update --restart unless-stopped temporal-lab-control-plane`
- [ ] Reboot, then check `kubectl get pods` and that old workflows are still there

## 5. (optional) temporal.test
- [ ] `echo "127.0.0.1 temporal.test" | sudo tee -a /etc/hosts`
- [ ] Check: UI opens at http://temporal.test:8080

---

## kind.yaml
```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
    extraPortMappings:
      - { containerPort: 30080, hostPort: 8080, listenAddress: "127.0.0.1" }
      - { containerPort: 30733, hostPort: 7233, listenAddress: "127.0.0.1" }
```

## temporal.yaml
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: temporal-data }
spec:
  accessModes: ["ReadWriteOnce"]
  resources: { requests: { storage: 1Gi } }
---
apiVersion: apps/v1
kind: Deployment
metadata: { name: temporal }
spec:
  replicas: 1
  strategy: { type: Recreate }
  selector: { matchLabels: { app: temporal } }
  template:
    metadata: { labels: { app: temporal } }
    spec:
      containers:
        - name: temporal
          image: temporalio/temporal:latest
          imagePullPolicy: IfNotPresent
          args: ["server", "start-dev", "--ip", "0.0.0.0",
                 "--db-filename", "/data/temporal.db"]
          volumeMounts:
            - { name: data, mountPath: /data }
      volumes:
        - name: data
          persistentVolumeClaim: { claimName: temporal-data }
---
apiVersion: v1
kind: Service
metadata: { name: temporal }
spec:
  type: NodePort
  selector: { app: temporal }
  ports:
    - { name: grpc, port: 7233, nodePort: 30733 }
    - { name: ui, port: 8233, nodePort: 30080 }
```

## requirements.txt
```
temporalio
httpx
```

## Dockerfile
```dockerfile
FROM python:3.13-slim
WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY *.py ./
COPY scripts/ /opt/scripts/
RUN chmod +x /opt/scripts/*.sh

ENV PYTHONUNBUFFERED=1
USER 1000
CMD ["python", "worker.py"]
```

## worker.yaml
```yaml
apiVersion: apps/v1
kind: Deployment
metadata: { name: orders-worker }
spec:
  replicas: 2
  selector: { matchLabels: { app: orders-worker } }
  template:
    metadata: { labels: { app: orders-worker } }
    spec:
      terminationGracePeriodSeconds: 90
      containers:
        - name: worker
          image: orders-worker:dev
          imagePullPolicy: IfNotPresent
          env:
            - { name: TEMPORAL_ADDRESS, value: "temporal:7233" }
            - { name: TEMPORAL_NAMESPACE, value: "default" }
```