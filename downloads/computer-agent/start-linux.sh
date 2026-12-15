#!/bin/bash
set -uo pipefail
cd "$(dirname "$0")"
LOG="$HOME/.computer-agent/launch.log"
mkdir -p "$(dirname "$LOG")"
friendly_error() {
  if command -v zenity >/dev/null 2>&1; then
    zenity --error --title="Computer Agent" --text="Computer Agent could not finish setting itself up. Check your internet connection and approve any setup prompt." >/dev/null 2>&1 || true
  elif command -v notify-send >/dev/null 2>&1; then
    notify-send "Computer Agent" "Could not finish setting itself up. Check your internet connection and try again." >/dev/null 2>&1 || true
  fi
  exit 1
}
PYTHON_BIN="$(command -v python3 || true)"
if [ -z "$PYTHON_BIN" ] || ! "$PYTHON_BIN" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' >/dev/null 2>&1; then
  command -v pkexec >/dev/null 2>&1 || friendly_error
  if [ -r /etc/os-release ]; then . /etc/os-release; else friendly_error; fi
  DISTRO=" ${ID:-} ${ID_LIKE:-} "
  case "$DISTRO" in
    *debian*|*ubuntu*) pkexec /bin/sh -c 'apt-get update && apt-get install -y python3 python3-venv python3-pip python3-tk scrot' >>"$LOG" 2>&1 || friendly_error ;;
    *fedora*|*rhel*) pkexec dnf install -y python3 python3-pip python3-tkinter scrot >>"$LOG" 2>&1 || friendly_error ;;
    *arch*) pkexec pacman -Sy --noconfirm python python-pip tk scrot >>"$LOG" 2>&1 || friendly_error ;;
    *suse*) pkexec zypper --non-interactive install python3 python3-pip python3-tk scrot >>"$LOG" 2>&1 || friendly_error ;;
    *alpine*) pkexec apk add --no-cache python3 py3-pip py3-tkinter scrot >>"$LOG" 2>&1 || friendly_error ;;
    *) friendly_error ;;
  esac
fi
PYTHON_BIN="$(command -v python3 || true)"
[ -n "$PYTHON_BIN" ] && "$PYTHON_BIN" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' >/dev/null 2>&1 || friendly_error
if [ ! -x .venv/bin/python ]; then
  "$PYTHON_BIN" -m venv .venv >>"$LOG" 2>&1 || friendly_error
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
