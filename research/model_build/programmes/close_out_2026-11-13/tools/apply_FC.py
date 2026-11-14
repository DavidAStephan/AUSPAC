#!/usr/bin/env python3
"""apply_FC.py --root <tree> -- follow-up rows FC1, FC2, FC3 of the close-out (research/model_build/programmes/close_out_2026-11-13/LOG.md; evidence/fc_t0.txt,
FC1a_tierD_R0.txt, FCall_tierD_R0_MCE.txt; Tier D form of FC3: tools/dev_patch_fc3.py). Flow-of-funds audit: the budget's stabiliser and cyclical tax rates reached household
income at other dollars than the budget booked.

<tree> is the directory that CONTAINS auspac/ (the repo root, or a workspace copy such as ~/AUSPAC_fc_ws). --root is REQUIRED and every path is resolved from it, never
from __file__, so the script cannot touch the live tree unless it is NAMED as the root. Applies on a tree where apply_AF1.py has already been applied (AF1 also edits
blocks/fiscal.m, at the port-loop report line and the au_dis_tax tag; no anchor here overlaps).

Edits (every anchor asserted to match exactly once; every file computed in memory first, written only if every anchor held; refuses if FC1 is applied):
  FC1  blocks/fiscal.m   au_alpha_tr_tauG = tau_G_ss x (-sf_k) / (transfer share of w_sav x au_w_bG_payg) = 0.743037 (was the archived model's 0.4): one budget dollar of the stabiliser
                         is one dollar of household transfers. Set right after the e7map port (the trH history recursion reads it before STEP F), asserted to 1e-6 of 0.743037;
                         re-derived from the model's own au_w_sav_* after STEP F's port and asserted to 1e-12; the e7map report line says DERIVED.
       blocks/fiscal.mod placeholder 0.4 -> 0.743037.
  FC2  blocks/prices.m   au_tau_gst_y IMPOSED 0 (was alpha_tau 0.05); the GST gap's history residual (ay_gst) reads the model value; report line tagged IMPOSED.
       blocks/prices.mod placeholder 0.05 -> 0.
       blocks/fiscal.m   au_cit_ygap IMPOSED 0 (was alpha_tau 0.05), set with FC1; the company-tax residual res_fisc_taucit (m2_rc) reads the model value; report line tagged IMPOSED.
       blocks/fiscal.mod placeholder 0.05 -> 0.
  FC3  blocks/prices.mod AU_PI_C reads au_pc_gst*100*AU_TAU_GST_GAP (the gap is a FRACTION, the law is %/q); comment resolved.
       blocks/prices.m   every history twin of that law (the pic recursion, its SP.H2c residual, control AG-C1) and the ROW DF estimator (the GST offset on the left-hand side
                         of df_ols and the fitted value that builds res_AU_PI_C) read 100*gst.
       probes/m5_auspac_cpi_perm_probe.m  f_GST and the K_pic floor read 100*au_pc_gst.
       aux/unit_bridges_pin.txt  Check BR row au_pc_gst | alpha_GST (value factor 1; the 100 sits on the variable).
NOT TOUCHED (owed at landing): every *_pin.txt other than the one row above (provenance, minted_loadings, zero_loaded: au_tau_gst_y and au_cit_ygap are new exactly-zero
parameters), every *_report.txt, the generated joints, auspac_model_object.json, simulation/estimation/*, fiscal_cit_history.m (its law recursion is overwritten by the data and its
std>0 control needs the ported alpha_tau), the paper.
"""
import argparse, re, sys
from pathlib import Path

ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
ap.add_argument('--root', required=True, help='directory that contains auspac/ (REQUIRED; never defaults, never __file__)')
args = ap.parse_args()
ROOT = Path(args.root).expanduser().resolve()
A = ROOT / 'auspac'
if not (A / 'blocks' / 'fiscal.m').is_file():
    sys.exit('REFUSED: %s/auspac/blocks/fiscal.m not found -- --root must be the directory that contains auspac/' % ROOT)

FILES = {k: A / v for k, v in dict(
    fis='blocks/fiscal.m', fismod='blocks/fiscal.mod', prm='blocks/prices.m', prmod='blocks/prices.mod',
    probe='probes/m5_auspac_cpi_perm_probe.m', pin='aux/unit_bridges_pin.txt').items()}
T = {k: p.read_text(encoding='utf-8') for k, p in FILES.items()}
for k, t in T.items():
    if 'ROW FC1' in t or re.search(r'ROW FC[123](?![0-9a-z])', t):
        sys.exit('REFUSED: row FC is already applied (%s contains "ROW FC1/2/3")' % FILES[k])
LOG = []


def once(key, old, new, what):
    n = T[key].count(old)
    assert n == 1, 'FC anchor for "%s" in %s matched %d times (want 1)' % (what, FILES[key].name, n)
    T[key] = T[key].replace(old, new)
    LOG.append('%-30s %s' % (FILES[key].name, what))


# ---------------------------------------------------------------------------------------------------------------- FC1 + FC2 (cit)  fiscal.m
once('fis', "assert(e7worst < 1e-12, 'fiscal STEP E: port failed, worst |diff| %.3e on %s', e7worst, e7worstname);\n",
r"""assert(e7worst < 1e-12, 'fiscal STEP E: port failed, worst |diff| %.3e on %s', e7worst, e7worstname);
% ⭐⭐ ROW FC1 / ROW FC2 (2026-11-14; research/model_build/programmes/close_out_2026-11-13/evidence/fc_t0.txt): two declared overrides of the exact port above (like au_rho_wlth and ROW TX1), set HERE
% because the transfers history (the trH recursion below) and the company-tax residual (m2_rc below) read them before STEP F runs.
% FC1: the budget's stabiliser AU_TAU_G_GAP reaches household transfers at au_alpha_tr_tauG = tau_G_ss x (-sf_k) / (transfer share of w_sav x au_w_bG_payg): ONE budget dollar of the stabiliser is ONE dollar of
% household transfers, valued with the same disposable-income-to-GDP ratio (au_w_bG_payg / 0.70) the income-tax leg uses. = 0.065 x 0.70 / (0.130288 x 0.47) = 0.743037. [superseded 2026-11-14, row FC1] the
% archived model's calibration 0.4 (the budget booked about twice the dollars households received). au_w_sav_* are not yet ported to AUSPAC names here (STEP F's f7map is further down, and ports production's w_sav
% exactly), so the shares are READ from production; the STEP F re-check below asserts the same derivation on the model's own au_w_sav_* and sf_k.
fc1_sf_k = -0.70;   % = consumption.m's sf_k; the re-check after ROW TX1 asserts fc1_sf_k == tx1_sf_k, which asserts that line
fc1_share_t = pprod_e('w_sav_T')/(pprod_e('w_sav_L') + pprod_e('w_sav_T') + pprod_e('w_sav_P'));
set_param_value('au_alpha_tr_tauG', pval('au_tau_G_ss')*(-fc1_sf_k)/(fc1_share_t*pval('au_w_bG_payg')));
assert(abs(pval('au_alpha_tr_tauG') - 0.743037) < 1e-6, 'ROW FC1: au_alpha_tr_tauG = %.9f, want 0.743037 (tau_G_ss 0.065 x 0.70 / (transfer share 0.130288 x au_w_bG_payg 0.47)).', pval('au_alpha_tr_tauG'));
fprintf('ROW FC1: au_alpha_tr_tauG = %.9f (tau_G_ss %.4f x %.2f / (transfer share %.6f x au_w_bG_payg %.2f)); the archived 0.4 overridden\n', pval('au_alpha_tr_tauG'), pval('au_tau_G_ss'), -fc1_sf_k, fc1_share_t, pval('au_w_bG_payg'));
% FC2: the company-tax gap's cyclical loading au_cit_ygap is IMPOSED 0. It was the income-tax law's alpha_tau (0.05), never estimated for this gap; on the company-tax gap's own data (data/tax_rates_q.csv) it is +0.004 (t 0.04),
% unidentified, and at 0.05 the budget booked cyclical company-tax revenue that no private account pays. [superseded 2026-11-14, row FC2] 'alpha_tau' -> au_cit_ygap by the e7map port (kept exact above, then overridden).
% The history is the data (ROW SP.M2); m2_rc below reads the model value, so law and history agree. alpha_tau itself (the income-tax gap) and au_tauG_ygap are not touched.
set_param_value('au_cit_ygap', 0);
assert(pval('au_cit_ygap') == 0, 'ROW FC2: au_cit_ygap = %g, want 0 (imposed).', pval('au_cit_ygap'));
fprintf('ROW FC2: au_cit_ygap = %g (imposed; the ported alpha_tau 0.05 overridden)\n', pval('au_cit_ygap'));
""", 'FC1 au_alpha_tr_tauG derived + FC2 au_cit_ygap imposed 0 after the e7map port')

once('fis', "fprintf('ROW TX1: au_dis_tax = %.9f (sf_k %.2f - labour share x au_alpha_wth_payg %.2f); au_alpha_tr_payg = %g\\n', pval('au_dis_tax'), tx1_sf_k, pval('au_alpha_wth_payg'), pval('au_alpha_tr_payg'));\n",
r"""fprintf('ROW TX1: au_dis_tax = %.9f (sf_k %.2f - labour share x au_alpha_wth_payg %.2f); au_alpha_tr_payg = %g\n', pval('au_dis_tax'), tx1_sf_k, pval('au_alpha_wth_payg'), pval('au_alpha_tr_payg'));
% ROW FC1 re-check, now that STEP F has ported the model's own au_w_sav_* and TX1 has asserted sf_k: the same derivation on the model's values must give the value the transfers history above used.
assert(fc1_sf_k == tx1_sf_k, 'ROW FC1: the sf_k used for au_alpha_tr_tauG (%.2f) is not the after-tax scale %.2f.', fc1_sf_k, tx1_sf_k);
fc1_chk = pval('au_tau_G_ss')*(-tx1_sf_k)/((pval('au_w_sav_t')/(pval('au_w_sav_l') + pval('au_w_sav_t') + pval('au_w_sav_p')))*pval('au_w_bG_payg'));
assert(abs(fc1_chk - pval('au_alpha_tr_tauG')) < 1e-12 && abs(pval('au_alpha_tr_tauG') - 0.743037) < 1e-6, 'ROW FC1: au_alpha_tr_tauG = %.12f but the derivation on the model''s own au_w_sav_* gives %.12f (want 0.743037).', pval('au_alpha_tr_tauG'), fc1_chk);
""", 'FC1 re-check after STEP F / ROW TX1 (model values, 1e-12)')

once('fis', "    fprintf(fid, '  %-24s = %+.16g   <- %s\\n', e7map{k,2}, pval(e7map{k,2}), src_);\n",
r"""    if strcmp(e7map{k,2}, 'au_alpha_tr_tauG'), src_ = 'DERIVED, ROW FC1: tau_G_ss x 0.70 / (transfer share x w_bG_payg): one budget dollar of the stabiliser is one dollar of household transfers; the archived 0.4 overridden'; end   % ROW FC1: the model value is the derivation (no 'ported' in the tag: check_provenance would class it PORTED)
    if strcmp(e7map{k,2}, 'au_cit_ygap'), src_ = 'IMPOSED 0 (ROW FC2): unidentified on the company-tax gap''s data (+0.004, t 0.04); at the ported 0.05 the budget booked cyclical revenue no private account paid'; end   % ROW FC2
    fprintf(fid, '  %-24s = %+.16g   <- %s\n', e7map{k,2}, pval(e7map{k,2}), src_);
""", 'e7map report loop: au_alpha_tr_tauG tag DERIVED (ROW FC1), au_cit_ygap tag IMPOSED 0 (ROW FC2)')

once('fis', "fprintf(fid, '\\n=== DERIVED (computed from the data by this script, not read and not typed) ===\\n');\n",
r"""fprintf(fid, '  ROW FC1 / ROW FC2 override two values after the exact port above (au_alpha_tr_tauG and au_cit_ygap): the value printed on each of their lines is the model value, and its tag says how it is set.\n');
fprintf(fid, '\n=== DERIVED (computed from the data by this script, not read and not typed) ===\n');
""", 'e7map report: override note line')

# ---------------------------------------------------------------------------------------------------------------- fiscal.mod placeholders
once('fismod', "au_rho_wealth_smooth = 0.98; au_pi_ss = 0.625; au_rho_tr = 0.5; au_alpha_tr_tauG = 0.4;\n",
     "au_rho_wealth_smooth = 0.98; au_pi_ss = 0.625; au_rho_tr = 0.5; au_alpha_tr_tauG = 0.743037;   // ROW FC1: placeholder equal to the derived value (fiscal.m sets and asserts it); [superseded 2026-11-14] the archived 0.4\n",
     'placeholder au_alpha_tr_tauG = 0.743037 (ROW FC1)')
once('fismod', "au_rho_tau_CIT = 0.94; au_cit_ygap = 0.05;\n",
     "au_rho_tau_CIT = 0.94; au_cit_ygap = 0;   // ROW FC2: IMPOSED 0 (fiscal.m sets it); [superseded 2026-11-14] alpha_tau 0.05\n",
     'placeholder au_cit_ygap = 0 (ROW FC2)')

# ---------------------------------------------------------------------------------------------------------------- FC2 (gst)  prices.m
once('prm', "set_param_value('au_tau_gst_y',   pprod('alpha_tau'));\n"
            "assert(abs(pval('au_pq_hat_gst') - pprod('a_pQ_GST')) < 1e-15 ...\n"
            "    && abs(pval('au_tau_gst_rho') - pprod('rho_tau_GST')) < 1e-15 ...\n"
            "    && abs(pval('au_tau_gst_y')   - pprod('alpha_tau')) < 1e-15, ...\n"
            "    'M6 S7D: the tau_GST port did not take');\n",
r"""% ⭐ ROW FC2 (2026-11-14; research/model_build/programmes/close_out_2026-11-13/evidence/fc_t0.txt): au_tau_gst_y, the GST gap's cyclical loading on AU_Y_GAP, is IMPOSED 0. It was the income-tax law's alpha_tau (0.05),
% never estimated for this gap: on the GST gap's own data (data/tax_rates_q.csv) the estimate is -0.016 (t -1.2) and the ported 0.05 is rejected (t -4.9), so the budget booked cyclical GST revenue no private
% account paid. [superseded 2026-11-14, row FC2] set_param_value('au_tau_gst_y', pprod('alpha_tau')). The history recursion below (ay_gst) and its residual res_pq_taugst read the model value, so law = history.
% The belief-companion loading au_pq_hat_gst, the persistence au_tau_gst_rho and alpha_tau itself (the income-tax gap) are unchanged.
set_param_value('au_tau_gst_y',   0);
assert(abs(pval('au_pq_hat_gst') - pprod('a_pQ_GST')) < 1e-15 ...
    && abs(pval('au_tau_gst_rho') - pprod('rho_tau_GST')) < 1e-15 ...
    && pval('au_tau_gst_y') == 0, ...
    'M6 S7D / ROW FC2: the tau_GST port did not take (au_tau_gst_y must be the imposed 0)');
""", 'au_tau_gst_y imposed 0 (ROW FC2), asserts updated')
once('prm', "rho_gst = pprod('rho_tau_GST'); ay_gst = pprod('alpha_tau');\n",
     "rho_gst = pprod('rho_tau_GST'); ay_gst = pval('au_tau_gst_y');   % ROW FC2: the model value (imposed 0), so the law the residual below is taken against is the law the joint carries. [superseded 2026-11-14, row FC2] pprod('alpha_tau')\n",
     'ay_gst reads pval(au_tau_gst_y)')
once('prm', "fprintf(fid, '  %-24s = %+.10f   PORTED alpha_tau (au_pac.mod:3345, LIVE leg only)\\n', ...\n",
     "fprintf(fid, '  %-24s = %+.10f   <- IMPOSED 0 (ROW FC2): the estimate on the GST gap''s data is -0.016 (t -1.2); the ported alpha_tau 0.05 is rejected (t -4.9)\\n', ...\n",
     'report line au_tau_gst_y tagged IMPOSED 0 (ROW FC2)')

# ---------------------------------------------------------------------------------------------------------------- FC3  prices.mod
once('prmod', "au_pq_hat_gst = 0.05;  au_tau_gst_rho = 0.90;  au_tau_gst_y = 0.05;",
     "au_pq_hat_gst = 0.05;  au_tau_gst_rho = 0.90;  au_tau_gst_y = 0;   // ROW FC2: au_tau_gst_y IMPOSED 0 (prices.m sets it); [superseded 2026-11-14] alpha_tau 0.05",
     'placeholder au_tau_gst_y = 0 (ROW FC2)')
once('prmod', "  // production is READ-ONLY and this port is covariant to the answer.\n",
"""  // production is READ-ONLY and this port is covariant to the answer.
  // ROW FC3 (2026-11-14): THE UNIT QUESTION IS RESOLVED HERE. AUSPAC's AU_TAU_GST_GAP is a FRACTION (the rate gap in fractions: fiscal.mod's budget reads it as au_w_c*AU_TAU_GST_GAP, with no scale), and AU_PI_C is %/q,
  // so the consumer-price law carries a visible 100* on it (au_pc_gst*100*AU_TAU_GST_GAP; the coefficient stays the ported 0.05 per percentage point). Every history twin of that law in prices.m reads the same 100*.
""", 'comment: unit question resolved (ROW FC3)')
once('prmod', "  // bridges become ONE visible 100* on diff(log(AU_PQ_NM)) here -- AU_PI_G, AU_PI_M and\n  // AU_TAU_GST_GAP are already PERCENT and take none. §8.6: the LHS is bare, the 100* is on\n",
"  // bridges become ONE visible 100* on diff(log(AU_PQ_NM)) here -- AU_PI_G and AU_PI_M are already PERCENT and take none.\n"
"  // ROW FC3 (2026-11-14): AU_TAU_GST_GAP is NOT percent, it is a FRACTION, and carries its own visible 100* on the GST term below. [superseded] 'AU_TAU_GST_GAP are already PERCENT and take none'. §8.6: the LHS is bare, the 100* is on\n",
     'comment: AU_TAU_GST_GAP is a FRACTION (ROW FC3)')
once('prmod', "          + au_pc_gst*AU_TAU_GST_GAP\n", "          + au_pc_gst*100*AU_TAU_GST_GAP\n", 'AU_PI_C GST term reads au_pc_gst*100*AU_TAU_GST_GAP (ROW FC3)')

# ---------------------------------------------------------------------------------------------------------------- FC3  prices.m (history twins and the DF estimator)
once('prm', "pig = dbase.AU_PI_G.data; pim = dbase.AU_PI_M.data; gst = dbase.AU_TAU_GST_GAP.data;\n",
     "pig = dbase.AU_PI_G.data; pim = dbase.AU_PI_M.data; gst = dbase.AU_TAU_GST_GAP.data;   % ROW FC3: gst is a FRACTION; every copy of AU_PI_C's law below reads au_pc_gst*100*gst, the .mod's visible bridge\n",
     'gst note (ROW FC3)')
once('prm', "                                           + pval('au_pc_omega')*pim(t) ) ...\n               + pval('au_pc_gst')*gst(t) + pcleg(t);\n    else\n",
     "                                           + pval('au_pc_omega')*pim(t) ) ...\n               + pval('au_pc_gst')*100*gst(t) + pcleg(t);   % ROW FC3: the *100 bridge\n    else\n",
     'pic history recursion reads 100*gst')
once('prm', "+ pval('au_pc_omega')*pim(t) ) + pval('au_pc_gst')*gst(t) + pcleg(t));\n",
     "+ pval('au_pc_omega')*pim(t) ) + pval('au_pc_gst')*100*gst(t) + pcleg(t));   % ROW FC3: the *100 bridge\n",
     'SP.H2c residual reads 100*gst')
once('prm', "               + pval('au_pc_gst')*gst(t) + pcleg(t) ) - h2c_res_c(t);",
     "               + pval('au_pc_gst')*100*gst(t) + pcleg(t) ) - h2c_res_c(t);",
     'control AG-C1 reads 100*gst')
once('prm', "df_gst = df_g('AU_TAU_GST_GAP');\n",
     "df_gst = df_g('AU_TAU_GST_GAP');   % ROW FC3: a FRACTION; the law reads au_pc_gst*100*df_gst, and so does the imposed offset below and the fitted value\n",
     'df_gst note (ROW FC3)')
once('prm', "st = df_ols(df_y - df_T - pval('au_pc_gst')*df_gst, [df_L(df_y) - df_T,",
     "st = df_ols(df_y - df_T - pval('au_pc_gst')*100*df_gst, [df_L(df_y) - df_T,",
     'ROW DF estimator: GST offset on the left-hand side reads 100*df_gst')
once('prm', "       + pval('au_pc_gst')*df_gst + pval('au_b_ecm_pc')*df_gap + df_legs;\n",
     "       + pval('au_pc_gst')*100*df_gst + pval('au_b_ecm_pc')*df_gap + df_legs;\n",
     'ROW DF fitted value (res_AU_PI_C) reads 100*df_gst')

# ---------------------------------------------------------------------------------------------------------------- FC3  probe, Check BR row
once('probe', "(1 - au_pc_omega)*(100*au_pc_w_nm + au_pc_w_nmk) + au_pc_omega) + au_pc_gst + 1 + isCF",
     "(1 - au_pc_omega)*(100*au_pc_w_nm + au_pc_w_nmk) + au_pc_omega) + 100*au_pc_gst + 1 + isCF",
     'K_pic floor: 100*au_pc_gst (ROW FC3)')
once('probe', "        f_GST = au_pc_gst*dv_GST;\n",
     "        f_GST = au_pc_gst*100*dv_GST;   % ROW FC3: the law's visible *100 on the FRACTION GST gap\n",
     'f_GST reads 100*au_pc_gst*dv_GST (ROW FC3)')
last = "au_cpi_trad_w      | w_cpi_trad      | pct | pct | pct | pct | 1 | EXPECTED | ROW 2.6 [T2]: the tradables SHARE of the headline CPI, a weight, no bridge\n"
once('pin', last, last +
     "au_pc_gst | alpha_GST | pct | pct | frac | pct | 1 | EXPECTED | ROW FC3 (2026-11-14): the value is the ported 0.05 per percentage point of the GST gap (factor 1); AUSPAC's AU_TAU_GST_GAP is a FRACTION, so the equation carries the visible 100* on the variable (au_pc_gst*100*AU_TAU_GST_GAP in prices.mod AU_PI_C); was missing until this row\n",
     'Check BR row au_pc_gst | alpha_GST (EXPECTED, factor 1; the bridge is on the variable)')

# ---------------------------------------------------------------------------------------------------------------- write
for k, p in FILES.items():
    p.write_text(T[k], encoding='utf-8')
print('apply_FC: rows FC1, FC2, FC3 applied under %s' % A)
for l in LOG:
    print('  edit  ' + l)
print('OWED AT LANDING (not touched): rebuild the joints (build_joint*), the fiscal / prices / consumption block runs (DF re-estimates au_pc_* with the 100* offset; res_AU_PI_C, res_fisc_taucit, res_pq_taugst, trH history move),')
print('  provenance_pin (au_alpha_tr_tauG, au_cit_ygap, au_tau_gst_y), zero_loaded_pin (au_cit_ygap, au_tau_gst_y become exactly-zero parameters), minted_loadings / lr / coverage pins, every *_report.txt,')
print('  auspac_model_object.json (export_auspac_model_object), simulation/estimation/*, the recalibration, Check H in a clone; unit_bridges_pin BACKLOG may be lowered by one.')
