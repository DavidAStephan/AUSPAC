# patch_xc.py -- variant XC = feer_rel.py + nocap.py
import sys, subprocess, os
h = os.path.dirname(os.path.abspath(__file__))
for s in ('feer_rel.py', 'nocap.py'): subprocess.run([sys.executable, os.path.join(h, s), sys.argv[1]], check=True)
