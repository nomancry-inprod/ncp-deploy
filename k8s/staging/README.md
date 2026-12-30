# NC 24h Kubernetes Staging Soak

Manifests for running `examples/production_service/staging_soak.py` against a 3-replica `prod-service` Deployment backed by PostgreSQL 16 (SCRAM-SHA-256).

## 1. Build and push image by digest

```sh
COMMIT=$(git rev-parse HEAD)
docker build -f deploy/Dockerfile   --build-arg APP_SRC=examples/production_service/server.nc   -t ghcr.io/nomancry-inprod/nc-prod-service:"${COMMIT}" .
docker push ghcr.io/nomancry-inprod/nc-prod-service:"${COMMIT}"
IMAGE=$(docker inspect --format='{{index .RepoDigests 0}}' ghcr.io/nomancry-inprod/nc-prod-service:"${COMMIT}")
echo "IMAGE=$IMAGE COMMIT=$COMMIT"
```

## 2. Apply manifests

```sh
kubectl apply -f deploy/k8s/staging/namespace.yaml
kubectl -n nc-staging create configmap postgres-schema   --from-file=schema.sql=examples/production_service/schema.sql
# Copy postgres-secret.example.yaml, set a real password, then apply:
kubectl apply -f postgres-secret.yaml
kubectl apply -f deploy/k8s/staging/postgres-service.yaml
kubectl apply -f deploy/k8s/staging/postgres-statefulset.yaml
kubectl apply -f deploy/k8s/staging/prod-service-configmap.yaml
# Set image digest in prod-service-deployment.yaml, then apply:
kubectl apply -f deploy/k8s/staging/prod-service-deployment.yaml
kubectl apply -f deploy/k8s/staging/prod-service-service.yaml
kubectl apply -f deploy/k8s/staging/soak-runner-rbac.yaml
kubectl -n nc-staging rollout status deploy/prod-service
```

Note: `deploy/Dockerfile` compiles with `--os-sandbox-strict`, which installs an in-process Linux `seccomp-bpf` filter (`PR_SET_NO_NEW_PRIVS`). Ensure your node runtime permits `seccomp()` under `RuntimeDefault`.

## 3. Preflight (20s) and full 24h soak

On cgroup v2 clusters where cAdvisor omits `container_memory_rss`, pass `--rss-metric container_memory_working_set_bytes`.

```sh
# 20s preflight
python3 examples/production_service/staging_soak.py   --context staging --namespace nc-staging --selector app=prod-service   --container prod-service --replicas 3   --image "$IMAGE" --commit "$COMMIT"   --host prod-service.nc-staging.svc.cluster.local --port 8080   --prometheus http://prometheus.monitoring.svc.cluster.local:9090   --rss-metric container_memory_working_set_bytes   --duration 20 --warmup 4 --sample-interval 2 --concurrency 8   --report-dir reports/staging-preflight

# 24h soak (86400s)
python3 examples/production_service/staging_soak.py   --context staging --namespace nc-staging --selector app=prod-service   --container prod-service --replicas 3   --image "$IMAGE" --commit "$COMMIT"   --host prod-service.nc-staging.svc.cluster.local --port 8080   --prometheus http://prometheus.monitoring.svc.cluster.local:9090   --rss-metric container_memory_working_set_bytes   --report-dir reports/staging-24h
```
