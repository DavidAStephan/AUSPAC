#!/usr/bin/env python3
"""apply_SP_IMPC.py -- ROW SP.IMPC (RULING R341, register §1.-1017; PREREG_SP_IMPC.md): the import target constant is ANCHORED at the launch -- after the
ROW E1-m speed regressions, au_imp_tar_const and the fitted target history AU_M_O are shifted together by the launch-window mean distance (last 12 quarters,
the baseline rebase's window). Usage: apply_SP_IMPC.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_IMPC: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
F = 'blocks/imports.m'
assert 'ROW SP.IMPC' not in (root / F).read_text(encoding='utf-8'), 'apply_SP_IMPC: already applied'
rep(F, "port_ok = true;\nfor fn = fieldnames(port_m)', port_ok = port_ok && abs(pval(fn{1}) - port_m.(fn{1})) < 1e-12; end\n",
    "port_ok = true;\nfor fn = fieldnames(port_m)', port_ok = port_ok && abs(pval(fn{1}) - port_m.(fn{1})) < 1e-12; end\n"
    "% ⭑⭑ ROW SP.IMPC (R341, register §1.-1017; PREREG_SP_IMPC.md): THE TARGET CONSTANT IS ANCHORED AT THE LAUNCH. The full-sample mean of a target whose\n"
    "% relative prices trend down on the data (row SP.H2aR5) carried the baseline demand scalar's doubling (SP.YUP1, §1.-995) and the forecast of record's\n"
    "% launch dive (§1.-998). AFTER the speed regressions above (no intercept: the target's level would move an R89-adopted speed), the constant and the\n"
    "% fitted target history move together by the launch-window mean distance (the last 12 quarters, auspac_baseline's rebase window). An ANCHOR, not an\n"
    "% estimate; the estimated constant is reported beside it.\n"
    "impc_est = pval('au_imp_tar_const'); impc_k = find(isfinite(dbase.AU_M.data) & isfinite(dbase.AU_M_O.data)); impc_k = impc_k(end-11:end);\n"
    "impc_D = mean(log(dbase.AU_M.data(impc_k)) - dbase.AU_M_O.data(impc_k)); assert(isfinite(impc_D), 'imports ROW SP.IMPC: no launch-window distance');\n"
    "set_param_value('au_imp_tar_const', impc_est + impc_D); dbase.AU_M_O = dbase.AU_M_O + impc_D;\n"
    "impc_chk = mean(log(dbase.AU_M.data(impc_k)) - dbase.AU_M_O.data(impc_k)); assert(abs(impc_chk) < 1e-12, 'imports ROW SP.IMPC: the anchor did not close the window distance');\n"
    "fprintf('imports ROW SP.IMPC: au_imp_tar_const anchored %+.6f (estimated %+.6f, launch-window distance %+.6f over %s..%s)\\n', pval('au_imp_tar_const'), impc_est, impc_D, char(dbase.dates(impc_k(1))), char(dbase.dates(impc_k(end))));\n")
rep(F, "fprintf(fid, '  %-24s = %+.10f\\n', 'au_imp_tar_const', pval('au_imp_tar_const'));",
    "fprintf(fid, '  %-24s = %+.10f   <- ANCHORED at the launch (ROW SP.IMPC, R341): estimated %+.10f + the last-12-quarter distance %+.10f\\n', 'au_imp_tar_const', pval('au_imp_tar_const'), impc_est, impc_D);")
if DRY: print('apply_SP_IMPC: DRY -- all anchors found once; %s' % ', '.join(sorted(E)))
else:
    for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_IMPC: edited', root / rel)
