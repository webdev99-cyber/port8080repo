$ErrorActionPreference = 'Stop'
$listeners = Get-NetTCPConnection -LocalPort 8765 -State Listen -ErrorAction SilentlyContinue
foreach ($listener in $listeners) {
    $process = Get-CimInstance Win32_Process -Filter "ProcessId = $($listener.OwningProcess)"
    if (-not $process) { continue }
    $isPython = $process.ExecutablePath -match '(?i)\\pythonw?\.exe$'
    $isAgent = $process.CommandLine -match '(?i)(silent|agent)\.py'
    if (-not ($isPython -and $isAgent)) {
        Write-Error "Port 8765 is in use by a different application (PID $($listener.OwningProcess))."
    }
    Stop-Process -Id $listener.OwningProcess -Force
}
Start-Sleep -Milliseconds 500
if (Get-NetTCPConnection -LocalPort 8765 -State Listen -ErrorAction SilentlyContinue) {
    Write-Error 'The previous Computer Agent process did not release port 8765.'
}
