# Postgresus Helm Chart

Full-featured Helm chart for deploying Postgresus in Kubernetes.

## Quick Start

### Method 1: Interactive Script

```bash
cd helm-chart
./QUICKSTART.sh
```

### Method 2: Manual Installation

```bash
# Install with default values
helm install postgresus ./postgresus -n postgresus --create-namespace

# Check status
helm status postgresus -n postgresus
kubectl get all -n postgresus
```

### Method 3: With Custom Values

Create a `my-values.yaml` file:

```yaml
image:
  tag: v1.34.0

persistence:
  size: 50Gi

ingress:
  hosts:
    - host: backup.example.com
      paths:
        - path: /
          pathType: Prefix
```

Install:

```bash
helm install postgresus ./postgresus -n postgresus --create-namespace -f my-values.yaml
```

### Method 4: FluxCD (GitOps)

FluxCD enables GitOps-based deployment, allowing you to manage your Helm releases declaratively through Git.

#### Option A: Deploy from Git Repository

Create a GitRepository source:

```yaml
# flux/sources/postgresus-helm-source.yaml
apiVersion: source.toolkit.fluxcd.io/v1
kind: GitRepository
metadata:
  name: postgresus-helm
  namespace: flux-system
spec:
  interval: 5m
  url: https://github.com/spa-skyson/postgresus-helm-chart
  ref:
    branch: main
```

Create a HelmRelease:

```yaml
# flux/releases/postgresus-release.yaml
apiVersion: helm.toolkit.fluxcd.io/v2beta1
kind: HelmRelease
metadata:
  name: postgresus
  namespace: postgresus
spec:
  interval: 10m
  timeout: 5m
  chart:
    spec:
      chart: ./postgresus
      sourceRef:
        kind: GitRepository
        name: postgresus-helm
        namespace: flux-system
      interval: 5m
  install:
    createNamespace: true
    remediation:
      retries: 3
  upgrade:
    remediation:
      retries: 3
  values:
    image:
      tag: v1.34.0
    persistence:
      size: 10Gi
      storageClassName: longhorn
    ingress:
      enabled: true
      hosts:
        - host: backup.example.com
          paths:
            - path: /
              pathType: Prefix
```

## Structure

```
helm-chart/
├── postgresus/              # Main chart
│   ├── Chart.yaml          # Chart metadata
│   ├── values.yaml         # Default values
│   ├── README.md           # Detailed documentation
│   └── templates/          # Kubernetes manifests
│       ├── _helpers.tpl    # Helper functions
│       ├── namespace.yaml  # Namespace
│       ├── statefulset.yaml # StatefulSet
│       ├── service.yaml    # Services (regular + headless)
│       └── ingress.yaml    # Ingress
├── QUICKSTART.sh           # Interactive installation script
├── USAGE.md                # Detailed usage guide
└── README.md               # This file
```

## Main Components

The chart creates the following resources:

- **Namespace**: Isolated namespace
- **StatefulSet**: For stateful application with persistent storage
- **Service**: ClusterIP service for application access
- **Headless Service**: For StatefulSet
- **Ingress**: External access via NGINX Ingress Controller
- **PVC**: Persistent Volume Claims via volumeClaimTemplates

## Key Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `image.repository` | Docker image | `rostislavdugin/postgresus` |
| `image.tag` | Image version | `v1.34.0` |
| `replicaCount` | Number of replicas | `1` |
| `persistence.size` | Storage size | `10Gi` |
| `persistence.storageClassName` | Storage Class | `longhorn` |
| `service.port` | Service port | `4005` |
| `ingress.enabled` | Enable Ingress | `true` |

For the complete list of parameters, see [postgresus/values.yaml](postgresus/values.yaml)

## Common Commands

```bash
# Lint chart
helm lint ./postgresus

# View rendered templates
helm template postgresus ./postgresus -n postgresus

# Dry-run installation
helm install postgresus ./postgresus -n postgresus --dry-run --debug

# Install
helm install postgresus ./postgresus -n postgresus --create-namespace

# Upgrade
helm upgrade postgresus ./postgresus -n postgresus

# Rollback
helm rollback postgresus -n postgresus

# Release history
helm history postgresus -n postgresus

# Get values
helm get values postgresus -n postgresus

# Uninstall
helm uninstall postgresus -n postgresus
```

## Monitoring

```bash
# Pod status
kubectl get pods -n postgresus -w

# Logs
kubectl logs -n postgresus -l app=postgresus -f

# PVC status
kubectl get pvc -n postgresus

# Events
kubectl get events -n postgresus --sort-by='.lastTimestamp'
```

## Documentation

- [postgresus/README.md](postgresus/README.md) - Complete chart documentation
- [USAGE.md](USAGE.md) - Detailed usage guide
- [QUICKSTART.sh](QUICKSTART.sh) - Interactive script

## Requirements

- Kubernetes 1.19+
- Helm 3.0+
- Storage provisioner (e.g., Longhorn)
- NGINX Ingress Controller (optional)
- Cert-Manager (optional)

## Support

If you encounter issues:

1. Check logs: `kubectl logs -n postgresus -l app=postgresus`
2. Check events: `kubectl get events -n postgresus`
3. Check resource status: `kubectl get all -n postgresus`

## License

See the LICENSE file in the Postgresus repository.
