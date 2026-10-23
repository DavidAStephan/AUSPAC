#!/usr/bin/env python3
"""apply_SP_H2aR4.py -- ROW SP.H2aR4 (RULING R326, register §1.-985; PREREG_SP_H2aR4.md): the BUSINESS-INVESTMENT deflator history on ABS data
(apply_SP_H2a.py --overlay-only --families IB: the 5206 T5 IPD; imports stay on their law) with NO trend term, and the user cost's two estimated
coefficients CALIBRATED at the record's values (98161965063a: au_rkb_i10y 0.0676986514847918, au_rkb_ar_L1 0.8907411805671234; the four derived legs
follow from ar as before). Why calibrated: on the actual-data history the OLS long-rate leg is WRONG-SIGNED (-0.023, SP.H2aR3 S4-o) and the model fails
W3e with it (3.15e-2); held at the record's coefficients it passes (S4-r, 5.21e-3) -- R272 "calibrate coefs", disclosed. The estimate is still run
and printed (a disclosure), then overridden. No declaration change. Usage: apply_SP_H2aR4.py [--root <auspac>] [--dry]."""
import sys, pathlib, subprocess
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_H2aR4: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
FM = 'blocks/financial.m'
assert 'ROW SP.H2aR4' not in (root / FM).read_text(encoding='utf-8'), 'apply_SP_H2aR4: sentinel present'
rep(FM, "catch ME_\n    fprintf('P67E PRECONDITION: oo_.ols.AU_RKB_GAP standard errors UNAVAILABLE (%s) — REPORTED, not worked around\\n', ME_.message);\nend\n",
        "catch ME_\n    fprintf('P67E PRECONDITION: oo_.ols.AU_RKB_GAP standard errors UNAVAILABLE (%s) — REPORTED, not worked around\\n', ME_.message);\nend\n"
        "% ⭐ ROW SP.H2aR4 (R326, register §1.-985): CALIBRATED. Since the business-investment deflator history is the ABS IPD (no trend term), the OLS above\n"
        "% runs on the ACTUAL relative price of capital, which trends down about 0.42 %/q; the long-rate leg then turns wrong-signed (SP.H2aR3 S4-o: -0.023)\n"
        "% and the model fails W3e (3.15e-2). The two coefficients are held at the record's values (98161965063a, estimated on the earlier law history;\n"
        "% S4-r passes W3e at 5.21e-3) -- calibrated where the data do not identify them (R272), DISCLOSED. The estimate above stays printed.\n"
        "h2r4_est = [pval('au_rkb_i10y'), pval('au_rkb_ar_L1')];\n"
        "set_param_value('au_rkb_i10y', 0.0676986514847918); set_param_value('au_rkb_ar_L1', 0.8907411805671234);\n"
        "fprintf('financial ROW SP.H2aR4: user cost CALIBRATED at the record values (au_rkb_i10y %.4f, au_rkb_ar_L1 %.4f); the actual-data OLS gave %+.4f / %+.4f (disclosed)\\n', ...\n"
        "        pval('au_rkb_i10y'), pval('au_rkb_ar_L1'), h2r4_est(1), h2r4_est(2));\n")
if DRY:
    print('apply_SP_H2aR4: DRY -- all anchors found once; %s' % ', '.join(sorted(E)))
    r = subprocess.run([sys.executable, str(HERE / 'apply_SP_H2a.py'), '--root', str(root), '--overlay-only', '--families', 'IB', '--dry'], capture_output=True, text=True)
    print(r.stdout.strip() or r.stderr.strip()); sys.exit(r.returncode)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H2aR4: edited', root / rel)
r = subprocess.run([sys.executable, str(HERE / 'apply_SP_H2a.py'), '--root', str(root), '--overlay-only', '--families', 'IB'], capture_output=True, text=True)
print(r.stdout.strip()); assert r.returncode == 0, r.stderr
