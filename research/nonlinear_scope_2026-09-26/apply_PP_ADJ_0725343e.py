#!/usr/bin/env python3
"""apply_PP_ADJ_0725343e.py -- PIN CHANGE for the principal (register 1.-658): adjudicate Check PP's finding on commit
0725343e, which carried the principal's `check_three_regime.py --repin` (D2 INSIDE 16/20/16) WITHOUT battery L162A's token in the
same commit. The re-pin was written from L162A's own committed artefacts (class table 09-27 17:33, model 491d626c3d17; its token
dd_twin/L162A.done, committed alongside this script). Precedent: 23d62722 (the principal's --repin under R99, adjudicated OK).
The defect was the agent's commit hygiene (the token belonged in the same commit), not the pin's content.
Appends one line to dd_twin/aux/pin_provenance_pin.txt; refuses a second run.  Run from the repo root."""
import pathlib, sys
p = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin' / 'aux' / 'pin_provenance_pin.txt'
t = p.read_text()
if t.startswith('0725343e:') or '\n0725343e:' in t:
    sys.exit('apply_PP_ADJ_0725343e: already adjudicated')
line = ('0725343e:three_regime_pin.txt | OK | the principal\'s own --repin (register §1.-656/-657, 2026-09-27): the D2 rows '
        'INSIDE 16/20/16 were written from battery L162A\'s committed artefacts (class_table_report.txt of model 491d626c3d17), whose '
        'token is dd_twin/L162A.done; the agent committed the re-pin without that token in the same commit (hygiene, disclosed in '
        '§1.-658), the values themselves are run-written. Precedent 23d62722.\n')
p.write_text(t if t.endswith('\n') else t + '\n')
p.write_text(p.read_text() + line)
print('apply_PP_ADJ_0725343e: adjudication line appended to dd_twin/aux/pin_provenance_pin.txt')
