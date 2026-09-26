#!/usr/bin/env python3
"""apply_NL1A1.py -- ROW NL1-A1 (register 1.-621): dwelling VA reads the EXACT dwelling stock. AU_KDW_L = log(AU_KH) (the live exact PIM,
same delta_h) replaces the log-linear accumulator AU_KDW_L(-1) + AU_K_DW_G + au_g_y/100; its history is log(AU_KH); build_sector_layer
re-inverts AU_QADJ_DW on it, so dwelling VA at launch is unchanged. AU_K_DW_G (the growth-gap state the demand accumulators read) is NOT
touched -- row A3 owns it. Usage: python3 apply_NL1A1.py --root <dd_twin dir>"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW NL1-A1 (register 1.-621)'
def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_NL1A1: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_NL1A1: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_NL1A1: edited {rel} ({len(pairs)} anchors)')
edit('blocks/supply.mod', [
    ("  [name='AU_KDW_L']\n  AU_KDW_L = AU_KDW_L(-1) + AU_K_DW_G + au_g_y/100;",
     "  // " + SENT + ": the EXACT stock. The log-linear accumulator above (production's ln_K_dw, a first-order PIM at a fixed I/K, re-trended\n"
     "  // at au_g_y) disagreed with the live exact AU_KH by 0.31 log pts over history while AU_Q_DW read it at kappa_qh = 1: two capital\n"
     "  // objects for one stock. [superseded 2026-09-26: AU_KDW_L = AU_KDW_L(-1) + AU_K_DW_G + au_g_y/100]\n"
     "  [name='AU_KDW_L']\n  AU_KDW_L = log(AU_KH);", 1, 'KDW_L equation'),
    ("MODEL-BUILDING job and only this part of it is genuinely a port. ⛔ ALL FIVE ARE UNWIRED:",
     "MODEL-BUILDING job and only this part of it is genuinely a port. ⛔ ALL FIVE ARE UNWIRED [superseded 2026-09-26, " + SENT + ": AU_KDW_L is read by AU_Q_DW in the identities block]:", 1, 'stale comment'),
])
edit('blocks/supply.m', [
    ("dbase.AU_KDW_L = dseries(cumsum(b8inc), dbase.dates(1), 'AU_KDW_L');",
     "dbase.AU_KDW_L = dseries(log(dbase.AU_KH.data), dbase.dates(1), 'AU_KDW_L');   % " + SENT + ": the exact stock's log (build_dbase's PIM)", 1, 'history'),
    ("fprintf('STAGE 8b supply: au_kappa_qh %.4f; AU_KDW_L/AU_DLN_YSTAR_DW_REP/AU_YHAT_NONFARM/AU_Q_DIV_L built, all UNWIRED\\n', ...",
     "fprintf('STAGE 8b supply: au_kappa_qh %.4f; AU_KDW_L (= log AU_KH, read by AU_Q_DW -- " + SENT + ")/AU_DLN_YSTAR_DW_REP/AU_YHAT_NONFARM/AU_Q_DIV_L built\\n', ...", 1, 'message'),
])
print('apply_NL1A1: done')
