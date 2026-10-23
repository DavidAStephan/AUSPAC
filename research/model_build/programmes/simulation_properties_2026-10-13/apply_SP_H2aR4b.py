#!/usr/bin/env python3
"""apply_SP_H2aR4b.py -- ROW SP.H2aR4, the provenance fix (register §1.-987): REPORT TEXT ONLY in blocks/financial.m, after the landing battery
SPH2AR4L1 (Check V failed: the P67E section printed the actual-data OLS estimate as `au_rkb_i10y = -0.0229 ... SIGNIFICANT`, i.e. as the ESTIMATED tag of
a value that is no longer live -- the live value is the calibrated 0.0677). The OLS lines are re-worded so they carry no `name = value` tag (`OLS ... (NOT
LIVE)`), and an IMPOSED (calibrated) section prints the live values. No model, parameter or equation change; the compiled .mod is unchanged.
Usage: apply_SP_H2aR4b.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_H2aR4b: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
FM = 'blocks/financial.m'
assert 'ROW SP.H2aR4' in (root / FM).read_text(encoding='utf-8') and 'SP.H2aR4b' not in (root / FM).read_text(encoding='utf-8'), 'apply_SP_H2aR4b: needs H2aR4, not yet b'
rep(FM, "        fprintf(fid, '  %-14s = %+.10f   se %.6f   t %+8.2f   %s\\n', RKB_T(q).name, RKB_T(q).beta, ...\n",
        "        fprintf(fid, '  OLS %-14s : %+.10f   se %.6f   t %+8.2f   %s   (NOT LIVE: calibrated, ROW SP.H2aR4)\\n', RKB_T(q).name, RKB_T(q).beta, ...   % SP.H2aR4b: no `name = value` tag\n")
rep(FM, "fprintf(fid, '\\n=== P67E PRECONDITION: THE SIGNIFICANCE OF THE RATE LEG (driver §3.2) ====\\n');\n",
        "fprintf(fid, '\\n=== IMPOSED (calibrated, ROW SP.H2aR4, R326, register §1.-985): the LIVE user-cost coefficients, held at the record 98161965063a values ===\\n');\n"
        "fprintf(fid, '  %-16s = %+.10f\\n  %-16s = %+.10f\\n', 'au_rkb_i10y', pval('au_rkb_i10y'), 'au_rkb_ar_L1', pval('au_rkb_ar_L1'));   % SP.H2aR4b\n"
        "fprintf(fid, '\\n=== P67E PRECONDITION: THE SIGNIFICANCE OF THE RATE LEG (driver §3.2) ====\\n');\n")
if DRY: print('apply_SP_H2aR4b: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H2aR4b: edited', root / rel)
