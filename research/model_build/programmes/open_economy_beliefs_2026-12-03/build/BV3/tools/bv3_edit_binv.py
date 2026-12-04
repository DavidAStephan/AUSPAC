#!/usr/bin/env python3
"""bv3_edit_binv.py <workspace root> <candidates file> -- row BV3 workspace edit for run W1 (specs/BV3_SPEC.md section 10): business investment alone at its form K speed (business_inv.m: the set_param_value line and port_ok).
The value is read from the candidates file (bv3_natives.py --p2), never typed; a run that is not OWED is refused; a path inside the repository is
refused; every anchor asserted exactly once; a file already carrying the marker is refused. Workspace only: the landing uses apply_BV3.py."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bv3_editlib as E
if len(sys.argv) != 3:
    sys.exit(__doc__)
ws = E.workspace(sys.argv[1]); kv = E.candidate(sys.argv[2], 'W1')
E.edit_binv(ws, kv['au_ecm_pac_binv'], E.WS_MARK)
print('BV3 EDIT (W1): DONE')
