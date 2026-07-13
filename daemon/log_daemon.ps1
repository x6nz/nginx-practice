# Optional bonus task on Windows.
# Every 5 seconds:
#   File1 - accumulates Nginx access.log, cleared when it exceeds 300 KB
#   File2 - log of File1 cleanups (date/time + number of removed lines)
#   File3 - lines with 5xx status codes
#   File4 - lines with 4xx status codes
#
# The original task asks for sed/awk - on Windows the equivalent is
# Select-String with regex (same idea as sed/awk in the Linux version).
# If you need the literal sed/awk tools, install Git for Windows
# (bundles Git Bash with sed/awk) and run the Linux daemon/log_daemon.sh
# through it instead: "C:\Program Files\Git\bin\bash.exe" log_daemon.sh

$nginxLog = "C:\nginx\logs\access.log"
$dir      = "C:\nginx\logs\mydaemon"
$file1    = Join-Path $dir "file1_nginx.log"
$file2    = Join-Path $dir "file2_cleanups.log"
$file3    = Join-Path $dir "file3_5xx.log"
$file4    = Join-Path $dir "file4_4xx.log"
$maxBytes = 300KB

New-Item -ItemType Directory -Force -Path $dir | Out-Null
foreach ($f in @($file1, $file2, $file3, $file4)) {
    if (-not (Test-Path $f)) { New-Item -ItemType File -Path $f | Out-Null }
}

"[$( Get-Date -Format 'yyyy-MM-dd HH:mm:ss' )] Daemon started (PID $PID)" | Add-Content $file2

while ($true) {
    if (Test-Path $nginxLog) {
        $lines = Get-Content $nginxLog

        # equivalent of awk: lines with 5xx / 4xx status (looks for " 5xx " / " 4xx " in combined log format)
        $lines | Where-Object { $_ -match '\s5\d{2}\s' } | Add-Content $file3
        $lines | Where-Object { $_ -match '\s4\d{2}\s' } | Add-Content $file4

        $lines | Add-Content $file1
    }

    $size = (Get-Item $file1).Length
    if ($size -gt $maxBytes) {
        $lineCount = (Get-Content $file1 | Measure-Object -Line).Line
        Clear-Content $file1
        "[$( Get-Date -Format 'yyyy-MM-dd HH:mm:ss' )] File1 cleared, lines removed: $lineCount" | Add-Content $file2
    }

    Start-Sleep -Seconds 5
}
