#!/bin/bash
set -uo pipefail
cd "$(dirname "$0")"
LOG="$HOME/.computer-agent/launch.log"
mkdir -p "$(dirname "$LOG")"
friendly_error() {
  /usr/bin/osascript -e 'display alert "Computer Agent could not start" message "Check your internet connection. If macOS asked to install Python, approve the installer and try again." as critical buttons {"OK"}' >/dev/null 2>&1 || true
  exit 1
}
PYTHON_BIN="$(command -v python3 || true)"
if [ -z "$PYTHON_BIN" ] || ! "$PYTHON_BIN" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' >/dev/null 2>&1; then
  PKG="$HOME/.computer-agent/python-3.13.16-macos11.pkg"
  mkdir -p "$(dirname "$PKG")"
  /usr/bin/osascript -e 'display notification "Downloading the helper it needs. macOS will ask you to approve its installation." with title "Computer Agent"' >/dev/null 2>&1 || true
  /usr/bin/curl -fL --retry 2 "https://www.python.org/ftp/python/3.13.16/python-3.13.16-macos11.pkg" -o "$PKG" >>"$LOG" 2>&1 || friendly_error
  /usr/sbin/pkgutil --check-signature "$PKG" | /usr/bin/grep -q 'Python Software Foundation' || friendly_error
  /usr/bin/osascript - "$PKG" <<'APPLESCRIPT' || friendly_error
on run argv
  set pkgPath to quoted form of (item 1 of argv)
  do shell script "/usr/sbin/installer -pkg " & pkgPath & " -target /" with administrator privileges
end run
APPLESCRIPT
  PYTHON_BIN="/Library/Frameworks/Python.framework/Versions/3.13/bin/python3"
fi
"$PYTHON_BIN" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' >/dev/null 2>&1 || friendly_error
if [ ! -x .venv/bin/python ]; then
  "$PYTHON_BIN" -m venv .venv >>"$LOG" 2>&1 || friendly_error
fi
if ! .venv/bin/python -c 'import pyautogui, PIL, pyperclip' >/dev/null 2>&1; then
  .venv/bin/python -m pip install --quiet -r requirements.txt >>"$LOG" 2>&1 || friendly_error
fi
.venv/bin/python agent.py --no-ui >>"$LOG" 2>&1 &
for _ in {1..25}; do
  if /usr/bin/curl -fsS http://127.0.0.1:8765/ >/dev/null 2>&1; then
    /usr/bin/open http://127.0.0.1:8765/
    exit 0
  fi
  sleep 1
done
friendly_error
