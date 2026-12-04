#!/usr/bin/env python3
"""bv3_edit_hours_k.py <workspace root> <candidates file> -- row BV3 workspace edit for run W4K (specs/BV3_SPEC.md section 10): the hours speed ALONE, lags 0.40, -0.0048, 0.0201 held: a SOURCE edit of the AUSPAC_LK default (a lost environment variable cannot make the read vacuous; bv3_ws_read.sh also unsets AUSPAC_LK).
The value is read from the candidates file (bv3_natives.py --p2), never typed; a run that is not OWED is refused; a path inside the repository is
refused; every anchor asserted exactly once; a file already carrying the marker is refused. Workspace only: the landing uses apply_BV3.py."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bv3_editlib as E
if len(sys.argv) != 3:
    sys.exit(__doc__)
ws = E.workspace(sys.argv[1]); kv = E.candidate(sys.argv[2], 'W4K')
E.edit_hours_k(ws, kv['au_ecm_pac_l'], E.WS_MARK)
print('BV3 EDIT (W4K): DONE')
