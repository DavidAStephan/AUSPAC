#!/usr/bin/env python3
"""check_provenance_table.py -- CHECK PV-TAB (row DB2.1, register §1.-738): the parameter provenance table regenerates from the live
model object, the block reports and the frozen reference, and its UNCLASSIFIED count has not grown past auspac/aux/provenance_table_pin.txt
(a shrink-only ratchet: a new parameter nobody can classify must be classified, or the rule extended, before it lands). Thin wrapper
over research/model_build/programmes/deployment_blockers_workflow_2026-10-07/tools/make_provenance_table.py --check (the generator
writes evidence/db2/provenance.tsv; this guard writes nothing)."""
import os, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(os.path.dirname(here))
gen = os.path.join(root, 'research', 'model_build', 'programmes', 'deployment_blockers_workflow_2026-10-07', 'tools', 'make_provenance_table.py')
r = subprocess.run([sys.executable, gen, '--check'], capture_output=True, text=True)
out = (r.stdout or r.stderr).strip().splitlines()
print(out[-1] if out else 'CHECK PV-TAB (provenance table): FAIL -- no output'); sys.exit(r.returncode)
