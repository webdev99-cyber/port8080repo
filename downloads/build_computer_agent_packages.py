from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo


DOWNLOADS = Path(__file__).parent
SOURCE = DOWNLOADS / "computer-agent"
COMMON = ("agent.py", "requirements.txt", "silent.py", "ui")


def add_file(archive, source, destination):
    archive.write(source, destination.as_posix())


def add_tree(archive, source, destination):
    for path in sorted(source.rglob("*")):
        if path.is_file() and "__pycache__" not in path.parts:
            add_file(archive, path, destination / path.relative_to(source))


def add_text(archive, name, contents, mode=0o644):
    info = ZipInfo(name)
    info.compress_type = ZIP_DEFLATED
    info.external_attr = (0o100000 | mode) << 16
    archive.writestr(info, contents)


def build(platform, launcher, start_file, instructions, developer=False):
    suffix = "-beta" if developer else ""
    filename = DOWNLOADS / f"computer-agent-{platform}{suffix}.zip"
    root = Path()
    with ZipFile(filename, "w", ZIP_DEFLATED) as archive:
        add_text(archive, (root / "README.txt").as_posix(), instructions)
        for name in COMMON:
            source = SOURCE / name
            if source.is_dir():
                add_tree(archive, source, root / "computer-agent" / name)
            else:
                add_file(archive, source, root / "computer-agent" / name)
        if developer:
            add_text(archive, "computer-agent/developer.flag", "beta\n")
        add_file(archive, SOURCE / start_file, root / "computer-agent" / start_file)

        if launcher == "mac":
            add_tree(archive, SOURCE / "Start Puppet Master.app", root / "Start Puppet Master.app")
        elif launcher == "windows":
            add_file(archive, SOURCE / "install-python.ps1", root / "computer-agent" / "install-python.ps1")
            add_file(archive, SOURCE / "start-windows.vbs", root / "Start Puppet Master.vbs")
        else:
            desktop = """[Desktop Entry]
Type=Application
Name=Puppet Master
Comment=Open your AI computer assistant
Exec=/bin/sh -c "cd \"$(dirname \"$1\")/computer-agent\" && ./start-linux.sh" _ %k
Icon=computer
Terminal=false
Categories=Utility;
"""
            add_text(archive, (root / "Puppet Master.desktop").as_posix(), desktop, 0o755)


def build_all_in_one():
    filename = DOWNLOADS / "computer-agent.zip"
    with ZipFile(filename, "w", ZIP_DEFLATED) as archive:
        for path in sorted(SOURCE.rglob("*")):
            if path.is_file() and "__pycache__" not in path.parts:
                add_file(archive, path, Path("computer-agent") / path.relative_to(SOURCE))


def build_chromebook(developer=False):
    suffix = "-beta" if developer else ""
    filename = DOWNLOADS / f"computer-agent-chromebook{suffix}.zip"
    readme = (
        "Puppet Master for Chromebook (Linux environment)\n\n"
        "This package runs inside the Chromebook's Linux development environment (Crostini). "
        "It can control Linux apps available inside that environment. ChromeOS security isolation "
        "prevents it from controlling the ChromeOS desktop, Chrome tabs, or Android apps.\n\n"
        "First enable Linux: Settings > About ChromeOS > Developers > Linux development environment. "
        "Download this package, share it with Linux in the Files app, and extract it in Linux files. "
        "Open Puppet Master.desktop. A setup terminal will install required Linux components and start the app.\n\n"
        "The Chromebook needs internet access. Keep the setup terminal open until Puppet Master opens. "
        "Ollama may not be practical on lower-powered Chromebooks; connect an AI service key if local setup is too slow.\n"
    )
    desktop = '''[Desktop Entry]
Type=Application
Name=Puppet Master (Chromebook Linux)
Comment=AI assistant for Linux apps in the Chromebook Linux environment
Exec=/bin/sh -c "cd \\\"$(dirname \\\"$1\\\")/computer-agent\\\" && ./start-chromebook.sh" _ %k
Terminal=true
Categories=Utility;
'''
    with ZipFile(filename, "w", ZIP_DEFLATED) as archive:
        add_text(archive, "README.txt", readme)
        for name in COMMON:
            source = SOURCE / name
            if source.is_dir():
                add_tree(archive, source, Path("computer-agent") / name)
            else:
                add_file(archive, source, Path("computer-agent") / name)
        if developer:
            add_text(archive, "computer-agent/developer.flag", "beta\n")
        add_file(archive, SOURCE / "start-chromebook.sh", Path("computer-agent/start-chromebook.sh"))
        add_text(archive, "Puppet Master.desktop", desktop, 0o755)


build(
    "macos",
    "mac",
    "start-mac.command",
    "Puppet Master for Mac\n\nOpen Start Puppet Master.app. It sets itself up and opens the app in your browser. If Python is missing, Puppet Master downloads and installs it for you. macOS may ask you to approve the one-time installation.\n\nChoose Use Ollama for automatic AI setup.\n",
)
build(
    "windows",
    "windows",
    "start-windows.bat",
    "Puppet Master for Windows\n\nOpen Start Puppet Master.vbs. It sets itself up and opens the app in your browser. If Python is missing, Puppet Master downloads and installs it for you.\n\nChoose Use Ollama for automatic AI setup.\n",
)
build(
    "linux",
    "linux",
    "start-linux.sh",
    "Puppet Master for Linux X11\n\nOpen Puppet Master.desktop. It sets itself up and opens the app in your browser. If Python is missing, Puppet Master asks Linux to install it. Approve the system prompt to continue.\n\nChoose Use Ollama for automatic AI setup. Linux Wayland is not supported.\n",
)
build_all_in_one()
build_chromebook()
build_chromebook(developer=True)
for platform, launcher, start_file, instructions in (
    ("macos", "mac", "start-mac.command", "Puppet Master for Mac (Developer Beta)\n\nOpen Start Puppet Master.app.\n"),
    ("windows", "windows", "start-windows.bat", "Puppet Master for Windows (Developer Beta)\n\nOpen Start Puppet Master.vbs. It sets itself up and opens Puppet Master in your browser.\n"),
    ("linux", "linux", "start-linux.sh", "Puppet Master for Linux (Developer Beta)\n\nOpen Puppet Master.desktop.\n"),
):
    build(platform, launcher, start_file, instructions, developer=True)
