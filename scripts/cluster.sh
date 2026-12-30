#!/usr/bin/env bash
set -euo pipefail

CLUSTER="temporal-lab"
WD="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANIFESTS="${WD}/manifests"
KIND_YAML="${MANIFESTS}/kind.yaml"
TEMPORAL_YAML="${MANIFESTS}/temporal.yaml"
WORKER_YAML="${MANIFESTS}/worker.yaml"
HELLO_WORLD="${WD}/automations/hello-world"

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
    (cd "$HELLO_WORLD" && bash scripts/build_image.sh)
    kind load docker-image hello-world-worker:dev --name "$CLUSTER"
    kubectl --context "kind-${CLUSTER}" apply -f "$WORKER_YAML"
    # same image tag on every build, so restart to pick up new code
    kubectl --context "kind-${CLUSTER}" rollout restart deployment/hello-world-worker
    kubectl --context "kind-${CLUSTER}" rollout status deployment/hello-world-worker --timeout=180s
    echo "🦀 Done. Worker is up and running."
}

cmd_test_run() {
    uv run --directory "$HELLO_WORLD" python -m hello_world.starter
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