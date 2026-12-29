#!/usr/bin/env bash
set -euo pipefail

CLUSTER="temporal-lab"
WD="/home/daniheimi/github/temporal-cluster"
MANIFESTS="${WD}/manifests"
KIND_YAML="${MANIFESTS}/kind.yaml"
TEMPORAL_YAML="${MANIFESTS}/temporal.yaml"

cmd_create_cluster() {
    kind create cluster --name "$CLUSTER" --config "$KIND_YAML"
    echo "🦀 Done. Cluster '$CLUSTER' is ready."
}

cmd_deploy_temporal() {
    kubectl --context "kind-${CLUSTER}" apply -f "$TEMPORAL_YAML"
    kubectl --context "kind-${CLUSTER}" rollout status deployment/temporal --timeout=180s
    echo "🦀 Done. Temporal is up and running."
}

cmd_purge() {
    kind delete cluster --name "$CLUSTER"
    echo "🦀 Cleanup completed."
}

usage() {
    cat <<EOF

Usage: cluster <command>

Commands:
    create    Create the kind cluster
    deploy    Deploy the temporal pod
    purge     Cleanup everything

EOF
}

case "${1:-}" in
    create) cmd_create_cluster ;;
    deploy) cmd_deploy_temporal ;;
    purge)  cmd_purge ;;
    *)      usage; exit 1 ;;
esac