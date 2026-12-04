#!/usr/bin/env python3
"""bv3_edit_ih.py <workspace root> <candidates file> -- row BV3 workspace edit for run W6 (specs/BV3_SPEC.md section 10): dwellings at the with-trend form K optimum (dwelling.m iht_ec; port_ok reads iht_ec, so it follows).
The value is read from the candidates file (bv3_natives.py --p2), never typed; a run that is not OWED is refused; a path inside the repository is
refused; every anchor asserted exactly once; a file already carrying the marker is refused. Workspace only: the landing uses apply_BV3.py."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bv3_editlib as E
if len(sys.argv) != 3:
    sys.exit(__doc__)
ws = E.workspace(sys.argv[1]); kv = E.candidate(sys.argv[2], 'W6')
E.edit_ih(ws, kv['au_ecm_pac_ih'], E.WS_MARK)
print('BV3 EDIT (W6): DONE')
