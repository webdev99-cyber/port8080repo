$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework

try {
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
    switch ([int]$cpu.Architecture) {
        0  { $arch = 'win32' }
        9  { $arch = 'amd64' }
        12 { $arch = 'arm64' }
        default { throw 'This Windows processor is not supported.' }
    }

    $version = '3.13.16'
    $installerName = if ($arch -eq 'win32') { "python-$version.exe" } else { "python-$version-$arch.exe" }
    $url = "https://www.python.org/ftp/python/$version/$installerName"
    $installer = Join-Path $env:TEMP "computer-agent-python-$version-$arch.exe"
    $installDir = Join-Path $env:LOCALAPPDATA 'Programs\ComputerAgent\Python313'
    [System.Windows.MessageBox]::Show('Computer Agent is downloading Python, a helper it needs to run. This is a one-time setup.', 'Computer Agent') | Out-Null
    Invoke-WebRequest -Uri $url -OutFile $installer

    $signature = Get-AuthenticodeSignature -FilePath $installer
    if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'Python Software Foundation') {
        throw 'The Python installer signature could not be verified.'
    }

    $target = 'TargetDir="' + $installDir + '"'
    $arguments = @('/quiet', 'InstallAllUsers=0', $target, 'PrependPath=0', 'Include_launcher=0', 'Include_pip=1', 'Include_tcltk=1', 'Include_test=0', 'Shortcuts=0')
    $process = Start-Process -FilePath $installer -ArgumentList $arguments -Wait -PassThru
    if ($process.ExitCode -ne 0) { throw 'Python could not be installed.' }

    $python = Join-Path $installDir 'python.exe'
    if (-not (Test-Path $python)) { throw 'Python did not finish installing.' }
    Remove-Item $installer -Force -ErrorAction SilentlyContinue
    exit 0
}
catch {
    [System.Windows.MessageBox]::Show('Computer Agent could not install Python. Check your internet connection and try again.', 'Computer Agent') | Out-Null
    exit 1
}
