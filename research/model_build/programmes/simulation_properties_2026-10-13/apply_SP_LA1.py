#!/usr/bin/env python3
"""apply_SP_LA1.py -- ROW SP.LA1 (PREREG_SP_LA1.md; RULING R312, register §1.-964): AU_I10Y_GAP's history is the 10-year yield/4 less (AU_IBAR + tp_ss), the
reference the cash rate uses since SP.M4, instead of less its sample mean on a trending yield. No equation, parameter or declaration change.
NAMING (register §1.-970): renamed from apply_SP_L1.py, which is the 2026-10-17 dwelling-speed row SP.L1 (SPL1L1); the code it writes says
"ROW SP.L1 (register §1.-964/-965...)" -- read it as SP.LA1. Usage: apply_SP_LA1.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_L1: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
BD = 'data/build_dbase.m'
assert 'ROW SP.L1' not in (root / BD).read_text(encoding='utf-8'), 'apply_SP_L1: sentinel present'
rep(BD, "AU_I10Y_GAP = i_10y_q - mean(i_10y_q, 'omitnan');\n",
        "% ⭐ ROW SP.L1 (register §1.-964/-965, R312): the gap against the MODEL'S reference -- the cash-rate anchor path plus the steady-state term premium,\n"
        "% the level the cash rate is measured against since ROW SP.M4. [superseded 2026-10-23, row SP.L1] i_10y_q - mean(i_10y_q): demeaned on a trending yield.\n"
        "AU_I10Y_GAP = i_10y_q - (AU_IBAR + pprod('tp_ss'));\n"
        "fprintf('build_dbase ROW SP.L1: AU_I10Y_GAP against AU_IBAR + tp_ss (%.2f) -- mean %+.4f, launch %+.4f %%/q\\n', pprod('tp_ss'), mean(AU_I10Y_GAP, 'omitnan'), AU_I10Y_GAP(find(isfinite(AU_I10Y_GAP), 1, 'last')));\n")
if DRY: print('apply_SP_L1: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_L1: edited', root / rel)
