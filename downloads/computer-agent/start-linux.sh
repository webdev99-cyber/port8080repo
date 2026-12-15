#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if ! command -v xclip >/dev/null 2>&1 && ! command -v xsel >/dev/null 2>&1; then
  echo "Install xclip or xsel and python3-tk for your Linux distribution, then retry." >&2
  exit 1
fi
python3 -m venv .venv
.venv/bin/python -m pip install --upgrade pip
.venv/bin/python -m pip install -r requirements.txt
exec .venv/bin/python agent.py
