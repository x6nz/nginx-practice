# Registers the daemon as an auto-restarting Windows service via NSSM.
# NSSM (Non-Sucking Service Manager) supports "AppRestartDelay" - if the
# process gets killed, the service restarts it automatically
# (equivalent of systemd's Restart=always).
#
# 1. Download NSSM: https://nssm.cc/download, put nssm.exe e.g. in C:\nssm
# 2. Run this script as Administrator

$ErrorActionPreference = "Stop"
$nssm = "C:\nssm\nssm.exe"          # adjust path if needed
$scriptPath = Join-Path $PSScriptRoot "log_daemon.ps1"
$serviceName = "NginxLogWatcher"

if (-not (Test-Path $nssm)) {
    Write-Error "nssm.exe not found at $nssm - download from https://nssm.cc/download"
    return
}

& $nssm install $serviceName "powershell.exe" "-ExecutionPolicy Bypass -File `"$scriptPath`""
& $nssm set $serviceName AppRestartDelay 2000     # restart 2 sec after exit
& $nssm set $serviceName Start SERVICE_AUTO_START

Start-Service $serviceName

Write-Host ">>> Service $serviceName installed and started."
Write-Host ">>> Check: Get-Service $serviceName"
Write-Host ">>> Restart test: kill the powershell process running the daemon - the service will restart it"
Write-Host ">>> Daemon logs: C:\nginx\logs\mydaemon\"
