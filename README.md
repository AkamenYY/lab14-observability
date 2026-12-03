# lab14-observability

Practice 14 — Observability: metrics, dashboards, alerts and logs (Track B layout).

- `app/` — Flask service with RED metrics (`http_requests_total`, `http_request_duration_seconds`) and JSON logs with a `request_id`; fault switch `POST /chaos?error_rate=..&slow_ms=..`.
- `monitoring/` — Prometheus config, recording + alert rules (`rules.yml`, incl. TODO 1 `HighLatencyP95`), Alertmanager (webhook receiver + inhibition), Loki, Alloy, Grafana provisioning, `receiver.py` (webhook stand-in).
- `dashboards/lab14.json` — the RED dashboard as code (incl. TODO 2 panel "p95 by route").
- `runbooks/` — `high-error-rate.md`, `app-down.md`, `high-latency.md`.
- `compose.yaml` — the whole stack in Docker Compose (Track B).

## How it was run

The laptop used for the lab has no Docker / WSL, so the **same seven components** (app, Prometheus, Alertmanager, webhook, Loki, Alloy, Grafana — same versions as in `compose.yaml`) were run as native Windows processes:

```powershell
"GRAFANA_PASSWORD=<random>" | Out-File -Encoding ascii .env   # .env is in .gitignore
.\native\start.ps1          # start all 7 (or: .\native\start.ps1 lab14-app)
.\native\ps.ps1             # the "docker compose ps" of this stack
.\native\stop.ps1 lab14-app # the "docker compose stop lab14-app"
python native\traffic.py    # the traffic loop
```

`native/` holds the same configs with `localhost` instead of compose service names; Alloy tails the processes' log files instead of the Docker socket and adds the same labels (`service`, `project`). Every PromQL / LogQL query of the practice works unchanged.
