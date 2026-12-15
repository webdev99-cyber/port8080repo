@echo off
cd /d "%~dp0"
set "LOG=%TEMP%\computer-agent-start.log"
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
  .venv\Scripts\python.exe -m pip install --quiet -r requirements.txt >"%LOG%" 2>&1
  if errorlevel 1 goto setup_failed
)
start "" /B ".venv\Scripts\pythonw.exe" silent.py
timeout /t 2 /nobreak >nul
start "" http://127.0.0.1:8765/
exit /b 0
:setup_failed
powershell -NoProfile -Command "Add-Type -AssemblyName PresentationFramework; [System.Windows.MessageBox]::Show('Computer Agent could not finish setting up. Check your internet connection and try again.','Computer Agent')" >nul 2>&1
exit /b 1
