#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
LOG="$HOME/.computer-agent/launch.log"
mkdir -p "$(dirname "$LOG")"

if ! command -v apt-get >/dev/null 2>&1; then
  echo "This Chromebook package needs the Debian Linux environment (Crostini)." | tee -a "$LOG"
  read -r -p "Press Enter to close."
  exit 1
fi

packages=(python3 python3-venv python3-pip python3-tk scrot xclip curl)
missing=()
for package in "${packages[@]}"; do
  dpkg-query -W -f='${Status}' "$package" 2>/dev/null | grep -q 'install ok installed' || missing+=("$package")
done

if ((${#missing[@]})); then
  echo "Installing the small Linux components Puppet Master needs…"
  sudo apt-get update >>"$LOG" 2>&1
  sudo apt-get install -y "${missing[@]}" >>"$LOG" 2>&1
fi

if [[ -z "${DISPLAY:-}" ]]; then
  echo "ChromeOS did not provide a Linux display. Open this from the Chromebook Linux environment." | tee -a "$LOG"
  read -r -p "Press Enter to close."
  exit 1
fi

exec ./start-linux.sh
