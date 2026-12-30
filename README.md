# temporal-cluster

A local [kind](https://kind.sigs.k8s.io/) cluster running a Temporal dev server and Python workers.

## Requirements

Docker, kind, kubectl and [uv](https://docs.astral.sh/uv/). `scripts/install_kind.sh` installs kind on Linux.

## Usage

```bash
./scripts/cluster.sh usage
```

The Temporal UI is at http://localhost:8080 and gRPC at `localhost:7233`.

## Layout

- `manifests/`: kind and Kubernetes configuration
- `scripts/`: cluster management
- `automations/`: worker projects
