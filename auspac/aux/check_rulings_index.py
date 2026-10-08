#!/usr/bin/env python3
"""check_rulings_index.py -- CHECK RIDX (row DB6.6, register §1.-745): research/RULINGS_INDEX.tsv exists and the number of rulings with an
origin entry has not fallen below auspac/aux/rulings_index_pin.txt. Wrapper over the DB tools' make_rulings_index.py --check; writes nothing."""
import os, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(os.path.dirname(here))
gen = os.path.join(root, 'research', 'model_build', 'programmes', 'deployment_blockers_workflow_2026-10-07', 'tools', 'make_rulings_index.py')
r = subprocess.run([sys.executable, gen, '--check'], capture_output=True, text=True); out = (r.stdout or r.stderr).strip().splitlines()
print(out[-1] if out else 'CHECK RIDX: FAIL -- no output'); sys.exit(r.returncode)
