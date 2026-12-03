# Runbook: HighLatencyP95

**Alert:** `job:http_request_duration_seconds:p95_1m > 0.5` for 1m — severity **ticket** (not a page).

## What it means
95 % of requests are slower than the reported value, and that value is above 500 ms.

## What to check
```promql
histogram_quantile(0.95, sum by (route, le) (rate(http_request_duration_seconds_bucket{job="lab14-app"}[1m])))
```
Loki: `{service="lab14-app"} | json | duration_ms > 500 | line_format "{{.duration_ms}}ms {{.path}} {{.request_id}}"`

## How to fix
Chaos switch: `curl -s -X POST "http://localhost:8000/chaos?slow_ms=0"`. Otherwise check the slow dependency, roll back the last release.

## Escalate to
Owner of `lab14-app` during working hours (ticket).
