# Step 1. Install Nginx on Windows (no Docker)
# Run in PowerShell as Administrator.

$ErrorActionPreference = "Stop"

$nginxVersion = "1.27.0"   # you can use a newer version from nginx.org
$installDir   = "C:\nginx"
$zipUrl       = "https://nginx.org/download/nginx-$nginxVersion.zip"
$zipFile      = "$env:TEMP\nginx.zip"

Write-Host ">>> Downloading Nginx $nginxVersion"
Invoke-WebRequest -Uri $zipUrl -OutFile $zipFile

Write-Host ">>> Extracting to $installDir"
Expand-Archive -Path $zipFile -DestinationPath "C:\" -Force
Rename-Item -Path "C:\nginx-$nginxVersion" -NewName "nginx" -Force

Write-Host ">>> Testing config"
Set-Location $installDir
.\nginx.exe -t

Write-Host ">>> Starting Nginx"
Start-Process -FilePath "$installDir\nginx.exe" -WorkingDirectory $installDir

Write-Host ">>> Open http://localhost - you should see the 'Welcome to nginx!' page"
Write-Host ">>> Control: nginx.exe -s stop / -s reload / -s quit"

Write-Host ""
Write-Host ">>> For host/info.php install XAMPP (Apache+PHP), change Apache port to 8080"
Write-Host "    (XAMPP Control Panel -> Apache -> Config -> httpd.conf -> Listen 8080)"
Write-Host "    Download: https://www.apachefriends.org/"
