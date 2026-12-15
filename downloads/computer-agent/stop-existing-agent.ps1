$ErrorActionPreference = 'Stop'
$owners = @(Get-NetTCPConnection -LocalPort 8765 -State Listen -ErrorAction SilentlyContinue |
    Select-Object -ExpandProperty OwningProcess -Unique)
foreach ($processId in $owners) {
    if ($processId -le 4) { throw "Windows reserved port 8765 for system process $processId." }
    Write-Output "Stopping process $processId listening on local app port 8765."
    Stop-Process -Id $processId -Force -ErrorAction Stop
}
$deadline = (Get-Date).AddSeconds(5)
do {
    $remaining = @(Get-NetTCPConnection -LocalPort 8765 -State Listen -ErrorAction SilentlyContinue)
    if ($remaining.Count -eq 0) { exit 0 }
    Start-Sleep -Milliseconds 250
} while ((Get-Date) -lt $deadline)
if ($remaining.Count -gt 0) {
    $stillRunning = ($remaining | Select-Object -ExpandProperty OwningProcess -Unique) -join ', '
    throw "Could not free local app port 8765; remaining process IDs: $stillRunning"
}
