#!/usr/bin/env python3
"""apply_B2a.py -- ROW B2a (register §1.-393): re-point the CONSUMPTION literal AU_PV_YH alone onto the belief states.

Row B2 (§1.-392) re-pointed both landed PV literals and killed at its dry run; two split dry runs put three of its four
kills and clause 2 on the WAGE literal AU_PV_U alone, the fourth on the conjunction, and measured AU_PV_YH alone clean.
This applies EXACTLY apply_B2.py's consumption-side edits (consumption.mod: the AU_PV_YH literal and its comment;
consumption.m: the history map and the history move above AU_PV_YH's; belief_state_arrival.m: the names-only mode) and
NONE of its wage-side edits -- the edit texts are IMPORTED from apply_B2.py, never re-typed, so the two cannot drift.
Every anchor is asserted exactly once before anything is written. `--check` writes nothing.
"""
import importlib.util, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(HERE))))
spec = importlib.util.spec_from_file_location('apply_B2', os.path.join(HERE, 'apply_B2.py'))
B2 = importlib.util.module_from_spec(spec); spec.loader.exec_module(B2)
KEEP = ('dd_twin/blocks/consumption.mod', 'dd_twin/blocks/consumption.m', 'dd_twin/blocks/belief_state_arrival.m')
EDITS = [e for e in B2.EDITS if e[0] in KEEP]
assert len(EDITS) == 6 and not any(e[0].startswith('dd_twin/blocks/wages') for e in EDITS), 'apply_B2a: unexpected edit set'


def main():
    check = '--check' in sys.argv
    txt = {}
    for f, old, new in EDITS:
        t = txt.setdefault(f, open(os.path.join(ROOT, f)).read())
        assert t.count(old) == 1, f'{f}: anchor occurs {t.count(old)} time(s): {old[:80]!r}'
        assert new not in t, f'{f}: replacement already present'
    print(f'apply_B2a: {len(EDITS)} anchors asserted in {len(txt)} files (apply_B2.py consumption-side edits only)')
    if check:
        return 0
    for f, old, new in EDITS:
        txt[f] = txt[f].replace(old, new)
    for f, t in txt.items():
        open(os.path.join(ROOT, f), 'w').write(t)
    print('apply_B2a: applied')
    return 0


if __name__ == '__main__':
    sys.exit(main())
