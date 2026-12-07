# NGINX DevOps Intern Project

**Author:** Arish1412

**Repository:** [arish1412/devops-intern-final](https://github.com/arish1412/devops-intern-final)

[![CI](https://github.com/arish1412/devops-intern-final/actions/workflows/ci.yml/badge.svg)](https://github.com/arish1412/devops-intern-final/actions/workflows/ci.yml)

A small NGINX static site delivered as a non-root Docker image, tested in GitHub Actions, deployed as a Nomad service, and observed with Loki, Promtail, and Grafana.

## Prerequisites

- Git and Docker Engine with Docker Compose v2
- Bash and `curl` to run the project scripts
- `shellcheck` and Hadolint to run the CI lint checks locally
- Nomad 1.6 or newer and a Docker-enabled Nomad client to deploy the service
- A Linux Nomad client host for the monitoring stack's Nomad and Docker log mounts
- GitHub Actions enabled on the repository; publishing also requires the repository's `GITHUB_TOKEN` to have package write permission

## Quick Start

Build the image with a build identifier:

```bash
docker build \
  --build-arg BUILD_SHA="$(git rev-parse --short HEAD)" \
  --tag nginx-app:local \
  --file app/Dockerfile app
```

Start the site and verify its health endpoint:

```bash
docker run --detach --name nginx-app --publish 8080:8080 nginx-app:local
./scripts/healthcheck.sh
curl --fail http://localhost:8080/
docker rm --force nginx-app
```

The page displays the build SHA and maintainer name. The image listens on port `8080`, includes a Docker `HEALTHCHECK`, and runs as the unprivileged `nginx-app` user.

## Project Layout

- `app/` - NGINX configuration, static page, and Dockerfile
- `scripts/sysinfo.sh` - host information helper
- `scripts/healthcheck.sh` - retries the health endpoint and succeeds only on HTTP 200
- `.github/workflows/ci.yml` - ShellCheck, Hadolint, image build/test, and main-only GHCR publishing
- `nomad/nginx-app.nomad.hcl` - service job with health, update, restart, and reschedule policies
- `monitoring/` - Loki, Promtail, Grafana Compose stack and setup guide
- `docs/screenshots/` - submitted captures and evidence inventory

## CI and GHCR

The workflow runs on pull requests and pushes to `main`. It lints both Bash scripts and the app Dockerfile, builds the NGINX image, runs it, checks `/healthz` with `scripts/healthcheck.sh`, verifies the build SHA in the page, and confirms the container is non-root. The `publish` job runs only for pushes to `main` and publishes `ghcr.io/arish1412/devops-intern-final:sha-<commit>`.

After a successful `main` run, deploy its exact image tag with the Nomad variable documented below. GHCR packages may require the Nomad Docker client to be authenticated if the package is private.

## Deploy with Nomad

Build and run locally on a Docker-enabled Nomad client:

```bash
docker build --tag nginx-app:local --file app/Dockerfile app
nomad job run -var="image=nginx-app:local" nomad/nginx-app.nomad.hcl
nomad job status nginx-app
nomad job allocs nginx-app
nomad alloc status <allocation-id>
nomad alloc logs <allocation-id> nginx-app
```

For a published image, replace the local tag with the exact GHCR tag, for example:

```bash
nomad job run \
  -var="image=ghcr.io/arish1412/devops-intern-final:sha-<commit>" \
  nomad/nginx-app.nomad.hcl
```

The job requests 100 CPU units and 64 MB of memory, maps a dynamic host port to container port 8080, checks `/healthz`, and enables automatic rollback, restart, and rescheduling policies. Use `nomad alloc status` to find the mapped port and the service address.

## Monitoring

Start Grafana, Loki, and Promtail on the Nomad client host by following [monitoring/loki_setup.md](monitoring/loki_setup.md). Grafana is available at `http://localhost:3000`; its Loki data source is provisioned automatically. In Explore, query `{job="nomad", stream="stdout"} |= "GET /"` after requesting the site through its Nomad-mapped port.

## Screenshots and Evidence

The archive supplied with this submission has been added under `docs/screenshots/` with `submission-` filenames. Those images record the earlier Python demo and its workflow; they are retained as historical captures, not claimed as evidence for the NGINX workflow. The existing blocked screenshots are likewise not passing evidence.

Capture a fresh green run of the current CI, a healthy NGINX Nomad allocation, and the Grafana LogQL result after deployment. Add the Grafana Explore capture as `docs/screenshots/07-grafana-logql.png`. See [docs/screenshots/README.md](docs/screenshots/README.md) for the evidence inventory.

## Troubleshooting

### The Docker container cannot bind to port 8080

Another process may already be using the host port. Stop that process or map a different host port, for example `--publish 8081:8080`, then run `./scripts/healthcheck.sh http://127.0.0.1:8081/healthz`.

### `healthcheck.sh` reports a connection error or non-200 status

Check `docker ps` and `docker logs nginx-app`, confirm the container is listening on port 8080, and use the exact host port in the health-check URL. The script deliberately fails unless the endpoint returns HTTP 200.

### A Nomad allocation fails to start or becomes unhealthy

Run `nomad alloc status <allocation-id>` and `nomad alloc logs <allocation-id> nginx-app`. Confirm the Nomad client has the image locally or can pull the requested tag, that it has enough memory, and that the mapped service port reaches container port 8080.

### Grafana shows no NGINX logs

Run Compose on the Nomad client host and check `docker compose -f monitoring/docker-compose.yaml logs promtail loki`. Verify `/opt/nomad/data/alloc` contains `*.stdout.*` allocation logs and is mounted read-only into Promtail. Generate a request through the Nomad service address and allow Promtail time to ship it.

### GHCR publishing fails with a permission error

Confirm the workflow run is a push to `main`, not a pull request, and that the repository's Actions workflow token has package write permission. If the published package is private, authenticate the Nomad Docker client to GHCR before deploying.

## Known Limitations

- Loki, Promtail, and Grafana are configured as a single-node demonstration stack without authentication or TLS for Loki.
- Promtail reads host-specific Linux Nomad and Docker log paths; adapt the mounts for a different Nomad data directory or container runtime.
- The Nomad job uses a dynamic host port; clients must discover the allocated port rather than assume host port 8080.
- GHCR publishing runs only on `main`; pull requests validate but do not publish.
- The supplied screenshots document the old Python demo. Current successful CI, healthy NGINX allocation, and Grafana query evidence must be captured after the new workflow and deployment.
