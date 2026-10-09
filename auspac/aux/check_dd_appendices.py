#!/usr/bin/env python3
"""check_dd_appendices.py -- CHECK DD-APP (row DB6.2, register §1.-777): the RDP's Appendices B-D for the model of record regenerate
byte-identically from documentation/AUSPAC_MODEL_DESCRIPTION.md (itself held to the compiled model by Check DD-DESC). Wrapper; writes nothing."""
import os, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(os.path.dirname(here))
gen = os.path.join(root, 'research', 'model_build', 'programmes', 'deployment_blockers_workflow_2026-10-07', 'tools', 'make_dd_appendices.py')
r = subprocess.run([sys.executable, gen, '--check'], capture_output=True, text=True); out = (r.stdout or r.stderr).strip().splitlines()
print(out[-1] if out else 'CHECK DD-APP: FAIL -- no output'); sys.exit(r.returncode)
