#!/usr/bin/env python3
"""bv3_edit_hours_set.py <workspace root> <candidates file> -- row BV3 workspace edit for run W4 (specs/BV3_SPEC.md section 10): the hours FORM S set (ex-2020-21 joint NLS): L1 via the R379 line, dy via the HOLD_DY literal (read because the FULL-sample set fails; bv3_natives.py refuses OWED otherwise), and the speed via the AUSPAC_LK DEFAULT in the source [a deliberate departure from the spec's 'AUSPAC_LK=<ec>, no source edit': the same reason the spec gives for W4K].
The value is read from the candidates file (bv3_natives.py --p2), never typed; a run that is not OWED is refused; a path inside the repository is
refused; every anchor asserted exactly once; a file already carrying the marker is refused. Workspace only: the landing uses apply_BV3.py."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bv3_editlib as E
if len(sys.argv) != 3:
    sys.exit(__doc__)
ws = E.workspace(sys.argv[1]); kv = E.candidate(sys.argv[2], 'W4')
E.edit_hours_set(ws, kv['au_ecm_pac_l'], kv['au_l_pac_L1'], kv['au_l_dy'], E.WS_MARK)
print('BV3 EDIT (W4): DONE')
