# Loki, Promtail, and Grafana Setup

This local monitoring stack collects Nomad allocation logs from the Nomad client host, stores them in Loki, and provisions Loki as a Grafana data source. It is intended for a single-node demo, not production.

## Prerequisites

- Docker Engine and Docker Compose v2 on the Linux host running the Nomad client
- A running Nomad allocation for `nginx-app`
- The allocation and Docker log directories readable by the user running Docker Compose

Promtail reads `/opt/nomad/data/alloc` and `/var/lib/docker/containers` on the host. Run this stack on the Nomad client, not on a separate machine without those files.

## Start the stack

From the repository root, set an admin password and start the services:

```bash
export GRAFANA_ADMIN_PASSWORD='choose-a-strong-local-password'
docker compose -f monitoring/docker-compose.yaml up -d
docker compose -f monitoring/docker-compose.yaml ps
curl --fail http://localhost:3100/ready
```

Open [http://localhost:3000](http://localhost:3000) and sign in as `admin` with the password you set. Grafana provisions a Loki data source at `http://loki:3100`.

## Query the application logs

Find the mapped host port and request the site and health endpoint through the Nomad allocation:

```bash
nomad job status nginx-app
nomad alloc status <allocation-id>
curl http://<nomad-client-address>:<mapped-port>/
curl http://<nomad-client-address>:<mapped-port>/healthz
```

In Grafana, open **Explore**, choose **Loki**, and run this LogQL query:

```logql
{job="nomad", stream="stdout"} |= "GET /"
```

NGINX writes access logs to stdout, which Nomad stores in the allocation log directory that Promtail scrapes. If the query is empty, check the Promtail container logs and verify that the host paths mounted in `docker-compose.yaml` contain allocation log files.

Save a screenshot of the Grafana Explore result containing an NGINX request under `docs/screenshots/07-grafana-logql.png` after completing the query. A screenshot from the earlier Python demo or a Loki CLI command is not evidence of this Grafana query.

## Stop the stack

```bash
docker compose -f monitoring/docker-compose.yaml down
```

The named volumes preserve Loki and Grafana data. To clear them, use `docker compose -f monitoring/docker-compose.yaml down --volumes` only when you intend to delete that monitoring data.
