#!/bin/bash
set -uo pipefail
cd "$(dirname "$0")"
LOG="$HOME/.computer-agent/launch.log"
mkdir -p "$(dirname "$LOG")"
friendly_error() {
  if command -v zenity >/dev/null 2>&1; then
    zenity --error --title="Computer Agent" --text="Computer Agent could not finish setting itself up. Check your internet connection and try again." >/dev/null 2>&1 || true
  elif command -v notify-send >/dev/null 2>&1; then
    notify-send "Computer Agent" "Could not finish setting itself up. Check your internet connection and try again." >/dev/null 2>&1 || true
  fi
  exit 1
}
command -v python3 >/dev/null 2>&1 || friendly_error
if [ ! -x .venv/bin/python ]; then
  python3 -m venv .venv >>"$LOG" 2>&1 || friendly_error
fi
if ! .venv/bin/python -c 'import pyautogui, PIL, pyperclip' >/dev/null 2>&1; then
  .venv/bin/python -m pip install --quiet -r requirements.txt >>"$LOG" 2>&1 || friendly_error
fi
nohup .venv/bin/python agent.py --no-ui >>"$LOG" 2>&1 </dev/null &
for _ in {1..25}; do
  if curl -fsS http://127.0.0.1:8765/ >/dev/null 2>&1; then
    xdg-open http://127.0.0.1:8765/ >/dev/null 2>&1 || true
    exit 0
  fi
  sleep 1
done
friendly_error
