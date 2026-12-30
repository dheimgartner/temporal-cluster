#!/usr/bin/env bash
set -euo pipefail

CLUSTER="temporal-lab"
WD="/home/daniheimi/github/temporal-cluster"
MANIFESTS="${WD}/manifests"
KIND_YAML="${MANIFESTS}/kind.yaml"
TEMPORAL_YAML="${MANIFESTS}/temporal.yaml"
WORKER_YAML="${MANIFESTS}/worker.yaml"

cmd_create_cluster() {
    kind create cluster --name "$CLUSTER" --config "$KIND_YAML"
    echo "🦀 Done. Cluster '$CLUSTER' is ready."
}

cmd_deploy_temporal() {
    kubectl --context "kind-${CLUSTER}" apply -f "$TEMPORAL_YAML"
    kubectl --context "kind-${CLUSTER}" rollout status deployment/temporal --timeout=180s
    echo "🦀 Done. Temporal is up and running."
}

cmd_deploy_worker() {
    ## make sure the image hello-world-worker:dev is available
    kind load docker-image hello-world-worker:dev --name "$CLUSTER"
    kubectl --context "kind-${CLUSTER}" apply -f "$WORKER_YAML"
}

cmd_test_run() {
    ## use uv to run automations/hello-world/src/hello_world/starter.py
}

cmd_purge() {
    kind delete cluster --name "$CLUSTER"
    echo "🦀 Cleanup completed."
}

usage() {
    cat <<EOF

Usage: cluster <command>

Commands:
    create             Create the kind cluster
    deploy_temporal    Deploy the temporal pod
    deploy_worker      Deploy the hello world pod
    test               Hello world test run
    purge              Cleanup everything

EOF
}

case "${1:-}" in
    create)          cmd_create_cluster ;;
    deploy_temporal) cmd_deploy_temporal ;;
    deploy_worker)   cmd_deploy_worker ;;
    test)            cmd_test_run ;;
    purge)           cmd_purge ;;
    *)               usage; exit 1 ;;
esac