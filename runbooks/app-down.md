# Runbook: AppDown

**Alert:** `up{job="lab14-app"} == 0 or absent(up{job="lab14-app"})` for 30s — severity **page**.

## What it means
Prometheus cannot scrape `lab14-app` (the target is DOWN), or there is no target at all (no container / no pods). `absent()` covers the second case, where `up` does not exist.

## Impact
The whole service is unavailable: every request fails. HighErrorRate / HighLatencyP95 are inhibited while this fires — this is the one message that matters.

## What to check, in this order
1. Prometheus → Status → Target health: is `lab14-app` DOWN, and what is the error (connection refused / timeout)?
   ```promql
   up{job="lab14-app"}
   ```
2. Is the process / container running?
   ```bash
   docker compose ps lab14-app
   docker compose logs --tail=50 lab14-app
   curl -s localhost:8000/healthz
   ```
3. Last log lines before it died (Loki): `{service="lab14-app"}` — look for a traceback or OOM.
4. Host resources: disk full, memory (`docker stats`).

## How to fix
- Stopped / crashed: `docker compose start lab14-app` (or `docker compose up -d lab14-app`).
- Crash loop after a release: roll back to the previous image tag.
- Confirm: `up{job="lab14-app"} == 1`, the webhook prints `[RESOLVED] AppDown`.

## Escalate to
The on-call engineer for `lab14-app`; if the host itself is down — the platform/infra owner.
