#!/usr/bin/env python3
"""check_dd_description.py -- CHECK DD-DESC (row DB6.1, register §1.-751): documentation/AUSPAC_MODEL_DESCRIPTION.md regenerates
byte-identically from the compiled model (the check_appendix_tables.py pattern: the consumer side of the model object), and carries every
named endogenous, the equation count and the parameter count. Wrapper; writes nothing."""
import os, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(os.path.dirname(here))
gen = os.path.join(root, 'research', 'model_build', 'programmes', 'deployment_blockers_workflow_2026-10-07', 'tools', 'make_dd_model_description.py')
r = subprocess.run([sys.executable, gen, '--check'], capture_output=True, text=True); out = (r.stdout or r.stderr).strip().splitlines()
print(out[-1] if out else 'CHECK DD-DESC: FAIL -- no output'); sys.exit(r.returncode)
