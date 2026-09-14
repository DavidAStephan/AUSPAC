#!/usr/bin/env python3
"""check_twin_regime_table.py -- CHECK TT (row 12.1): the RDP's generated three-regime twin table must regenerate byte-identically from the live
class table. Thin wrapper over make_twin_regime_table.py --check so run_guard_sweep.sh never rewrites the artefact it audits."""
import os, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__))
r = subprocess.run([sys.executable, os.path.join(here, 'make_twin_regime_table.py'), '--check'], capture_output=True, text=True)
msg = (r.stdout.strip().splitlines() or ['no output'])[-1]
print('CHECK TT (twin regime table): %s -- %s' % ('PASS' if r.returncode == 0 else 'FAIL', msg))
sys.exit(r.returncode)
