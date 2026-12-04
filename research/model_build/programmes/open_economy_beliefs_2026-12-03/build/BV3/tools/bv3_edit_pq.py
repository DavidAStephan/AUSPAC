#!/usr/bin/env python3
"""bv3_edit_pq.py <workspace root> <candidates file> -- row BV3 workspace edit for run W2 (specs/BV3_SPEC.md section 10): the value-added price at its form K speed; au_pq_rer = theta_rer x speed / b0_pQ computed from the workspace's ported object (prices.m port_host, the AU2.B1-C1 literal half dropped as on D12; prices.mod placeholder).
The value is read from the candidates file (bv3_natives.py --p2), never typed; a run that is not OWED is refused; a path inside the repository is
refused; every anchor asserted exactly once; a file already carrying the marker is refused. Workspace only: the landing uses apply_BV3.py."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bv3_editlib as E
if len(sys.argv) != 3:
    sys.exit(__doc__)
ws = E.workspace(sys.argv[1]); kv = E.candidate(sys.argv[2], 'W2')
E.edit_pq(ws, kv['au_ecm_pac_pq'], E.WS_MARK)
print('BV3 EDIT (W2): DONE')
