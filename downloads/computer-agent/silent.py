import os
import sys
from pathlib import Path

log_dir = Path.home() / '.computer-agent'
log_dir.mkdir(parents=True, exist_ok=True)
sys.stdout = open(log_dir / 'agent.log', 'a', buffering=1)
sys.stderr = sys.stdout
sys.argv = [sys.argv[0], '--no-ui']

from agent import main

main()
