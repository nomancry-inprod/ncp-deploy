<p align="center">
  <img src="assets/logo.jpg" alt="ncp-deploy" width="220" />
</p>

# ncp-deploy

Deployment assets extracted from `nomancry/deploy` for Nomancry services and product daemons.

## Contents

- `Dockerfile` — Multi-stage static musl build for Nomancry services on `gcr.io/distroless/static-debian12:nonroot`. Build from the `nomancry` repository root with `-f ../ncp-deploy/Dockerfile`.
- `Dockerfile.products` — Multi-stage hardened Debian slim build for the 7 product daemons (`nc-gateway`, `nc-kv`, `nc-ledgerd`, `nc-telemetryd`, `nc-searchd`, `nc-authd`, `nc-mq`) built via `Makefile.products`.
- `nc-gateway.service` — Hardened systemd unit for running `nc-gateway`.
- `k8s/staging/` — Kubernetes staging manifests and [README](k8s/staging/README.md) for the 3-replica `prod-service` Deployment, PostgreSQL 16 StatefulSet, and soak-runner RBAC.
