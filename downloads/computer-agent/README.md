# Puppet Master

Puppet Master lets an AI help with tasks on this computer. It runs locally and is separate from port8080 Remote Desktop.

## Start the app

1. Download Puppet Master. The downloads page detects your computer and chooses its package.
2. Open the ZIP and start Puppet Master from the first window.
3. In the app, choose **Use Ollama** for automatic local setup, or **I already have an AI key** to connect a service you use.

If Python is missing, the launcher downloads and installs it automatically. Mac asks you to approve the installation; Windows installs it for your account; Linux opens its system permission prompt. Puppet Master detects an existing Ollama setup and opens straight to chat. If Ollama is missing, one click installs it and downloads a vision model for the assistant (about 2 GB). Keep the app open while this finishes.

On Mac, allow Puppet Master to use Screen Recording and Accessibility when macOS asks. This lets it see and control your screen. The agent supports Mac, Windows, and Linux X11. Chromebook support is experimental and runs only inside ChromeOS's Linux development environment; it cannot control ChromeOS, Chrome tabs, or Android apps. Linux Wayland and phones are not supported as host computers.

Your chats and AI keys stay in your computer account. Ollama models remain on your computer. Hosted AI services may process prompts according to their own privacy policies.

## If it does not open

- Check your internet connection and open Puppet Master again.
- If Ollama setup did not finish, choose **Try again** in the app.
- On Mac, approve the requested screen permissions in System Settings, then reopen Puppet Master.
- On Linux, use an X11 desktop session.
- On a Chromebook, enable the Linux development environment and use the Chromebook package. It controls Linux apps only, not the ChromeOS desktop or Chrome browser.
