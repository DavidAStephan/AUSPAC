#!/usr/bin/env python3
"""apply_PM0.py -- ROW PM0 (register 1.-573): the mining VA deflator is NOMINALLY HOMOGENEOUS. AU_PI_Q_M's exchange-rate leg carries the
VA leverage of the commodity price (long-run pass-through (a0 + a1)/(1 - rho) = 1.53), so a UNIFORM nominal shift (E_L and the domestic
price level together, e.g. a permanent inflation-target shift) moved the mining relative price. A domestic input-cost leg
  - (au_pqm_alpha0 + au_pqm_alpha1 - 1 + au_pqm_rho)*(AU_PQ_NM_CYC - AU_PQ_NM_CYC(-1))
makes the long-run response to a uniform nominal shift exactly 1 (derived from the ported parameters, no new one); the commodity-price
leverage is untouched. Law = history in prices.m (the loop, its evaluability mask and control MQ-C1).
Usage: python3 apply_PM0.py [--root <dd_twin dir>]."""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW PM0 (register 1.-573)'


def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_PM0: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_PM0: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_PM0: edited {rel} ({len(pairs)} anchors)')


CM = '(port_pqm.au_pqm_alpha0 + port_pqm.au_pqm_alpha1 - 1 + port_pqm.au_pqm_rho)'
edit('blocks/prices.mod', [
    ("            + au_pqm_alpha1*(100*AU_DPCOM(-1) + AU_E_L(-1) - AU_E_L(-2));",
     "            + au_pqm_alpha1*(100*AU_DPCOM(-1) + AU_E_L(-1) - AU_E_L(-2))\n"
     "  // " + SENT + ": the domestic INPUT-COST leg, so a uniform nominal shift moves the mining VA deflator 1:1 (the FX leg's long-run\n"
     "  // pass-through is (a0 + a1)/(1 - rho) = 1.53, the commodity leverage, which must apply to the RELATIVE commodity price only)\n"
     "            - (au_pqm_alpha0 + au_pqm_alpha1 - 1 + au_pqm_rho)*(AU_PQ_NM_CYC - AU_PQ_NM_CYC(-1));", 1, 'PI_Q_M law'),
])
edit('blocks/prices.m', [
    ("okqm(3:end) = finqm(3:end) & finqm(2:end-1) & isfinite(eL(1:end-2));",
     "okqm(3:end) = finqm(3:end) & finqm(2:end-1) & isfinite(eL(1:end-2)) & isfinite(pqcyc(3:end)) & isfinite(pqcyc(2:end-1));   % " + SENT, 1, 'mask'),
    ("                + port_pqm.au_pqm_alpha1*(100*dpcom_f(t-1) + eL(t-1) - eL(t-2));\n        pqml(t) = pqml(t-1) + piqm(t);",
     "                + port_pqm.au_pqm_alpha1*(100*dpcom_f(t-1) + eL(t-1) - eL(t-2)) ...\n"
     "                - " + CM + "*(pqcyc(t) - pqcyc(t-1));   % " + SENT + "\n        pqml(t) = pqml(t-1) + piqm(t);", 1, 'history loop'),
    ("               + port_pqm.au_pqm_alpha1*(100*dpcom_f(t-1) + eL(t-1) - eL(t-2)) );",
     "               + port_pqm.au_pqm_alpha1*(100*dpcom_f(t-1) + eL(t-1) - eL(t-2)) ...\n"
     "               - " + CM + "*(pqcyc(t) - pqcyc(t-1)) );   % " + SENT, 1, 'control MQ-C1'),
])
print('apply_PM0: done')
