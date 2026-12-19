# Bookstore Helm chart

Argo CD renders this chart and manages its Kubernetes resources. The original plain YAML implementation is separate. Manual sync is intentional for the crash course.

## Configuration

- `values.yaml`: common defaults; per-component image, ports, security contexts, probes, resource requests and limits, autoscaling, disruption budgets, topology spread and temporary writable storage.
- `values-dev.yaml`, `values-staging.yaml`, `values-prod.yaml`: environment overrides. Dev uses one replica; staging uses two; prod uses HPA with three to six replicas per component.
- `values.schema.json`: validates merged values; production requires actual SHA-256 image digests for both images. Empty digests in prod are intentional and must be replaced before deploying.
- `ingress`: disabled by default; configure className, host, TLS secret and controller. Enable apiEnabled only if the frontend calls a relative API path and the backend serves that path without rewriting.
- `networkPolicy`: ingress-only isolation; requires a policy-capable CNI. Configure ingressControllerNamespace to match the real controller. Frontend accepts traffic from that namespace; backend accepts same-release frontend Pods, plus controller traffic only when direct API ingress is enabled. Egress is not restricted; further tighten based on actual dependencies. Port-forward is for local testing and may bypass network policy enforcement.

## Prerequisites and assumptions

Both public GHCR images must support the node architecture. Verify frontend port 21001, backend port 22002 (not Jenkins), UID/GID 1000, frontend HTTP `/`, writable `/tmp` and backend TCP listener. TCP probes only establish socket availability; configure verified HTTP health endpoints before production. Backend liveness is disabled until verified. The frontend must consume BACKEND_URL at runtime on the server/proxy side; browser JavaScript cannot resolve Kubernetes DNS. Backend filesystem write requirements are unknown, so read-only root is not enforced there yet. Resource quantities are initial estimates. Metrics Server or another resource metrics provider is needed for HPA; topology spread is soft. For production provision TLS, verified image digests, secrets, RBAC/restricted projects, protected Git branches, release approval, monitoring and a suitable cluster. Do not store secrets in values files. The default AppProject and shared local cluster are tutorial choices.

## Validate (from repository root)

```bash
CHART=bookstore-helm/charts/bookstore
helm lint "$CHART" -f "$CHART/values-dev.yaml" --strict
helm lint "$CHART" -f "$CHART/values-staging.yaml" --strict
helm template bookstore-helm "$CHART" -f "$CHART/values-dev.yaml" --namespace bookstore-helm
```

Once actual digests are set in values-prod.yaml, lint and render it too. If the destination namespace exists, pipe the rendered manifests to `kubectl apply --dry-run=server --validate=strict -n bookstore-helm -f -`. This does not persist changes. Check HPA metrics with `kubectl top pods -n bookstore-helm-prod` after production simulation.

## Deploy

Commit and push `bookstore-helm/`. Apply only `bookstore-helm/applications/bookstore.yaml` for Stage 2, then `argocd app sync bookstore-helm`. Apply staging and production Application files separately only when ready. The prod Application ignores the two HPA-managed replica fields, with RespectIgnoreDifferences=true. If HPA is enabled for another environment, update its Argo CD ignore rules accordingly. Do not use helm install on the same resources. Existing releases with changed immutable selectors need a deliberate migration; this chart retains the selector keys of the earlier Helm example.

## Access

`kubectl port-forward svc/bookstore-helm-frontend -n bookstore-helm 21001:21001` and forward the DevPod port to the host as needed. Keep Jenkins/Argo CD ports separate. Verify both Pods and end-to-end browser API connectivity.
