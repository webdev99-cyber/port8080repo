#!/usr/bin/env python3
"""Computer Agent: AI can see and control this computer.
Run: ./run.command or venv/bin/python agent.py
Phases: 1=Easy install, 2=AMS, 3=Model selection, 4=Portal site
"""

import argparse
import secrets
import threading
import time
import base64
import io
import json
import os
import subprocess
import sys
import threading
import time
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

# Constants
VERSION = "2.0"
PORT = int(os.environ.get('PORT', '8765'))
UI = Path(__file__).parent / 'ui'
STORE = Path.home() / '.computer-agent' / 'store.json'
TOKEN = secrets.token_hex(16)
K = {'k': 1.0}
KEYS = {'cmd': 'command', 'meta': 'command', 'super': 'win', 'return': 'enter', 'esc': 'escape', 'del': 'delete', 'ctrl': 'ctrl'}
TYPES = {'index.html': 'text/html', 'app.js': 'text/javascript', 'style.css': 'text/css'}
GUI_TOOLS = {'screenshot', 'click', 'type', 'key', 'scroll'}

# AMS Template Library - pre-built patterns for common tasks
AMS_TEMPLATES = {
    'rapid_click': 'click:{x},{y}|click:{x},{y}|click:{x},{y}',
    'type_enter': 'type:{text}|key:enter',
    'scroll_cycle': 'scroll:{direction}|wait:{ms}|scroll:{direction}|wait:{ms}',
    'key_combo': 'key:{combo}',
    'wait_type': 'wait:{ms}|type:{text}|key:enter',
    'screenshot_wait': 'wait:3000',
    'double_click': 'click:{x},{y}|wait:100|click:{x},{y}',
}

# AMS execution
def ams_execute_tool(ams_s):
    import pyautogui, re
    if not ams_s: return {'text': 'Empty AMS.'}

    # Check if it's a template reference (e.g., "template:rapid_click")
    if ams_s.startswith('template:'):
        template_name = ams_s[len('template:'):]
        if template_name in AMS_TEMPLATES:
            template = AMS_TEMPLATES[template_name]
            def replacer(m):
                key = m.group(1)
                if key == 'x': return '100'
                if key == 'y': return '200'
                if key == 'text': return 'hello'
                if key == 'direction': return 'down'
                if key == 'ms': return '1000'
                if key == 'combo': return 'ctrl+c'
                return m.group(0)
            expanded = re.sub(r'\{(\w+)\}', replacer, template)
            ams_s = expanded
            results = []
            for cmd in ams_s.split('|'):
                parts = cmd.split(':')
                if not parts: continue
                action = parts[0].lower()
                if action == 'click':
                    # Handle click:x,y (AMS format) and click:x:y formats
                    coords = parts[1]
                    if ',' in coords:
                        try:
                            xy = coords.split(',')
                            x = int(xy[0]) * K['k']
                            y = int(xy[1]) * K['k']
                            pyautogui.click(x, y)
                            results.append(f'Clicked ({int(x/K["k"])},{int(y/K["k"])})')
                        except: results.append('Click error')
                    elif len(parts) >= 3:
                        try: x=int(parts[1])*K['k']; y=int(parts[2])*K['k']; pyautogui.click(x,y)
                        except: results.append('Click error')
                        results.append(f'Clicked ({int(x/K["k"])},{int(y/K["k"])})')
                    else: results.append('Click error')
                elif action == 'wait' and len(parts) >= 2:
                    try: time.sleep(int(parts[1])/1000.0); results.append(f'Waited {parts[1]}ms')
                    except: results.append('Wait error')
                elif action == 'type' and len(parts) >= 2:
                    type_text(':'.join(parts[1:])); results.append('Typed text')
                elif action == 'key' and len(parts) >= 2:
                    combo = ':'.join(parts[1:]); keys=[KEYS.get(x.strip(),x.strip()) for x in combo.split('+')]
                    if len(keys)>1: pyautogui.hotkey(*keys)
                    else: pyautogui.press(keys[0]); results.append(f'Pressed: {combo}')
                elif action == 'scroll':
                    # Handle scroll:direction (2 parts) and scroll:direction:clicks (3 parts) formats
                    if len(parts) >= 2 and parts[1] in ('up', 'down'):
                        direction = parts[1]
                        clicks = int(parts[2]) if len(parts) >= 3 else 5
                        pyautogui.scroll((1 if direction == 'up' else -1) * clicks)
                        results.append(f'Scrolled {direction} ({clicks})')
                    else: results.append(f'Unknown: {action}')
            try: img=pyautogui.screenshot(); K['k']=img.size[0]/min(1280,img.size[0]); buf=io.BytesIO(); img.save(buf,'JPEG',quality=70); img_data=base64.b64encode(buf.getvalue()).decode()
            except: img_data=''
            return {'text': ' | '.join(results), 'image': img_data}
        else: return {'text': f'Unknown template: {template_name}'}

    results = []
    for cmd in ams_s.split('|'):
        parts = cmd.split(':')
        if not parts: continue
        action = parts[0].lower()
        if action == 'click':
            # Handle click:x,y (AMS format) and click:x:y formats
            coords = parts[1]
            if ',' in coords:
                try:
                    xy = coords.split(',')
                    x = int(xy[0]) * K['k']
                    y = int(xy[1]) * K['k']
                    pyautogui.click(x, y)
                    results.append(f'Clicked ({int(x/K["k"])},{int(y/K["k"])})')
                except: results.append('Click error')
            elif len(parts) >= 3:
                try: x=int(parts[1])*K['k']; y=int(parts[2])*K['k']; pyautogui.click(x,y)
                except: results.append('Click error')
                results.append(f'Clicked ({int(x/K["k"])},{int(y/K["k"])})')
            else: results.append('Click error')
        elif action == 'wait' and len(parts) >= 2:
            try: time.sleep(int(parts[1])/1000.0); results.append(f'Waited {parts[1]}ms')
            except: results.append('Wait error')
        elif action == 'type' and len(parts) >= 2:
            type_text(':'.join(parts[1:])); results.append('Typed text')
        elif action == 'key' and len(parts) >= 2:
            combo = ':'.join(parts[1:]); keys=[KEYS.get(x.strip(),x.strip()) for x in combo.split('+')]
            if len(keys)>1: pyautogui.hotkey(*keys)
            else: pyautogui.press(keys[0]); results.append(f'Pressed: {combo}')
        elif action == 'scroll':
            # Handle scroll:direction (2 parts) and scroll:direction:clicks (3 parts) formats
            if len(parts) >= 2 and parts[1] in ('up', 'down'):
                direction = parts[1]
                clicks = int(parts[2]) if len(parts) >= 3 else 5
                pyautogui.scroll((1 if direction == 'up' else -1) * clicks)
                results.append(f'Scrolled {direction} ({clicks})')
            else: results.append(f'Unknown: {action}')
    try: img=pyautogui.screenshot(); K['k']=img.size[0]/min(1280,img.size[0]); buf=io.BytesIO(); img.save(buf,'JPEG',quality=70); img_data=base64.b64encode(buf.getvalue()).decode()
    except: img_data=''
    return {'text': ' | '.join(results), 'image': img_data}

# HTTP handler
class H(BaseHTTPRequestHandler):
    def log_message(self, *a): None
    def send(self, code, body, ctype='application/json', headers=None):
        if not isinstance(body, bytes): body = json.dumps(body).encode()
        self.send_response(code)
        self.send_header('content-type', ctype)
        self.send_header('content-length', str(len(body)))
        for k, v in (headers or {}).items(): self.send_header(k, v)
        self.end_headers()
        self.wfile.write(body)
    def host_ok(self): return self.headers.get('host') in (f'127.0.0.1:{PORT}', f'localhost:{PORT}')
    def authed(self): return self.host_ok() and f't={TOKEN}' in (self.headers.get('cookie') or '')
    def do_GET(self):
        if not self.host_ok(): return self.send(403, {})
        path = self.path.split('?')[0]
        if path == '/store':
            if not self.authed(): return self.send(403, {})
            sp = Path.home() / '.computer-agent' / 'store.json'
            self.send(200, sp.read_bytes() if sp.exists() else b'{}')
        name = 'index.html' if path == '/' else path.lstrip('/')
        if name not in TYPES: return self.send(404, {})
        cookie = {'set-cookie': f't={TOKEN}; HttpOnly; SameSite=Strict; Path=/'} if name == 'index.html' else {}
        self.send(200, (UI / name).read_bytes(), TYPES[name], cookie)
    def do_POST(self):
        if not self.authed() or 'application/json' not in (self.headers.get('content-type') or ''):
            return self.send(403, {'error': 'forbidden'})
        d = json.loads(self.rfile.read(int(self.headers.get('content-length', 0))) or b'{}')
        if self.path == '/store':
            (Path.home() / '.computer-agent' / 'store.json').parent.mkdir(exist_ok=True)
            (Path.home() / '.computer-agent' / 'store.json').write_text(json.dumps(d))
            os.chmod(Path.home() / '.computer-agent' / 'store.json', 0o600)
            self.send(200, {})
        if self.path == '/act':
            try: r = act(d['name'], d.get('input') or {})
            except Exception as e: r = {'text': f'Error: {e}'}
            self.send(200, r)
        self.send(404, {})

# GUI tools
def gui():
    import pyautogui
    pyautogui.FAILSAFE = True
    return pyautogui

def screenshot():
    import pyautogui
    sw, sh = pyautogui.size()
    w = min(1280, sw)
    img = pyautogui.screenshot().convert('RGB').resize((w, round(sh * w / sw)))
    K['k'] = sw / w
    buf = io.BytesIO()
    img.save(buf, 'JPEG', quality=70)
    return base64.b64encode(buf.getvalue()).decode()

def type_text(t):
    import pyautogui
    if t.isascii():
        return pyautogui.write(t, interval=0.01)
    import pyperclip
    pyperclip.copy(t)
    pyautogui.hotkey('command' if sys.platform == 'darwin' else 'ctrl', 'v')

def act(name, a):
    # AMS (Automated Movement String)
    if name == 'ams_execute':
        return ams_execute_tool(a.get('ams_string', ''))
    # Legacy tools
    if name == 'run_command':
        p = subprocess.run(a['command'], shell=True, capture_output=True, text=True, timeout=60)
        return {'text': f'exit code {p.returncode}\n' + (p.stdout + p.stderr)[-8000:]}
    if name == 'read_file':
        return {'text': Path(a['path']).expanduser().read_text(errors='replace')[:20000]}
    if name == 'write_file':
        Path(a['path']).expanduser().write_text(a['content']); return {'text': 'Written.'}
    if name not in GUI_TOOLS: return {'text': f'Unknown: {name}'}
    p = gui(); k = K['k']
    if name == 'click': pyautogui.click(a['x'] * k, a['y'] * k, button=a.get('button', 'left'), clicks=2 if a.get('double') else 1)
    elif name == 'type': type_text(a['text'])
    elif name == 'key':
        keys = str(a.get('combo', "")).split("+");
        pyautogui.hotkey(*[KEYS.get(x.strip(), x.strip()) for x in keys]) if len(keys) > 1 else pyautogui.press(keys[0])
    elif name == 'scroll': pyautogui.scroll((1 if a.get('direction') == 'up' else -1) * int(a.get('clicks', 5)))
    time.sleep(0.3); return {'text': 'Done. Screenshot attached.', 'image': screenshot()}

# Phase 3: Model setup instructions
def phase3_wizard():
    print("\\n  AI Model Setup (Phase 3)")
    print("  [1] EASY: Ollama + phi-3:mini  (instant, out-of-the-box)")
    print("      • Get Ollama: https://ollama.ai")
    print("      • Run:     ollama pull phi-3:mini")
    print("      • ~3.8B params, 'a little dumber' but instant")
    print()
    print("  [2] DETAILED: API key config")
    print("  [1] OpenRouter  [2] OpenAI  [3] Anthropic  [4] Google  [5] Custom")
    print("  [0] SKIP: Demo mode (no AI)")
    print()
    choice = input("Choice [1-0]: ").strip() if sys.stdin.isatty() else "0"
    print()
    if choice == '1':
        print("  Easy: Install Ollama, then: ollama pull phi-3:mini")
        print("  Use: ollama://phi-3:mini")
    elif choice == '2':
        print("  Detailed: Get API key from chosen provider")
        c = input("Provider [1-5]: ").strip() if sys.stdin.isatty() else "0"
        providers = {'1':'OpenRouter','2':'OpenAI','3':'Anthropic','4':'Google','5':'Custom'}
        if c in providers: print(f"  Set API key for {providers[c]}")
    else:
        print("  Skipping - demo mode")

# Entry point
def run_agent(port, minutes, auto_ui):
    from http.server import ThreadingHTTPServer
    import threading as th
    server = ThreadingHTTPServer(("127.0.0.1", port), H)
    url = f"http://127.0.0.1:{port}"
    print("[server] Started at " + url)
    if auto_ui:
        try: webbrowser.open(url)
        except: print(f"  Open: {url}")
    def serve():
        try: server.serve_forever()
        except OSError: pass
    th.Thread(target=serve, daemon=True).start()
    print("[agent] Session started - AI can control this computer")
    print("[agent] Ends in %d minutes" % minutes)
    import time as t
    try: t.sleep(minutes * 60)
    except KeyboardInterrupt: pass
    finally: server.shutdown(); print("\n[agent] Session stopped.")

def main():
    parser = argparse.ArgumentParser(description="AI computer control")
    parser.add_argument("--port", type=int, default=PORT, help="port")
    parser.add_argument("--minutes", type=int, default=60, help="session time")
    parser.add_argument("--no-ui", action="store_true", help="skip auto-browser")
    args = parser.parse_args()
    if args.minutes < 1: sys.exit("--minutes must be at least 1")

    print("[phase 1] Easy installation mode...")
    # bootstrap would go here

    print("\\n  Phase 3: AI Model Selection")
    print("  Choose option:")
    print("    [1] Easy Ollama  [2] Detailed API  [0] Skip")
    choice = input("Enter [1-0]: ").strip() if sys.stdin.isatty() else "0"
    print()

    if choice == '1':
        print("  Install Ollama from https://ollama.ai")
        print("  Then: ollama pull phi-3:mini")
        print("  Use: ollama://phi-3:mini")
    elif choice == '2':
        print("  Get API key from: OpenRouter, OpenAI, Anthropic, Google, Custom")
        c = input("Choice [1-5]: ").strip() if sys.stdin.isatty() else "0"
        if c in "12345": print(f"  Configure {providers.get(c,c)} API key")
    # else: demo mode

    run_agent(args.port, args.minutes, auto_ui=not args.no_ui)

if __name__ == '__main__':
    main()
