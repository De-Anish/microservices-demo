# Run Online Boutique locally on Apple Silicon

This guide runs the upstream Kubernetes demo on Docker Desktop for Mac. It uses Google's published container images, so it does not require Vultr, GitHub Actions, GHCR credentials, or a local multi-language image build.

## Prerequisites

- Docker Desktop running on your Mac
- Docker Desktop Kubernetes enabled and the `docker-desktop` kubectl context selected
- `kubectl` available in Terminal

Docker Desktop's Kubernetes cluster uses local Mac resources. This Mac currently has an 8 GB Docker memory limit. Online Boutique starts eleven microservices plus Redis, so allow a few minutes for the images and pods to start.

## Deploy

From this directory, run:

```sh
./scripts/mac-local.sh start
```

Check pod startup:

```sh
./scripts/mac-local.sh status
```

Open a second Terminal window and forward the frontend service to the Mac:

```sh
kubectl --context docker-desktop port-forward service/frontend 8080:80
```

Then open <http://localhost:8080>. Keep the port-forward command running while using the site.

The synthetic load generator is scaled to zero by default. On an 8 GB local Docker Desktop cluster, its continuous traffic can overwhelm backend pods and cause storefront errors. To run the load test intentionally, use `./scripts/mac-local.sh load`; scale it back down with `kubectl --context docker-desktop scale deployment/loadgenerator --replicas=0`.

## Stop and remove the demo

```sh
./scripts/mac-local.sh stop
```

This deletes the Online Boutique Kubernetes resources. It does not remove Docker Desktop or its Kubernetes cluster.

## Notes

- The lab's Vultr VM, public NodePort/firewall setup, GitHub Actions publishing, and GHCR secrets are cloud-specific. This local run deploys Google's public release images directly.
- The fork's `.github/workflows/ghcr-build-push.yml` builds the eleven images referenced by this Kubernetes release manifest for `linux/amd64` and publishes them to GHCR when source changes are pushed to `main`.
- GHCR packages are private by default. For a Vultr deployment, either make the packages public or configure Kubernetes image pull credentials. Do not commit a personal access token.
- Kubernetes runs containers as Linux/ARM64 on Apple Silicon when the published image supports it. Docker may use emulation for any image that only supports AMD64.
- `release/kubernetes-manifests.yaml` is the upstream application manifest and remains unchanged.
