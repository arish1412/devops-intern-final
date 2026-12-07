# Screenshot Evidence Inventory

The `submission-` files were copied from the ZIP attached for this resubmission. They are preserved as supplied; they capture an earlier Python demo, not the current NGINX app.

| File | Captured evidence | Scope |
| --- | --- | --- |
| `submission-01-git-history.png` | Repository history | Historical |
| `submission-02-docker-build-run.png` | Python demo build and run | Historical |
| `submission-03-github-actions.png` | Successful `run-hello` workflow | Historical; not the NGINX CI |
| `submission-04-nomad-job_log_1.png` | Nomad agent startup | Historical; does not show a healthy NGINX allocation |
| `submission-04-nomad-job_log_2.png` | Nomad client readiness | Historical; does not show a healthy NGINX allocation |
| `submission-04-nomad-status_1.png` | Nomad agent startup output | Historical |
| `submission-04-nomad-status_2.png` | Nomad client readiness output | Historical |
| `submission-05-nomad-logs.png` | `Hello, DevOps!` allocation output | Historical Python demo |
| `submission-06-loki-query.png` | Loki CLI invocation | Historical; does not show a Grafana LogQL result |

Other captures from the previous work are retained:

- `01-git-history.png` - earlier repository history
- `02-docker-build-run.png` - earlier local Docker run
- `03-github-actions-blocked-auth.png` - blocked GitHub Actions lookup
- `04-nomad-status-blocked-local.png` - blocked Nomad lookup
- `06-loki-query.png` - earlier Loki query capture

Add current-run evidence only after performing these steps:

1. Capture the green `CI` workflow run as `03-github-actions.png`.
2. Capture `nomad job status nginx-app` and a healthy NGINX allocation as `04-nomad-status.png`.
3. Capture `nomad alloc logs <allocation-id> nginx-app` as `05-nomad-logs.png`.
4. Capture Grafana Explore showing the LogQL result as `07-grafana-logql.png`.

Do not rename the historical screenshots to these current-evidence filenames.
