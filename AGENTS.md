# AGENTS.md - ncp-deploy

## Purpose

Container, systemd, and Kubernetes staging deployment assets extracted from `nomancry/deploy`.

## Boundary

- `Dockerfile.products` and `nc-gateway.service` cover the 7 legacy ISO C99 `nc-*` daemons in `nomancry-inprod/ncp-products`.
- They do not replace the 6 pure-NC `ncp-*` daemons (`ncp-db`, `ncp-broker`, `ncp-vault`, `ncp-gateway`, `ncp-metrics`, `ncp-storage`).

## Conventions

- Validate all YAML manifests with `pyyaml` (or `kubectl --dry-run=client`) before merging.
- Keep `securityContext` hardening (`runAsNonRoot: true`, `allowPrivilegeEscalation: false`, `capabilities.drop: ["ALL"]`, `seccompProfile.type: RuntimeDefault`) on workloads.
- Keep the `@sha256:0000...` sentinel digest in `k8s/staging/prod-service-deployment.yaml` clearly documented so unbuilt images are never deployed accidentally.
- Use `nc`, `nomancry-inprod`, and `.nc` naming consistently.
