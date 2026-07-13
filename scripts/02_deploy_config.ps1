# Step 2. Deploy site files and Nginx config on Windows

$ErrorActionPreference = "Stop"
$nginxDir = "C:\nginx"
$base = Split-Path -Parent $PSScriptRoot   # root of nginx-practice-windows

Write-Host ">>> Copying html to $nginxDir\html"
Copy-Item -Path "$base\html\*" -Destination "$nginxDir\html" -Recurse -Force

Write-Host ">>> Copying config"
Copy-Item -Path "$base\nginx-config\mysite.conf" -Destination "$nginxDir\conf\mysite.conf" -Force

# Include mysite.conf in the main nginx.conf if not already included
$mainConf = "$nginxDir\conf\nginx.conf"
$includeLine = "    include       mysite.conf;"
if (-not (Select-String -Path $mainConf -Pattern "mysite.conf" -Quiet)) {
    (Get-Content $mainConf) -replace 'include\s+mime\.types;', "include       mime.types;`r`n$includeLine" |
        Set-Content $mainConf
    Write-Host ">>> mysite.conf included in nginx.conf"
} else {
    Write-Host ">>> mysite.conf already included"
}

Write-Host ">>> Generating 180-degree rotated PNG copy (see rotate_images.ps1)"
& "$PSScriptRoot\rotate_images.ps1"

Write-Host ">>> Testing config and reloading"
Set-Location $nginxDir
.\nginx.exe -t
.\nginx.exe -s reload

Write-Host ">>> Done. IMPORTANT: before this, edit nginx-config\mysite.conf -"
Write-Host "    backend address for reverse proxy, real site for /secondserver,"
Write-Host "    domain name and certificate paths for HTTPS."
