#!/usr/bin/env python3
"""apply_3_5.py -- ROW 3.5 (+ its import auspac, 3.5m): the export and import O-targets read production's PRICE-COMPETITIVENESS LEVELS in place of
the cyclical AU_S_GAP proxy. Filed by row 11.20 (register §1.-439; research/model_build/dd_twin_port/lean/ROW_11.20.md M3/M4).

Production (read-only):
  ln_x_eq    ... + gamma_x    * ((pcm_aud_level - pQ_level_nm_cyc)/100)                    au_pac.mod:2961
  ln_m_ne_eq ... + gamma_m_pne* ((p_M_ne_level  - pQ_level_nm)/100)                        au_pac.mod:3008
  ln_m_e_eq  ... + gamma_m_pe * ((p_M_e_level   - pQ_level_nm)/100)                        au_pac.mod:3028
Auspac today: AU_X_O ... + gamma_x_w*AU_S_GAP (gamma_x/100 typed) and AU_M_O ... + gamma_m_w*AU_S_GAP (gamma_m_pne/100 typed). The cyclical gap
parks near zero under a PERMANENT terms-of-trade shock, where production's levels carry s_bar (e_level error-corrects to s_bar, §1.-169), so
the auspac's non-mining demand parks 22x production's and its policy rate parks with the wrong sign (§1.-437/§1.-439).
Auspac after (dyn_ols parses param*VARIABLE only -- measured: 'unexpected node' on param*(expr)/100 -- so each level is a NAMED state):
  AU_X_O ... + au_gamma_x*AU_RER_PQ_GAP              AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC)/100 ALREADY exists (prices.mod:1429, ladder
                                                      row 2.1), production's exact object with its /100 bridge visible in its own definition
  AU_M_O ... + au_gamma_m_ne_w*AU_RPM_NE_GAP + au_gamma_m_e_w*AU_RPM_E_GAP
             AU_RPM_NE_GAP = (AU_P_M_NE_L - AU_P_QNM_L)/100,  AU_RPM_E_GAP = (AU_P_M_E_L - AU_P_QNM_L)/100   (NEW identities, imports.mod)
             au_gamma_m_ne_w = w_m_ne*gamma_m_pne, au_gamma_m_e_w = w_m_e*gamma_m_pe: the auspac has ONE aggregate import volume, so production's two
             relative-price loadings are weighted onto it by production's own composite weights (DERIVED from READ values, never typed).
  - PERCENT price levels -> FRACTION log targets via the visible /100. The prices block (pilot 7c) writes every level before the trade blocks.
  - The OLS constant is still the only estimated object in each target.
Guards that read the retired names are repointed in the same edit: parity/shock_base_of.m (eps_wdr arm base), parity/phase_attribution.m
(target decomposition). Usage: python3 apply_3_5.py --root <repo-root> [--apply]"""
import argparse, os
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
R = os.path.abspath(A.root); J = lambda *p: os.path.join(R, 'auspac', *p)
EDITS = {
 J('blocks', 'exports.mod'): [
  ("AU_QNM_CYC\n// ⛔ M6 STAGE 7 STEP L2 REMOVED AU_HH_COR",
   "AU_QNM_CYC\nAU_RER_PQ_GAP   // ROW 3.5: production's competitiveness level (pcm_aud_level - pQ_level_nm_cyc)/100, prices.mod:1429\n// ⛔ M6 STAGE 7 STEP L2 REMOVED AU_HH_COR"),
  ("au_w_x_res\ngamma_x_w\nau_ecm_pac_x", "au_w_x_res\nau_gamma_x\nau_ecm_pac_x"),
  ("gamma_x_w     = 0.003928;", "au_gamma_x    = 0.3928;     // ROW 3.5: placeholder; exports.m READS production gamma_x"),
  ("           + gamma_x_w*AU_S_GAP + res_AU_X_O;",
   "           // ⭐ ROW 3.5 (2026-09-15): production's price-competitiveness LEVEL gamma_x*((pcm_aud_level - pQ_level_nm_cyc)/100); the /100\n"
   "           // PERCENT->FRACTION bridge is visible in AU_RER_PQ_GAP's own definition (prices.mod:1429).\n"
   "           // [superseded] + gamma_x_w*AU_S_GAP (the cyclical proxy; it parks near zero under a PERMANENT terms-of-trade shock, §1.-439)\n"
   "           + au_gamma_x*AU_RER_PQ_GAP + res_AU_X_O;"),
 ],
 J('blocks', 'exports.m'): [
  ("              & isfinite(dbase.AU_QNM_CYC.data) & isfinite(dbase.AU_QM_TREND.data));",
   "              & isfinite(dbase.AU_QNM_CYC.data) & isfinite(dbase.AU_QM_TREND.data) ...\n"
   "              & isfinite(dbase.AU_RER_PQ_GAP.data));   % ROW 3.5: the competitiveness level's history (prices.m, pilot 7c)"),
  ("    'au_x_ag_val',  pprod('w_x_ag_val'));",
   "    'au_x_ag_val',  pprod('w_x_ag_val'), ...\n    'au_gamma_x',   pprod('gamma_x'));   % ROW 3.5: production's competitiveness-level loading (au_pac.mod:2961), on AU_RER_PQ_GAP"),
  ("fprintf(fid, '  %-24s = %+.10f   (= gamma_x/100; the S_GAP proxy for production''s price\\n', 'gamma_x_w', pval('gamma_x_w'));\n"
   "fprintf(fid, '                              competitiveness, one deflator short — unchanged convention)\\n');",
   "fprintf(fid, '  %-24s = %+.10f   (ROW 3.5: production gamma_x, PORTED, on AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC)/100 --\\n', 'au_gamma_x', pval('au_gamma_x'));\n"
   "fprintf(fid, '                              production''s competitiveness LEVEL; [superseded] gamma_x_w*AU_S_GAP proxy)\\n');"),
 ],
 J('blocks', 'imports.mod'): [
  ("AU_IAD_L\n// ⭑⭑⭑ LADDER ROW 2.1 / PHASE C STEP 2",
   "AU_IAD_L\n// ⭐ ROW 3.5m: production's two RELATIVE IMPORT PRICES as named states (dyn_ols reads param*VARIABLE only).\nAU_RPM_NE_GAP\nAU_RPM_E_GAP\n// ⭑⭑⭑ LADDER ROW 2.1 / PHASE C STEP 2"),
  ("AU_G_IAD\nAU_S_GAP\n",
   "AU_G_IAD\n// ROW 3.5m: [superseded] AU_S_GAP (the target's cyclical proxy, its only reader). The price levels, prices.mod-owned:\nAU_P_M_NE_L\nAU_P_M_E_L\nAU_P_QNM_L\n"),
  ("au_m_abs\ngamma_m_w\nchi_m_cyc_w", "au_m_abs\nau_gamma_m_ne_w\nau_gamma_m_e_w\nchi_m_cyc_w"),
  ("gamma_m_w   = -0.008615;",
   "au_gamma_m_ne_w = -0.818425;   // ROW 3.5m: placeholder; imports.m DERIVES w_m_ne*gamma_m_pne from READ values\n"
   "au_gamma_m_e_w  = -0.0095;     // ROW 3.5m: placeholder; imports.m DERIVES w_m_e*gamma_m_pe from READ values"),
  ("  AU_M_tmp = au_imp_tar_const + au_m_abs*AU_IAD_L + gamma_m_w*AU_S_GAP\n",
   "  // ⭐ ROW 3.5m (2026-09-15): production's RELATIVE IMPORT PRICES (:3008 ne, :3028 e) weighted by w_m_ne/w_m_e onto the one aggregate volume.\n"
   "  // [superseded] + gamma_m_w*AU_S_GAP (the cyclical proxy, §1.-439).\n"
   "  AU_M_tmp = au_imp_tar_const + au_m_abs*AU_IAD_L + au_gamma_m_ne_w*AU_RPM_NE_GAP + au_gamma_m_e_w*AU_RPM_E_GAP\n"),
  ("  [name='AU_IAD_L']\n",
   "  // ⭐ ROW 3.5m: production's relative import prices (p_M_ne_level - pQ_level_nm)/100 and (p_M_e_level - pQ_level_nm)/100. PERCENT price\n"
   "  // levels -> FRACTION via the visible /100. No residual: an identity on prices.mod's own levels (imports.m asserts the history satisfies it).\n"
   "  [name='AU_RPM_NE_GAP']\n  AU_RPM_NE_GAP = (AU_P_M_NE_L - AU_P_QNM_L)/100;\n"
   "  [name='AU_RPM_E_GAP']\n  AU_RPM_E_GAP = (AU_P_M_E_L - AU_P_QNM_L)/100;\n\n"
   "  [name='AU_IAD_L']\n"),
 ],
 J('blocks', 'imports.m'): [
  ("              & isfinite(dbase.AU_S_GAP.data) & isfinite(dbase.AU_Y_GAP.data) ...",
   "              & isfinite(dbase.AU_P_M_NE_L.data) & isfinite(dbase.AU_P_M_E_L.data) & isfinite(dbase.AU_P_QNM_L.data) ...   % ROW 3.5m\n"
   "              & isfinite(dbase.AU_Y_GAP.data) ..."),
  ("dbase.AU_M_tmp = log(dbase.AU_M);\n",
   "dbase.AU_M_tmp = log(dbase.AU_M);\n"
   "% ⭐ ROW 3.5m: the two relative import prices' HISTORY, from prices.m's levels (pilot 7c), BEFORE dyn_ols reads the target.\n"
   "dbase.AU_RPM_NE_GAP = dseries((dbase.AU_P_M_NE_L.data - dbase.AU_P_QNM_L.data)/100, dbase.dates(1), 'AU_RPM_NE_GAP');\n"
   "dbase.AU_RPM_E_GAP  = dseries((dbase.AU_P_M_E_L.data  - dbase.AU_P_QNM_L.data)/100, dbase.dates(1), 'AU_RPM_E_GAP');\n"
   "assert(sum(isfinite(dbase.AU_RPM_NE_GAP.data)) > 40 && sum(isfinite(dbase.AU_RPM_E_GAP.data)) > 40, ...\n"
   "       'imports ROW 3.5m: the relative import price histories are empty -- the target would be fitted on nothing');\n"),
  ("    'au_wm_e',      pprod('w_m_e'));",
   "    'au_wm_e',      pprod('w_m_e'), ...\n"
   "    'au_gamma_m_ne_w', pprod('w_m_ne')*pprod('gamma_m_pne'), ...   % ROW 3.5m: DERIVED, au_pac.mod:1699 x :3008\n"
   "    'au_gamma_m_e_w',  pprod('w_m_e')*pprod('gamma_m_pe'));        % ROW 3.5m: DERIVED, au_pac.mod:1700 x :3028"),
  ("fprintf(fid, '  %-24s = %+.10f   (= gamma_m_pne/100 on AU_S_GAP; a depreciation (s_gap > 0)\\n', ...\n        'gamma_m_w', pval('gamma_m_w'));\n"
   "fprintf(fid, '                              LOWERS desired imports — production''s sign)\\n');",
   "fprintf(fid, '  %-24s = %+.10f   (ROW 3.5m: = w_m_ne*gamma_m_pne, DERIVED, on AU_RPM_NE_GAP = (AU_P_M_NE_L - AU_P_QNM_L)/100)\\n', ...\n        'au_gamma_m_ne_w', pval('au_gamma_m_ne_w'));\n"
   "fprintf(fid, '  %-24s = %+.10f   (ROW 3.5m: = w_m_e*gamma_m_pe, DERIVED, on AU_RPM_E_GAP = (AU_P_M_E_L - AU_P_QNM_L)/100)\\n', ...\n        'au_gamma_m_e_w', pval('au_gamma_m_e_w'));\n"
   "fprintf(fid, '                              a dearer import LOWERS desired imports — production''s sign; [superseded] gamma_m_w*AU_S_GAP)\\n');"),
  ("    {'AU_IMP_ECM', 'AU_IMP_TARGET', 'AU_IAD_L', ...\n",
   "    {'AU_IMP_ECM', 'AU_IMP_TARGET', 'AU_IAD_L', 'AU_RPM_NE_GAP', 'AU_RPM_E_GAP', ...   % ROW 3.5m: RULE 15, the two new identities\n"),
 ],
 J('parity', 'shock_base_of.m'): [
  ("    dSG = s1.AU_S_GAP(rs).data(end)   - s0.AU_S_GAP(rs).data(end);\n"
   "    b = (dXO - pval('au_w_x_res')*dQC - pval('gamma_x_w')*dSG) / pval('au_x_wdr_eff');",
   "    % ROW 3.5: the competitiveness leg is now production's LEVEL, AU_RER_PQ_GAP, netted with its own loading.\n"
   "    dCP = s1.AU_RER_PQ_GAP(rs).data(end) - s0.AU_RER_PQ_GAP(rs).data(end);\n"
   "    b = (dXO - pval('au_w_x_res')*dQC - pval('au_gamma_x')*dCP) / pval('au_x_wdr_eff');"),
 ],
 J('parity', 'phase_attribution.m'): [
  ("    P = {'AU_WDR_L', 'au_x_wdr_eff'; 'AU_QNM_CYC', 'au_w_x_res'; 'AU_S_GAP', 'gamma_x_w'};",
   "    P = {'AU_WDR_L', 'au_x_wdr_eff'; 'AU_QNM_CYC', 'au_w_x_res'; 'AU_RER_PQ_GAP', 'au_gamma_x'};   % ROW 3.5: the competitiveness LEVEL"),
  ("    P = {'AU_IAD_L', 'au_m_abs'; 'AU_S_GAP', 'gamma_m_w'; 'AU_Y_GAP', 'chi_m_cyc_w'};",
   "    P = {'AU_IAD_L', 'au_m_abs'; 'AU_RPM_NE_GAP', 'au_gamma_m_ne_w'; 'AU_RPM_E_GAP', 'au_gamma_m_e_w'; 'AU_Y_GAP', 'chi_m_cyc_w'};   % ROW 3.5m"),
 ],
}
n = 0
for path, subs in EDITS.items():
    s = open(path, encoding='utf-8').read()
    for a, b in subs:
        if s.count(b) == 1: print('NOOP', os.path.basename(path)); continue
        assert s.count(a) == 1, '%s: anchor count %d: %r' % (os.path.basename(path), s.count(a), a[:70])
        s = s.replace(a, b); n += 1; print('OK  ', os.path.basename(path))
    if A.apply: open(path, 'w', encoding='utf-8').write(s)
print('%s %d' % ('APPLIED' if A.apply else 'DRY RUN', n))
