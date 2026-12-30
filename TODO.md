# Todo

> Tools: systemd & systemctl, podman (Containerfile, image) kind (https://kind.sigs.k8s.io/), kubernetes & kubectl (deployment manifest .yaml), temporal, uv

Build a kubernetes cluster for temporal. It should 1. contain the temporal host and 2. be able to hold the workers that I deploy.

> Big picture: Code + Dockerfile => image => push to registry (or kind load) => deploy to cluster using a manifest YAML config and kubectl.

- [x] Run the `How do I run a container?` in docker desktop's learning center
- [x] Create a kubernetes cluster with kind (use separate `kind.yaml` for cluster setup; in particular port mappings...)
- [x] Write temporal deployment manifest for host and deploy with `kubectl`
- [x] Create a worker example (using uv; containing activity, workflows, worker, starter, ...) and a Containerfile. Build the image, push to the registry (or `kind load` into cluster) and deploy to the cluster
    - [x] Add commands for automation to `scripts/cluster.sh`
- [ ] Test and understand

- [ ] Make sure the temporal cluster is started on startup (see `ROADMAP.md`)
- [ ] (optional) remap localhost to `temporal.test` via `etc/hosts`
