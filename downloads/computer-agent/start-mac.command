#!/bin/bash
set -uo pipefail
cd "$(dirname "$0")"
LOG="$HOME/.computer-agent/launch.log"
mkdir -p "$(dirname "$LOG")"
friendly_error() {
  /usr/bin/osascript -e 'display alert "Computer Agent could not start" message "Check that Python 3 is installed and your internet connection is working, then open Computer Agent again." as critical buttons {"OK"}' >/dev/null 2>&1 || true
  exit 1
}
command -v python3 >/dev/null 2>&1 || friendly_error
if [ ! -x .venv/bin/python ]; then
  python3 -m venv .venv >>"$LOG" 2>&1 || friendly_error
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
