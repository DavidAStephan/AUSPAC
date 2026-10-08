#!/usr/bin/env python3
"""check_known_limitations.py -- CHECK KL (row DB6.3, register §1.-746): auspac/KNOWN_LIMITATIONS.md regenerates byte-identically from the
disclosures, the register's §4, the readiness matrix and the written body. Wrapper; writes nothing."""
import os, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(os.path.dirname(here))
gen = os.path.join(root, 'research', 'model_build', 'programmes', 'deployment_blockers_workflow_2026-10-07', 'tools', 'make_known_limitations.py')
r = subprocess.run([sys.executable, gen, '--check'], capture_output=True, text=True); out = (r.stdout or r.stderr).strip().splitlines()
print(out[-1] if out else 'CHECK KL: FAIL -- no output'); sys.exit(r.returncode)
