import os
import sys

sys.stdout = open(os.devnull, 'w')
sys.stderr = sys.stdout
sys.argv = [sys.argv[0], '--no-ui']

from agent import main

main()
