#!/usr/bin/env python3
"""apply_MI8.py -- ROW MI8 (register §1.-522): the two consumers of mining capacity that read the CAPITAL CHAIN ALONE now read production's
object, capital chain PLUS the effective-labour leg at 1 - kappa_qk_m.
WHAT WAS WRONG. Production's ln_QN_m_cyc (au_pac.mod:2465) accumulates the FULL dln_y_star_m, which carries
(1-kappa_qk_m)*(dln_pop_bar + dln_lambdaN + dln_emprate + dln_lfp_star + dln_h_star) -- the growth of EFFECTIVE LABOUR SUPPLY. The twin's
AU_QNM_CYC accumulates the capital chain only. FOUR of its six consumers already add the leg back (AU_HH_YPOT, AU_X_O, AU_X_RES_USE, AU_Q_M --
rows N1.2 / N1.10 / N1.10c / M1); TWO never did, and production's counterparts of both read ln_QN_m_cyc:
  AU_IV_M    (au_pac.mod:3119 iv_m)      -- LIVE: chi_ivmcap = 1 in BOTH models (production's inline comment "chi_ivmcap=0 default" is itself
                                            stale; the compiled value is 1, adopted 2026-08-07, register §1.-16, and supply.m:167 asserts it).
  AU_QNM_ABS (au_pac.mod:3154 qn_m_abs)  -- CORRECTNESS ONLY: its one reader multiplies it by au_kappa_mqc, and kappa_mqc = 0 in production
                                            (supply.m:159 asserts it). A dead channel, written right so it stays right if the switch opens.
THE LAUNCH NORMALISATION IS REQUIRED, not decoration: AU_QNM_CYC is a de-drifted cycle (SS 0) and AU_ELS_L - AU_QM_TREND reads +8.899 at launch,
so the leg is taken against that launch value -- the same normalisation AU_HH_YPOT uses (au_elsqmt_launch, ROW N1.10).
⛔ THE HISTORY MOVES WITH THE LAW (trap 2): data/build_dbase.m builds AU_IV_M from this very expression, so both copies change in one edit.
Run from the repo root (or pass the root)."""
import os, sys
R = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else os.getcwd()
def edit(rel, pairs):
    p = os.path.join(R, rel); s = open(p, encoding='utf-8').read()
    for old, new in pairs:
        assert s.count(old) == 1, (rel, old[:70], s.count(old))
        s = s.replace(old, new, 1)
    open(p, 'w', encoding='utf-8').write(s); print('edited', rel)

edit('dd_twin/blocks/supply.mod', [
 ("au_xres_leff   // ROW N1.10c: 1 - kappa_qk_m, READ in supply.m",
  "au_xres_leff   // ROW N1.10c: 1 - kappa_qk_m, READ in supply.m. ⭐ ROW MI8 (2026-09-22) reuses it for AU_IV_M and AU_QNM_ABS: it is the SAME\n"
  "               // economic object (the effective-labour leg of mining capacity) and the SAME number, so a fourth alias for 1 - kappa_qk_m\n"
  "               // would be the defect the audit of 2026-09-22 already named (three names -- au_x_qm_leff, au_xres_leff, au_ypot_qk -- for it).\n"
  "au_qm_els0     // ROW MI8: the launch value of AU_ELS_L - AU_QM_TREND, READ in supply.m; the SAME normalisation consumption.mod calls au_elsqmt_launch"),
 ("au_xres_leff = 0.49;   % ROW N1.10c placeholder -- supply.m SETS it to 1 - kappa_qk_m",
  "au_xres_leff = 0.49;   % ROW N1.10c placeholder -- supply.m SETS it to 1 - kappa_qk_m\nau_qm_els0 = 0;        % ROW MI8 placeholder -- supply.m SETS it from the dbase"),
 ("  AU_QNM_ABS = au_rho_abs*AU_QNM_ABS(-1) + (1 - au_rho_abs)*AU_QNM_CYC;",
  "  // ⭐ ROW MI8 (2026-09-22, register 1.-522): production's qn_m_abs (au_pac.mod:3154) smooths ln_QN_m_cyc, which carries the EFFECTIVE-LABOUR\n"
  "  // leg as well as the capital chain; AU_QNM_CYC is the capital chain alone, so the leg is added here at 1 - kappa_qk_m against its launch value.\n"
  "  // ⚠ CORRECTNESS ONLY, AND SAID PLAINLY: this object's single reader (AU_YHAT_NM_DEM) multiplies it by au_kappa_mqc, and production's\n"
  "  // kappa_mqc = 0 (supply.m asserts it). Nothing observable moves. It is written right so that it IS right if that switch is ever opened.\n"
  "  AU_QNM_ABS = au_rho_abs*AU_QNM_ABS(-1) + (1 - au_rho_abs)*(AU_QNM_CYC + au_xres_leff*(AU_ELS_L - AU_QM_TREND - au_qm_els0));"),
 ("  AU_IV_M = au_chi_ivm*(au_w_qn_m - au_chi_xsup*au_eta_xm*au_w_x*au_w_x_res*au_mn_xres_c)*AU_QM_GAP\n"
  "          + au_chi_ivmcap*(au_w_qn_m - au_chi_xsup*au_eta_xm*au_w_x*au_w_x_res*au_mn_xres_c)*AU_QNM_CYC;",
  "  // ⭐ ROW MI8: the CAPACITY leg reads production's object -- ln_QN_m_cyc (au_pac.mod:3119 reads it), i.e. the capital chain PLUS the\n"
  "  // effective-labour leg at 1 - kappa_qk_m, against its launch value (AU_QNM_CYC is a de-drifted cycle at SS 0; AU_ELS_L - AU_QM_TREND is\n"
  "  // +8.899 at launch, so the normalisation is load-bearing, not decoration). LIVE: chi_ivmcap = 1 in both models.\n"
  "  AU_IV_M = au_chi_ivm*(au_w_qn_m - au_chi_xsup*au_eta_xm*au_w_x*au_w_x_res*au_mn_xres_c)*AU_QM_GAP\n"
  "          + au_chi_ivmcap*(au_w_qn_m - au_chi_xsup*au_eta_xm*au_w_x*au_w_x_res*au_mn_xres_c)*(AU_QNM_CYC + au_xres_leff*(AU_ELS_L - AU_QM_TREND - au_qm_els0));"),
])
edit('dd_twin/blocks/supply.m', [
 ("set_param_value('au_xres_leff', 1 - pprod('kappa_qk_m'));   % ROW N1.10c: READ, never typed",
  "set_param_value('au_xres_leff', 1 - pprod('kappa_qk_m'));   % ROW N1.10c: READ, never typed\n"
  "% ⭐ ROW MI8 (2026-09-22): the launch value of AU_ELS_L - AU_QM_TREND, computed HERE from the dbase by the SAME rule consumption.m uses for\n"
  "% au_elsqmt_launch (the last finite quarter) -- one rule, two blocks, and the assert below is what keeps them from drifting apart.\n"
  "mi8_elsqmt = dbase.AU_ELS_L.data - dbase.AU_QM_TREND.data;\n"
  "mi8_l = find(isfinite(mi8_elsqmt), 1, 'last');\n"
  "assert(~isempty(mi8_l), 'supply ROW MI8: no finite launch value for AU_ELS_L - AU_QM_TREND');\n"
  "set_param_value('au_qm_els0', mi8_elsqmt(mi8_l));\n"
  "assert(abs(pval('au_qm_els0') - mi8_elsqmt(mi8_l)) < 1e-12, 'supply ROW MI8: au_qm_els0 did not land');\n"
  "fprintf('supply ROW MI8: au_qm_els0 = %.12f (launch AU_ELS_L - AU_QM_TREND, %s); the effective-labour leg at 1 - kappa_qk_m = %.4f now reaches AU_IV_M (LIVE) and AU_QNM_ABS (dead at kappa_mqc = 0)\\n', ...\n"
  "        pval('au_qm_els0'), char(dbase.dates(mi8_l)), pval('au_xres_leff'));"),
])
# the history moves with the law (trap 2): build_dbase builds AU_IV_M from the same expression
edit('dd_twin/data/build_dbase.m', [
 # AU_QNM_ABS's history follows the SAME law (trap 2). Caught by Check H after the first build: the equation moved and this did not.
 ("fin = @(x) fillmissing(x, 'constant', 0);", "fin = @(x) fillmissing(x, 'constant', 0);\nmi8_cap = @(t) fin(AU_QNM_CYC(t)) + mi8_leff*(fin(mi8_els(t)) - mi8_els0);   % ROW MI8: production's ln_QN_m_cyc (see the note above)"),
 ("        QABS(t) = m5.rho_abs*QABS(t-1) + (1 - m5.rho_abs)*fin(AU_QNM_CYC(t));",
  "        QABS(t) = m5.rho_abs*QABS(t-1) + (1 - m5.rho_abs)*mi8_cap(t);   % ROW MI8: the SAME capacity object AU_IV_M reads (supply.mod)"),
 ("IVM(k0) = d5.chi_ivm*nf_m*fin(AU_QM_GAP(k0)) + d5.chi_ivmcap*nf_m*fin(AU_QNM_CYC(k0));",
  "IVM(k0) = d5.chi_ivm*nf_m*fin(AU_QM_GAP(k0)) + d5.chi_ivmcap*nf_m*mi8_cap(k0);"),
 # the shared handle, defined ONCE and before its first use (the QABS loop runs earlier than the IVM block)
 ("IADv = zz(); IADE = zz(); QDEM = zz(); QABS = zz(); YNMD = zz(); NMK = zz(); DW = zz();",
  "IADv = zz(); IADE = zz(); QDEM = zz(); QABS = zz(); YNMD = zz(); NMK = zz(); DW = zz();\n"
  "% ROW MI8 (2026-09-22): PRODUCTION'S MINING-CAPACITY OBJECT, ln_QN_m_cyc -- the capital chain AU_QNM_CYC PLUS the effective-labour leg at\n"
  "% 1 - kappa_qk_m, taken against its launch value (AU_QNM_CYC is a de-drifted cycle at SS 0). THE SAME EXPRESSION supply.mod carries in\n"
  "% AU_IV_M and AU_QNM_ABS; the pilot gate's WALL 1 and Check H are what hold the two copies together.\n"
  "mi8_leff = 1 - kappa_qk_m;   mi8_els = AU_ELS_L - AU_QM_TREND;\n"
  "mi8_els0 = mi8_els(find(isfinite(mi8_els), 1, 'last'));   % the handle itself is created below, once `fin` exists (MATLAB captures at creation)"),
 ("    IVM(t)  = d5.chi_ivm*nf_m*fin(AU_QM_GAP(t)) + d5.chi_ivmcap*nf_m*fin(AU_QNM_CYC(t));",
  "    IVM(t)  = d5.chi_ivm*nf_m*fin(AU_QM_GAP(t)) + d5.chi_ivmcap*nf_m*mi8_cap(t);"),
])
print('MI8 applied')
