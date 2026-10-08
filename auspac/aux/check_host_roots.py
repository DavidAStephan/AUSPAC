#!/usr/bin/env python3
"""check_host_roots.py -- CHECK ROOTS (row DB2.3, register §1.-738): the roots of every PAC host's own homogeneous polynomial at the
shipped (ec, ar), recomputed from the live model object, against auspac/aux/host_roots_pin.txt. A root crossing real->complex or a
modulus rising by more than 0.05 is a disclosure the landing row must own (re-pin only with that row). Thin wrapper over
research/model_build/programmes/deployment_blockers_workflow_2026-10-07/tools/host_roots.py --check; writes nothing."""
import os, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(os.path.dirname(here))
gen = os.path.join(root, 'research', 'model_build', 'programmes', 'deployment_blockers_workflow_2026-10-07', 'tools', 'host_roots.py')
r = subprocess.run([sys.executable, gen, '--check'], capture_output=True, text=True)
out = (r.stdout or r.stderr).strip().splitlines(); print('\n'.join(out) if out else 'CHECK ROOTS: FAIL -- no output'); sys.exit(r.returncode)
