#!/usr/bin/env python3
"""check_rdp_estimates_table.py -- CHECK RDP-H: the RDP Appendix H table of the dd-form model's R89 estimation decisions regenerates
byte-identically from the block reports (row RDP1, register 1.-618). Thin wrapper over make_rdp_estimates_table.py --check, so the
guard sweep never rewrites the artefact it audits (Check TT's pattern)."""
import os, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__))
r = subprocess.run([sys.executable, os.path.join(here, 'make_rdp_estimates_table.py'), '--check'], capture_output=True, text=True)
print((r.stdout or r.stderr).strip().splitlines()[-1] if (r.stdout or r.stderr).strip() else 'CHECK RDP-H: FAIL -- no output')
sys.exit(r.returncode)
