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
            add_tree(archive, SOURCE / "Start Computer Agent.app", root / "Start Computer Agent.app")
        elif launcher == "windows":
            add_file(archive, SOURCE / "install-python.ps1", root / "computer-agent" / "install-python.ps1")
            add_file(archive, SOURCE / "stop-existing-agent.ps1", root / "computer-agent" / "stop-existing-agent.ps1")
            add_file(archive, SOURCE / "start-windows.vbs", root / "Start Computer Agent.vbs")
        else:
            desktop = """[Desktop Entry]
Type=Application
Name=Computer Agent
Comment=Open your AI computer assistant
Exec=/bin/sh -c "cd \"$(dirname \"$1\")/computer-agent\" && ./start-linux.sh" _ %k
Icon=computer
Terminal=false
Categories=Utility;
"""
            add_text(archive, (root / "Computer Agent.desktop").as_posix(), desktop, 0o755)


def build_all_in_one():
    filename = DOWNLOADS / "computer-agent.zip"
    with ZipFile(filename, "w", ZIP_DEFLATED) as archive:
        for path in sorted(SOURCE.rglob("*")):
            if path.is_file() and "__pycache__" not in path.parts:
                add_file(archive, path, Path("computer-agent") / path.relative_to(SOURCE))


build(
    "macos",
    "mac",
    "start-mac.command",
    "Computer Agent for Mac\n\nOpen Start Computer Agent.app. It sets itself up and opens the app in your browser. If Python is missing, Computer Agent downloads and installs it for you. macOS may ask you to approve the one-time installation.\n\nChoose Use Ollama for automatic AI setup.\n",
)
build(
    "windows",
    "windows",
    "start-windows.bat",
    "Computer Agent for Windows\n\nOpen Start Computer Agent.vbs. It sets itself up and opens the app in your browser. If Python is missing, Computer Agent downloads and installs it for you.\n\nChoose Use Ollama for automatic AI setup.\n",
)
build(
    "linux",
    "linux",
    "start-linux.sh",
    "Computer Agent for Linux X11\n\nOpen Computer Agent.desktop. It sets itself up and opens the app in your browser. If Python is missing, Computer Agent asks Linux to install it. Approve the system prompt to continue.\n\nChoose Use Ollama for automatic AI setup. Linux Wayland is not supported.\n",
)
build_all_in_one()
for platform, launcher, start_file, instructions in (
    ("macos", "mac", "start-mac.command", "Computer Agent for Mac (Developer Beta)\n\nOpen Start Computer Agent.app.\n"),
    ("windows", "windows", "start-windows.bat", "Computer Agent for Windows (Developer Beta)\n\nDouble-click Start Computer Agent.exe.\n"),
    ("linux", "linux", "start-linux.sh", "Computer Agent for Linux (Developer Beta)\n\nOpen Computer Agent.desktop.\n"),
):
    build(platform, launcher, start_file, instructions, developer=True)
