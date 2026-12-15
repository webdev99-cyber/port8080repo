@echo off
cd /d "%~dp0"
set "LOG=%TEMP%\computer-agent-start.log"
if not exist ".venv\Scripts\python.exe" (
  py -3 -m venv .venv >"%LOG%" 2>&1
  if errorlevel 1 goto missing_python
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
:missing_python
powershell -NoProfile -Command "Add-Type -AssemblyName PresentationFramework; [System.Windows.MessageBox]::Show('Computer Agent needs Python to finish its first setup. The Python download page will open next.','Computer Agent')" >nul 2>&1
start "" https://www.python.org/downloads/windows/
exit /b 1
:setup_failed
powershell -NoProfile -Command "Add-Type -AssemblyName PresentationFramework; [System.Windows.MessageBox]::Show('Computer Agent could not finish setting up. Check your internet connection and try again.','Computer Agent')" >nul 2>&1
exit /b 1
