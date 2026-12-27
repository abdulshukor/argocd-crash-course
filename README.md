# Argo CD Crash Course

A hands-on guide to GitOps with Argo CD and Kubernetes. Using a Bookstore application, the course covers declarative deployments, Helm, Kustomize, application lifecycle management, and multi-cluster operations.

## Course content

| Module | Topic |
| --- | --- |
| 01 | GitOps principles and continuous reconciliation |
| 02 | Argo CD architecture and components |
| 03 | Local Kubernetes setup and Argo CD installation with Helm |
| 04 | Argo CD UI, CLI, contexts, and Application resources |
| 05 | Plain Kubernetes manifests |
| 06 | Helm charts, value overrides, and multiple sources |
| 07 | Kustomize bases, overlays, and patches |
| 08 | App of Apps pattern |
| 09 | Synchronization, self-healing, pruning, and sync options |
| 10 | Resource tracking, finalizers, and cascading deletion |
| 11 | Private Git repositories using HTTPS and SSH |
| 12 | AppProjects and deployment restrictions |
| 13 | Sync phases, hooks, and waves |
| 14 | ApplicationSets using the List Generator |
| 15 | Multi-cluster management |

## Prerequisites

- Basic knowledge of Git, Docker, Kubernetes, and YAML.
- A running Kubernetes environment and the `git`, `kubectl`, `helm`, and `argocd` CLI tools.
- A GitHub account for the private repository exercise.

The course uses [k3d](https://k3d.io/) with Docker for local clusters. You can also use Minikube, Kind, Rancher Desktop, or Docker Desktop with Kubernetes enabled. Cluster provisioning, context names, networking, and multi-cluster setup may differ; adapt the lab commands to your environment.

Optional tools: [mise](https://mise.jdx.dev/), [K9s](https://k9scli.io/), `kubectx`, and `kubens`.

## Repository layout

```text
.
├── bookstore-plain/           # Plain Kubernetes manifests
├── bookstore-helm/            # Helm-based deployments
├── bookstore-kustomize/       # Kustomize bases and overlays
├── bookstore-projects/        # AppProjects
├── bookstore-sync-hooks/      # Sync phases and hooks
├── bookstore-sync-waves/      # Resource ordering
├── bookstore-applicationset/  # ApplicationSet List Generator
├── bookstore-multi-cluster/   # External cluster deployments
└── README.md
```

## Getting started

### 1. Clone the repository

```bash
git clone https://github.com/abdulshukor/argocd-crash-course.git
cd argocd-crash-course
```

### 2. Create the management cluster

```bash
k3d cluster create argocd-cluster --servers 1 --agents 1
kubectl config use-context k3d-argocd-cluster
kubectl get nodes
```

If you already have a Kubernetes cluster, skip creation and select its context. Replace `k3d-argocd-cluster` in the commands below with your management context.

### 3. Install Argo CD

```bash
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update

helm upgrade --install argocd argo/argo-cd \
  --namespace argocd \
  --create-namespace \
  --version 10.20.12 \
  --wait
```

The chart version is pinned for reproducibility. Review compatibility and security updates before upgrading.

```bash
kubectl get pods -n argocd
helm list -n argocd
```

### 4. Access the UI and CLI

Start port forwarding in a separate terminal:

```bash
kubectl --context k3d-argocd-cluster port-forward \
  svc/argocd-server -n argocd 22001:443
```

Open <https://localhost:22001> and sign in as `admin`. Retrieve the initial password from the management cluster:

```bash
argocd admin initial-password -n argocd
```

Log in through the CLI and change the initial password:

```bash
argocd login localhost:22001 --name local --username admin
argocd account update-password
```

The default self-signed certificate may trigger a trust warning. Verify the local endpoint before accepting it; use trusted TLS certificates in production.

### 5. Deploy an example

Start with the sync waves exercise to demonstrate resource ordering.

```bash
kubectl --context k3d-argocd-cluster apply \
  -f bookstore-sync-waves/applications/bookstore-sync-waves.yaml

argocd app sync bookstore-sync-waves
argocd app wait bookstore-sync-waves --timeout 300
```

Review the Application source and destination before applying it. Some exercises require additional setup, such as repository authentication or cluster registration.

## Multi-cluster management

Argo CD recognizes its own Kubernetes cluster as the `in-cluster` destination by default. External clusters must be registered with a reachable Kubernetes API endpoint.

For the local Docker Desktop lab, configure the target k3d cluster with the following API endpoint settings:

```yaml
kubeAPI:
  host: "host.docker.internal"
  hostPort: "22003"
```

The endpoint must be reachable from both the CLI and Argo CD Pods. Other Kubernetes environments require their own reachable API endpoint.

Once the `bookstore-dev` cluster exists, register it:

```bash
argocd cluster add k3d-bookstore-dev --name bookstore-dev
argocd cluster list
```

The registration command grants broad permissions by default. Restrict cluster access to the permissions required by your workloads.

An Application can reference the registered cluster by name:

```yaml
destination:
  name: bookstore-dev
  namespace: bookstore
```

Create Application resources in the management cluster. Argo CD deploys the workloads to the configured destination cluster.

## Common commands

| Command | Purpose |
| --- | --- |
| `argocd app list` | List Applications |
| `argocd app get <app> --refresh` | Refresh and inspect an Application |
| `argocd app diff <app>` | Compare desired and live states |
| `argocd app sync <app>` | Synchronize an Application |
| `argocd app wait <app> --timeout 300` | Wait for synchronization and health |
| `argocd proj list` | List AppProjects |
| `argocd cluster list` | List registered clusters |
| `argocd context` | List Argo CD contexts |
| `kubectl config get-contexts` | List Kubernetes contexts |

## Cleanup

Delete an Application and its managed resources using cascading deletion:

```bash
argocd app delete bookstore-sync-waves --cascade
```

Namespaces created through `CreateNamespace=true` are not tracked by default and may require separate cleanup. Deleting a namespace removes all resources inside it.

To permanently remove the local k3d clusters and their workloads:

```bash
k3d cluster delete bookstore-dev
k3d cluster delete argocd-cluster
```

## Important notes

- Verify the active Kubernetes and Argo CD contexts before applying or deleting resources.
- Never commit sensitive credentials, personal access tokens, or SSH private keys to Git.
- Review synchronization and pruning settings before deploying applications.
- Follow the principle of least privilege for cluster and repository access; use read-only repository credentials where possible.

## References

- [Argo CD](https://argo-cd.readthedocs.io/)
- [OpenGitOps principles](https://opengitops.dev/)
- [Kubernetes](https://kubernetes.io/docs/)
- [Helm](https://helm.sh/docs/)
- [Kustomize](https://kubectl.docs.kubernetes.io/)
- [k3d](https://k3d.io/)
