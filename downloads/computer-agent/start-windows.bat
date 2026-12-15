@echo off
cd /d "%~dp0"
set "LOG=%USERPROFILE%\.computer-agent\launch.log"
if not exist "%USERPROFILE%\.computer-agent" mkdir "%USERPROFILE%\.computer-agent" >nul 2>&1
set "PORT="
for /f "delims=" %%P in ('powershell -NoProfile -Command "$ErrorActionPreference='SilentlyContinue'; foreach($p in 8080..8090){$l=$null;try{$l=[System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback,$p);$l.Start();$l.Stop();Write-Output $p;break}catch{if($l){$l.Stop()}}}"') do set "PORT=%%P"
if not defined PORT goto port_conflict
set "PORT=%PORT%"
set "PYTHON_EXE="
if exist "%LOCALAPPDATA%\Programs\ComputerAgent\Python313\python.exe" set "PYTHON_EXE=%LOCALAPPDATA%\Programs\ComputerAgent\Python313\python.exe"
if not defined PYTHON_EXE (
  for /f "delims=" %%P in ('py -3 -c "import sys;print(sys.executable)" 2^>nul') do set "PYTHON_EXE=%%P"
)
if defined PYTHON_EXE (
  "%PYTHON_EXE%" -c "import sys;sys.exit(0 if sys.version_info >= (3,10) else 1)" >nul 2>&1
  if errorlevel 1 set "PYTHON_EXE="
)
if not defined PYTHON_EXE (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-python.ps1"
  if errorlevel 1 exit /b 1
  if exist "%LOCALAPPDATA%\Programs\ComputerAgent\Python313\python.exe" set "PYTHON_EXE=%LOCALAPPDATA%\Programs\ComputerAgent\Python313\python.exe"
)
if not defined PYTHON_EXE goto setup_failed
if not exist ".venv\Scripts\python.exe" (
  "%PYTHON_EXE%" -m venv .venv >"%LOG%" 2>&1
  if errorlevel 1 goto setup_failed
)
.venv\Scripts\python.exe -c "import pyautogui, PIL, pyperclip" >nul 2>&1
if errorlevel 1 goto install_dependencies
.venv\Scripts\python.exe -m pip check >>"%LOG%" 2>&1
if errorlevel 1 goto install_dependencies
goto dependencies_ready
:install_dependencies
echo [setup] Installing and verifying Computer Agent dependencies.>>"%LOG%"
.venv\Scripts\python.exe -m pip install --disable-pip-version-check -r requirements.txt >>"%LOG%" 2>&1
if errorlevel 1 goto setup_failed
.venv\Scripts\python.exe -c "import pyautogui, PIL, pyperclip; print('Computer Agent dependencies imported successfully')" >>"%LOG%" 2>&1
if errorlevel 1 goto dependencies_failed
.venv\Scripts\python.exe -m pip check >>"%LOG%" 2>&1
if errorlevel 1 goto dependencies_failed
:dependencies_ready
start "" /B ".venv\Scripts\pythonw.exe" silent.py
for /l %%I in (1,1,30) do (
  curl.exe --fail --silent --max-time 1 http://127.0.0.1:%PORT%/ >nul 2>&1 && goto open_app
  timeout /t 1 /nobreak >nul
)
goto server_failed
:open_app
start "" http://127.0.0.1:%PORT%/
exit /b 0
:setup_failed
powershell -NoProfile -Command "Add-Type -AssemblyName PresentationFramework; [System.Windows.MessageBox]::Show('Computer Agent could not install its required components. Check your internet connection and the startup log in your .computer-agent folder, then try again.','Computer Agent')" >nul 2>&1
exit /b 1
:dependencies_failed
echo [setup] Required Python modules failed their import or dependency check.>>"%LOG%"
powershell -NoProfile -Command "Add-Type -AssemblyName PresentationFramework; [System.Windows.MessageBox]::Show('Computer Agent is missing a required Python component. Setup stopped before opening chat. Check the startup log in your .computer-agent folder.','Computer Agent')" >nul 2>&1
exit /b 1
:server_failed
powershell -NoProfile -Command "Add-Type -AssemblyName PresentationFramework; [System.Windows.MessageBox]::Show('Computer Agent did not start. Close any other Computer Agent windows and try again. Startup details are in your .computer-agent folder.','Computer Agent')" >nul 2>&1
exit /b 1
:port_conflict
powershell -NoProfile -Command "Add-Type -AssemblyName PresentationFramework; [System.Windows.MessageBox]::Show('Computer Agent could not find an open local port between 8080 and 8090. Close another local app and try again.','Computer Agent')" >nul 2>&1
exit /b 1
