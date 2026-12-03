# The "docker compose ps" of the native stack: every component, its PID and its port
$ports = [ordered]@{ "lab14-app" = 8000; "webhook" = 8080; "prometheus" = 9090; "alertmanager" = 9093;
                     "loki" = 3100; "alloy" = 12345; "grafana" = 3000 }
$rows = foreach ($name in $ports.Keys) {
  $c = Get-NetTCPConnection -State Listen -LocalPort $ports[$name] -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($c) {
    $p = Get-Process -Id $c.OwningProcess
    [pscustomobject]@{ SERVICE = $name; PROCESS = $p.ProcessName; PID = $p.Id; PORT = $ports[$name];
                       STATUS = "Up " + [int]((Get-Date) - $p.StartTime).TotalMinutes + " min" }
  } else {
    [pscustomobject]@{ SERVICE = $name; PROCESS = "-"; PID = "-"; PORT = $ports[$name]; STATUS = "Down" }
  }
}
$rows | Format-Table -AutoSize
