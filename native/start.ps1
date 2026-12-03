# Starts the lab14 stack WITHOUT Docker (this laptop has no Docker/WSL):
# the same 7 components as compose.yaml, each as a local Windows process.
#   .\native\start.ps1            -> start everything
#   .\native\start.ps1 lab14-app  -> start only one component
param([string]$Only = "")
$ErrorActionPreference = "Stop"
$Repo = Split-Path $PSScriptRoot -Parent
$Bin  = "C:\Users\klino\lab14-bin"
$Logs = "$Bin\logs"
New-Item -ItemType Directory -Force $Logs | Out-Null

# Grafana admin password comes from .env (not in git), like in compose.yaml
$pw = (Get-Content "$Repo\.env" | Where-Object { $_ -like "GRAFANA_PASSWORD=*" }) -replace "GRAFANA_PASSWORD=", ""

$services = [ordered]@{
  "lab14-app"    = "set APP_VERSION=1.0.0&& python -u `"$Repo\app\app.py`""
  "webhook"      = "python -u `"$Repo\monitoring\receiver.py`""
  "prometheus"   = "`"$Bin\prometheus-3.16.0.windows-amd64\prometheus.exe`" --config.file=`"$Repo\native\prometheus.yml`" --storage.tsdb.path=`"$Bin\data\prometheus`" --storage.tsdb.retention.time=7d --web.enable-lifecycle"
  "alertmanager" = "`"$Bin\alertmanager-0.35.0.windows-amd64\alertmanager.exe`" --config.file=`"$Repo\native\alertmanager.yml`" --storage.path=`"$Bin\data\alertmanager`" --cluster.listen-address="
  "loki"         = "`"$Bin\loki-windows-amd64.exe`" -config.file=`"$Repo\native\loki.yml`""
  "alloy"        = "`"$Bin\alloy-windows-amd64.exe`" run `"$Repo\native\config.alloy`" --server.http.listen-addr=127.0.0.1:12345 --storage.path=`"$Bin\data\alloy`""
  "grafana"      = "set GF_SECURITY_ADMIN_PASSWORD=$pw&& set GF_PATHS_PROVISIONING=$Repo\native\grafana\provisioning&& set GF_PATHS_DATA=$Bin\data\grafana&& `"$Bin\grafana-13.3.1\bin\grafana.exe`" server --homepath `"$Bin\grafana-13.3.1`""
}

foreach ($name in $services.Keys) {
  if ($Only -and $name -ne $Only) { continue }
  $cmd = "$($services[$name]) >> `"$Logs\$name.log`" 2>&1"
  Start-Process -FilePath cmd.exe -ArgumentList "/s /c `"$cmd`""-WindowStyle Hidden -WorkingDirectory $Repo
  Write-Output "started $name  (log: $Logs\$name.log)"
}
