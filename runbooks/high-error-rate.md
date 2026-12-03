# Runbook: HighErrorRate

**Alert:** `job:http_errors:ratio_rate1m > 0.02 and job:http_requests:rate1m > 0.5` for 1m — severity **page**.

## What it means
More than 2 % of requests to `lab14-app` returned a 5xx status during the last minute, while the app had real traffic (> 0.5 req/s).

## Impact
Users get errors (503 "database timeout" on `/api/orders`): orders cannot be listed. Every minute it lasts burns error budget.

## What to check, in this order
1. **Is it the whole app or one route?** Prometheus / Grafana "lab14 — RED":
   ```promql
   sum by (route, status) (rate(http_requests_total{job="lab14-app", status=~"5.."}[1m]))
   job:http_errors:ratio_rate1m{job="lab14-app"}
   ```
2. **Is the app up at all?** `up{job="lab14-app"}` — if 0, follow [app-down.md](app-down.md) instead (AppDown inhibits this alert).
3. **What do the failing requests say?** Grafana → Explore → Loki:
   ```logql
   {service="lab14-app"} | json | status >= 500
   sum by (status) (count_over_time({service="lab14-app"} | json [5m]))
   ```
   Copy a `request_id` from a 503 line and search it: `{service="lab14-app"} |= "<request_id>"` — you see the error message and the request summary.
4. **What changed?** Last deploy / config change (`ERROR_RATE`, `/chaos`), `docker compose logs lab14-app`.

## How to fix
- Bad config / chaos switch: `curl -s -X POST "http://localhost:8000/chaos?error_rate=0"`.
- Bad release: roll back to the previous image (`docker compose up -d` with the previous tag).
- Dependency (database) down: restore it, then watch the 5xx ratio fall under 2 % and the `[RESOLVED]` message.

## Escalate to
The on-call backend developer of `lab14-app`; if the database is the cause — the DB owner. If not mitigated in 15 min, the team lead.
