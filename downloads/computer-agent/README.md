# Computer Agent

1. Dependencies are already installed in `venv/`. To use a different Python, install them with `pip install -r requirements.txt` (pywebview is optional; without it the chat opens in your browser).
2. Run `./run.command` (or `venv/bin/python agent.py`). Do **not** use system `python3` — it does not have `pyautogui`, so mouse, keyboard and screenshot tools will fail. Shell and file tools still work in either environment.
3. Open Settings (gear), paste an API key, press Connect, pick a vision-capable model.

macOS: allow your terminal under System Settings > Privacy & Security > Accessibility and Screen Recording.
Linux: needs an X11 session (Wayland is not supported by pyautogui).
Emergency stop: slam the mouse into the top-left corner of the screen, or press Stop in the chat.
Settings and chats are stored in ~/.computer-agent/store.json (includes your API keys).
