#!/usr/bin/env python3
"""apply_RVG.py -- PROGRAMME RV, batch G (PREREG_RVG.md; the principal's ruling R373, register §1.-1066, 2026-10-29: "wealth is generally
written as t-1 because it is a stock variable, end of period, income tax should be current period").
  R373  the live consumption target reads the PAYG (personal income tax) gap at t, not t-1 (RV2.7 / RVQ9 / G23): the belief target already
        reads it at t, so the h-vector forecast and the error-correction pull now sit on the same state. The PV loading is the present value
        of after-tax income FROM tau_t, k*(1-beta_c)/(1-beta_c*rho) (it was from tau_(t-1), k*(1-beta_c)*rho/(1-beta_c*rho)); the belief
        weight stays equal to it (R230). Wealth stays at t-1 (a stock, end of period). Amends R229's timing only.
Usage: apply_RVG.py --root <...>/auspac [--dry]. Every anchor asserted exactly once; a sentinel refuses a second application."""
import sys, pathlib
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else None
assert root is not None and (root / 'model' / 'consumption_joint.mod').is_file(), 'apply_RVG: --root <...>/auspac is required'
DRY = '--dry' in sys.argv; E = {}; REG = 'register §1.-1066'
def txt(rel): return E.get(rel) or (root / rel).read_text(encoding='utf-8')
def rep(rel, old, new, n=1):
    s = txt(rel); c = s.count(old)
    assert c == n, 'apply_RVG: %s anchor found %dx (want %d): %r' % (rel, c, n, old[:100]); E[rel] = s.replace(old, new.replace('@REG@', REG))
assert 'R373' not in (root / 'blocks/consumption.mod').read_text(encoding='utf-8'), 'apply_RVG: already applied'
D = 'blocks/consumption.mod'
rep(D, "  // and asserts it), read LAGGED as AU_PV_YH's legs are. It replaces the separate contemporaneous au_c_tw_tau*AU_TAU_PAYG_GAP term.\n"
       "               + au_c_pvtax*AU_TAU_PAYG_GAP(-1)\n",
       "  // and asserts it). It replaces the separate contemporaneous au_c_tw_tau*AU_TAU_PAYG_GAP term.\n"
       "  // ⭐ R373 (@REG@, the principal): income tax is a FLOW, read in the CURRENT period, as the belief target reads it -- G23's PAYG seam\n"
       "  // closed; the PV loading is the present value from tau_t (consumption.m). Wealth stays at t-1, a stock measured at the end of the period.\n"
       "  // superseded: + au_c_pvtax*AU_TAU_PAYG_GAP(-1), the PV from tau_(t-1), read lagged as AU_PV_YH's legs are (R229).\n"
       "               + au_c_pvtax*AU_TAU_PAYG_GAP\n")
M = 'blocks/consumption.m'
rep(M, "sf_w = (1 - pprod('beta_c')) * pval('rho_tau_PAYG') / (1 - pprod('beta_c')*pval('rho_tau_PAYG'));   % the AU_PV_YH formula on the gap's belief AR\n",
       "% ⭐ R373 (@REG@): the live target reads the gap at t, so the PV weight is the present value FROM tau_t, (1-beta)/(1-beta*rho) -- one rho fewer\n"
       "% than R229's PV from tau_(t-1), (1-beta)*rho/(1-beta*rho). The belief weight stays equal to it (R230).\n"
       "sf_w = (1 - pprod('beta_c')) / (1 - pprod('beta_c')*pval('rho_tau_PAYG'));   % the PV of the gap's belief AR, from the current quarter\n")
rep(M, "assert(abs(pval('au_c_pvtax') - sf_k*(1 - pprod('beta_c'))*pval('rho_tau_PAYG')/(1 - pprod('beta_c')*pval('rho_tau_PAYG'))) < 1e-14 && pval('au_c_pvtax') < 0, ...",
       "assert(abs(pval('au_c_pvtax') - sf_k*(1 - pprod('beta_c'))/(1 - pprod('beta_c')*pval('rho_tau_PAYG'))) < 1e-14 && pval('au_c_pvtax') < 0, ...   % R373")
for k, v in E.items():
    if DRY: print('would write', k)
    else: (root / k).write_text(v, encoding='utf-8'); print('apply_RVG: wrote', k)
