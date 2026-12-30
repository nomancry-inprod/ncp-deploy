<p align="center">
  <img src="assets/logo.jpg" alt="ncp-deploy" width="220" />
</p>

# ncp-deploy

Deployment assets extracted from `nomancry/deploy` for Nomancry services and legacy C99 product daemons.

Note on naming boundary: `Dockerfile.products` and `nc-gateway.service` target the 7 legacy ISO C99 `nc-*` daemons in `nomancry-inprod/ncp-products`. For the 6 pure-NC infrastructure daemons (`ncp-db`, `ncp-broker`, `ncp-vault`, `ncp-gateway`, `ncp-metrics`, `ncp-storage`), see their individual repositories.

## Contents

- `Dockerfile`: Multi-stage static musl build for Nomancry services on `gcr.io/distroless/static-debian12:nonroot`. Build from a multi-repo context containing `nomancry/` and `ncp-examples/` (as `examples/`).
- `Dockerfile.products`: Multi-stage hardened Debian slim build for the 7 legacy C99 product daemons (`nc-gateway`, `nc-kv`, `nc-ledgerd`, `nc-telemetryd`, `nc-searchd`, `nc-authd`, `nc-mq`) built via `Makefile.products`.
- `nc-gateway.service`: Hardened systemd unit for running legacy C99 `nc-gateway`.
- `k8s/staging/`: Kubernetes staging manifests and [README](k8s/staging/README.md) for the 3-replica `prod-service` Deployment, PostgreSQL 16 StatefulSet, and soak-runner RBAC. Replace the `@sha256:0000...` sentinel digest in `k8s/staging/prod-service-deployment.yaml` before deploying.
