# Computer Agent

Computer Agent lets an AI help with tasks on this computer. It runs locally and is separate from port8080 Remote Desktop.

## Start the app

1. Download Computer Agent. The downloads page detects your computer and chooses its package.
2. Open the ZIP and start Computer Agent from the first window.
3. In the app, choose **Use Ollama** for automatic local setup, or **I already have an AI key** to connect a service you use.

If Python is missing, the launcher downloads and installs it automatically. Mac asks you to approve the installation; Windows installs it for your account; Linux opens its system permission prompt. Computer Agent detects an existing Ollama setup and opens straight to chat. If Ollama is missing, one click installs it and downloads a vision model for the assistant (about 2 GB). Keep the app open while this finishes.

On Mac, allow Computer Agent to use Screen Recording and Accessibility when macOS asks. This lets it see and control your screen. The agent currently supports Mac, Windows, and Linux X11. Linux Wayland, phones, and Chromebooks are not supported as host computers.

Your chats and AI keys stay in your computer account. Ollama models remain on your computer. Hosted AI services may process prompts according to their own privacy policies.

## If it does not open

- Check your internet connection and open Computer Agent again.
- If Ollama setup did not finish, choose **Try again** in the app.
- On Mac, approve the requested screen permissions in System Settings, then reopen Computer Agent.
- On Linux, use an X11 desktop session.
