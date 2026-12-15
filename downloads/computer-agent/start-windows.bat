@echo off
cd /d "%~dp0"
set "LOG=%USERPROFILE%\.computer-agent\launch.log"
if not exist "%USERPROFILE%\.computer-agent" mkdir "%USERPROFILE%\.computer-agent" >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0stop-existing-agent.ps1" >>"%LOG%" 2>&1
if errorlevel 1 goto port_conflict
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
if errorlevel 1 (
  .venv\Scripts\python.exe -m pip install --quiet -r requirements.txt >>"%LOG%" 2>&1
  if errorlevel 1 goto setup_failed
)
start "" /B ".venv\Scripts\pythonw.exe" silent.py
for /l %%I in (1,1,30) do (
  curl.exe --fail --silent --max-time 1 http://127.0.0.1:8765/ >nul 2>&1 && goto open_app
  timeout /t 1 /nobreak >nul
)
goto server_failed
:open_app
start "" http://127.0.0.1:8765/
exit /b 0
:setup_failed
powershell -NoProfile -Command "Add-Type -AssemblyName PresentationFramework; [System.Windows.MessageBox]::Show('Computer Agent could not finish its one-time setup. Try again. Setup details are saved in your Temp folder as computer-agent-start.log.','Computer Agent')" >nul 2>&1
exit /b 1
:server_failed
powershell -NoProfile -Command "Add-Type -AssemblyName PresentationFramework; [System.Windows.MessageBox]::Show('Computer Agent did not start. Close any other Computer Agent windows and try again. Startup details are in your .computer-agent folder.','Computer Agent')" >nul 2>&1
exit /b 1
:port_conflict
powershell -NoProfile -Command "Add-Type -AssemblyName PresentationFramework; [System.Windows.MessageBox]::Show('Computer Agent could not safely refresh because another program is using its local app port. Close that program and try again.','Computer Agent')" >nul 2>&1
exit /b 1
