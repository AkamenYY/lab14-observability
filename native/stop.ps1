# Stops one component (like "docker compose stop <svc>") or, with no argument, all of them
param([string]$Only = "")
$ports = [ordered]@{ "lab14-app" = 8000; "webhook" = 8080; "prometheus" = 9090; "alertmanager" = 9093;
                     "loki" = 3100; "alloy" = 12345; "grafana" = 3000 }
foreach ($name in $ports.Keys) {
  if ($Only -and $name -ne $Only) { continue }
  $c = Get-NetTCPConnection -State Listen -LocalPort $ports[$name] -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($c) { Stop-Process -Id $c.OwningProcess -Force; Write-Output "stopped $name (pid $($c.OwningProcess))" }
}
