#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANIFEST="$ROOT/release/kubernetes-manifests.yaml"
CONTEXT="docker-desktop"

if [[ "${1:-}" != "start" && "${1:-}" != "status" && "${1:-}" != "load" && "${1:-}" != "stop" ]]; then
  echo "Usage: $0 {start|status|load|stop}" >&2
  exit 2
fi

if ! kubectl config get-contexts "$CONTEXT" -o name | grep -qx "$CONTEXT"; then
  echo "Docker Desktop Kubernetes context '$CONTEXT' was not found." >&2
  echo "Enable Kubernetes in Docker Desktop, then retry." >&2
  exit 1
fi

case "$1" in
  start)
    kubectl --context "$CONTEXT" apply -f "$MANIFEST"
    # The upstream load generator can overwhelm Docker Desktop's constrained
    # single-node cluster, causing backend pods to restart and the storefront
    # to return HTTP 500. Keep it off for normal browsing; opt in with `load`.
    kubectl --context "$CONTEXT" scale deployment/loadgenerator --replicas=0
    echo
    echo "Check startup with: $0 status"
    echo "Expose the frontend with: kubectl --context $CONTEXT port-forward service/frontend 8080:80"
    echo "Then open http://localhost:8080"
    echo "Enable synthetic traffic later with: $0 load"
    ;;
  status)
    kubectl --context "$CONTEXT" get deployments,pods,services
    ;;
  stop)
    kubectl --context "$CONTEXT" delete -f "$MANIFEST" --ignore-not-found
    ;;
  load)
    kubectl --context "$CONTEXT" scale deployment/loadgenerator --replicas=1
    ;;
esac
