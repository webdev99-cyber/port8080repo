# Computer Agent

This is the AI Computer Agent: a local application that lets a configured AI model use this computer's screen, mouse, keyboard and shell tools. It is separate from port8080 Remote Desktop.

## Requirements

- Python 3.10 or newer and internet access for the first dependency install.
- macOS or Windows desktop, or Linux with an X11 session. Wayland, iOS, Android and ChromeOS are not supported as hosts.
- On first launch, choose Ollama or an API provider in the in-app setup screen. Ollama itself is optional and is not bundled.

## Start

Extract the ZIP first. Keep the files in the `computer-agent` folder together.

- **macOS:** Open Terminal in the extracted folder and run `./start-mac.command`. Approve Accessibility and Screen Recording access for Terminal if macOS prompts, then restart the agent.
- **Windows:** Double-click `start-windows.bat`. It uses the Python Launcher (`py -3`); install Python 3 from python.org if that command is missing.
- **Linux X11:** Install your distribution's Python venv/Tk and clipboard dependencies (for Debian/Ubuntu: `sudo apt install python3-venv python3-tk xclip`), then run `./start-linux.sh` in a terminal.

Each launcher creates a private `.venv`, installs `requirements.txt`, and starts `agent.py`. The UI opens at `http://127.0.0.1:8765` and presents setup before chat. Choose Ollama if it is installed and running, then select one of its downloaded models. Or choose an API provider and enter your key. For Ollama, install it from [ollama.com/download](https://ollama.com/download) and download a model such as `qwen2.5:7b` with `ollama pull qwen2.5:7b`.

Settings, chats, and provider credentials are stored in `~/.computer-agent/store.json` with owner-only file permissions where supported. Provider requests pass through the local Computer Agent server so local Ollama endpoints and hosted APIs can use the same setup flow.

## Safety

Computer Agent can run shell commands and control your desktop. Review the configured approval mode, keep the local UI bound to localhost, and do not expose port 8765 to the internet. Use Stop in the chat UI to stop the current model run. PyAutoGUI also has a pointer-corner failsafe for individual GUI actions.

## Troubleshooting

- If installation fails, use Python 3.10–3.13 and rerun the matching launcher.
- On macOS, grant Accessibility and Screen Recording permissions to the terminal app used to launch the agent.
- On Linux, verify you are in an X11 session and have `python3-tk` plus `xclip` or `xsel` installed.
- Open `http://127.0.0.1:8765` manually if the browser does not open automatically.
