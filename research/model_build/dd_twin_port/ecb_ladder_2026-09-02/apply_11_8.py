#!/usr/bin/env python3
"""apply_11_8.py -- ROW 11.8 (ruling R54, 2026-09-14, principal-delegated): clause 3' gets the NEGLIGIBILITY rule clause3_scan.py
has applied since row KE2. A class-sign loss is scored NEGLIGIBLE -- pinned OPEN, NOT a kill -- when the before-value is known
(a D3_VAL row) and |before| < NEGL AND |after| < NEGL, NEGL READ from auspac/parity/negl_floor.m (the same floor clause3_scan
reads; never typed). Ground: the sign then flipped between two numbers below the floor the programme already treats as "nothing
happens" (row 8.1's two eps_pQ_nm/RER kills: +0.0035 -> -0.0074, +0.0038 -> -0.0054). Fail closed: no floor readable => no exemption.
Usage: python3 apply_11_8.py [--apply]"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
P = os.path.join(REPO, 'auspac', 'aux', 'check_three_regime.py')

E = [
("""# ============================================================================== the pin
def parse_pin():""",
"""def _negl():
    \"\"\"ROW 11.8 / R54: the negligibility floor, READ from parity/negl_floor.m (clause3_scan.py's source). None => fail closed.\"\"\"
    kp = os.path.join(DD, 'parity', 'negl_floor.m')
    try:
        m = re.search(r'^\\s*v\\s*=\\s*([0-9.eE+-]+)\\s*;', open(kp, encoding='utf-8').read(), re.M)
    except OSError:
        return None
    return float(m.group(1)) if m else None


# ============================================================================== the pin
def parse_pin():"""),
("""        KNIFE = _knife()
        d3_lobe = set()""",
"""        KNIFE = _knife()
        NEGL = _negl()
        d3_lobe = set()
        d3_negl = set()"""),
("""            if reg == 'R0' and not (pin['R0_AUSPACQ'] and cells[(sh, leg)].get('r0auspacq')):
                continue
            was = pin['D3_VAL'].get(key)""",
"""            was = pin['D3_VAL'].get(key)
            # ⚖ R54 (row 11.8): both sides below the negligibility floor => the sign flipped between two
            # rounding-scale numbers; NEGLIGIBLE, pinned OPEN, NOT a kill (clause3_scan.py's KE2 rule).
            # Quarter-free, so it precedes R50's R0 auspac-quarter guard.
            if was is not None and NEGL is not None and abs(was[0]) < NEGL and abs(val) < NEGL:
                d3_negl.add(key)
                continue
            if reg == 'R0' and not (pin['R0_AUSPACQ'] and cells[(sh, leg)].get('r0auspacq')):
                continue"""),
("""        d3_new = sorted(d3_now - pin['D3_OPEN'] - d3_lobe)""",
"""        d3_new = sorted(d3_now - pin['D3_OPEN'] - d3_lobe - d3_negl)"""),
("""            if known:
                mark, note = 'o', '  OPEN-KNOWN (ratcheted)'
            elif key in d3_lobe:""",
"""            if known:
                mark, note = 'o', '  OPEN-KNOWN (ratcheted)'
            elif key in d3_negl:
                mark = '~'
                note = ('  ⚖ R54 NEGLIGIBLE, NOT A KILL: |before| and |after| both below the floor %.3g' % NEGL)
            elif key in d3_lobe:"""),
("""    # C11b/C11c -- ROW 11.16's FAIL-CLOSED legs.""",
"""    # C11d/C11e -- ROW 11.8 / R54's NEGLIGIBILITY rule. The synthetic eps_i/gdp_pct cell is AGREE-; both
    # sides below the floor => not a kill (C11d); the same flip with the AFTER value above the floor => kill (C11e).
    ng = _negl()
    run('C11d a sign flip with BOTH sides below the NEGL floor is NOT a kill (R54)', _SYN_BANDS,
        _syn_table(gdp_r0='+%.4f' % (ng / 2), gdp_r0_q=15, gdp_r0_tq=9),
        pin_txt=pinbase + tw + 'D3_VAL | R0 | eps_i | gdp_pct | %.6f | 9\\n' % (-ng / 2), expect_kill=False,
        expect_in=['R54 NEGLIGIBLE, NOT A KILL'])
    run('C11e the same flip with the AFTER value ABOVE the floor IS still a kill', _SYN_BANDS,
        _syn_table(gdp_r0='+%.4f' % (ng * 3), gdp_r0_q=15, gdp_r0_tq=9),
        pin_txt=pinbase + tw + 'D3_VAL | R0 | eps_i | gdp_pct | %.6f | 9\\n' % (-ng / 2), expect_kill=True,
        expect_in=['THE STAGE LOST THIS SIGN'])
    # C11b/C11c -- ROW 11.16's FAIL-CLOSED legs."""),
]
s = open(P, encoding='utf-8').read()
n = 0
for a, b in E:
    if s.count(b) == 1:
        print('NOOP'); continue
    assert s.count(a) == 1, 'anchor count %d: %s' % (s.count(a), a[:70])
    s = s.replace(a, b); n += 1; print('OK')
if '--apply' in sys.argv:
    open(P, 'w', encoding='utf-8').write(s); print('APPLIED %d' % n)
else:
    print('DRY RUN %d' % n)
