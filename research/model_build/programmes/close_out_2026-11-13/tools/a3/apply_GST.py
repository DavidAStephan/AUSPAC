#!/usr/bin/env python3
"""apply_GST.py --root <tree> -- programme A3, ROW GST (audit 3 finding 12, price part; spec specs/a3/PR.md "Finding 12 (price part)").

The consumption deflator law carried the GST rate gap as a LEVEL in an inflation equation at the ported loading (au_pc_gst, per pp) beside
an ESTIMATED error-correction speed: a sustained gap passed 0.86 of the tax into the price level in the long run and 5 % of it at once,
while the budget books the whole gap on nominal consumption, so the unpassed part came out of market value added for good.

  prices.mod   AU_PI_C: + au_pc_gst*100*AU_TAU_GST_GAP
                 ->     + au_gstpt_sr*100*(diff(AU_TAU_GST_GAP) - au_pc_rho*diff(AU_TAU_GST_GAP(-1)))
               and the tax gap joins the LEVEL the error correction closes on: ... - au_pc_lvl0 + au_gstpt_lr*100*AU_TAU_GST_GAP(-1)
               (AU_TAU_GST_GAP is a FRACTION, the law percent: the 100* is the visible bridge, as before.)
  prices.m     ROW DF (3a): au_gstpt_lr IMPOSED at 1 (the model's own accounting; FR-BDF's (1+tau) identity); au_gstpt_sr ESTIMATED on the RAW
               rate (data/tax_rates_q.csv gst_rate, which carries the 2000Q3 step the within-regime gap removes; form C of
               tools/a3/pr_gst_t0.m), by the rule t >= 1.96, else the identity (the long-run value) is imposed and tagged CALIBRATED; the
               (3a) regression and the fitted value read the new form, so res_AU_PI_C is the new law's residual (Check H).
au_pc_gst stays declared and ported: the earlier history copies of the law (superseded forms) read it; the joint law no longer does."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from a3_gap_row import root_arg

root = root_arg('apply_GST.py')
f1 = os.path.join(root, 'auspac', 'blocks', 'prices.mod'); t1 = open(f1, encoding='utf-8').read()
f2 = os.path.join(root, 'auspac', 'blocks', 'prices.m'); t2 = open(f2, encoding='utf-8').read()
if 'au_gstpt_sr' in t1 or 'au_gstpt_sr' in t2: sys.exit('REFUSED: row GST is already applied')

def sub(t, old, new, what):
    assert t.count(old) == 1, 'ROW GST %s: anchor occurs %d times: %s' % (what, t.count(old), old[:90])
    return t.replace(old, new)

# ---------------------------------------------------------------- prices.mod
t1 = sub(t1, '\nau_pc_gst\n', '\nau_pc_gst\nau_gstpt_sr\nau_gstpt_lr\n', 'declaration')
t1 = sub(t1, '\nau_pc_gst     = 0.05;\n',
         '\nau_pc_gst     = 0.05;\n'
         'au_gstpt_sr   = 0.417;   // ROW GST (programme A3): impact GST pass-through into the consumption deflator; ESTIMATED in prices.m ROW DF (3a) on the raw rate, this is the placeholder\n'
         'au_gstpt_lr   = 1;       // ROW GST: long-run GST pass-through, IMPOSED (the budget books the whole gap on nominal consumption; FR-BDF wp736 eq. 78)\n', 'assignment')
t1 = sub(t1, '          + au_pc_gst*100*AU_TAU_GST_GAP\n',
         '          + au_gstpt_sr*100*(diff(AU_TAU_GST_GAP) - au_pc_rho*diff(AU_TAU_GST_GAP(-1)))   // ROW GST (programme A3): the impact, quasi-differenced on the own lag; was the LEVEL of the gap at the ported au_pc_gst\n',
         'impact term')
t1 = sub(t1, '                          - AU_P_C_L(-1) - AU_P_STAR_L(-1) - au_pc_lvl0 )\n',
         '                          - AU_P_C_L(-1) - AU_P_STAR_L(-1) - au_pc_lvl0 + au_gstpt_lr*100*AU_TAU_GST_GAP(-1) )   // ROW GST: the tax is in the level the EC closes on\n',
         'EC level')

# ---------------------------------------------------------------- prices.m, ROW DF (3a)
old_ols = ("st = df_ols(df_y - df_T - pval('au_pc_gst')*100*df_gst, [df_L(df_y) - df_T, df_dq - df_T, df_pim - df_T, df_en, df_fd, df_gap, df_one], ...\n"
           "    {'rho', 'alpha', 'sm', 'en', 'food', 'ecm', 'const'}, df_t);\n")
new_ols = (
"% ⭐ ROW GST (programme A3, audit 3 finding 12): the tax gap is in the LEVEL the error correction closes on at the long-run pass-through\n"
"% au_gstpt_lr (IMPOSED 1) and its CHANGE enters at the impact pass-through au_gstpt_sr, quasi-differenced on the law's own lag. The impact is\n"
"% estimated on the RAW rate (gst_rate carries the 2000Q3 step; the within-regime gap the model reads cannot identify it), form C of\n"
"% tools/a3/pr_gst_t0.m; the own lag in its quasi-difference is this regression's, so the two are solved together (a fixed point in one number).\n"
"% [superseded 2026-11-17, row GST] the gap's LEVEL at the ported au_pc_gst as an offset.\n"
"gs_G = 100*df_gst; gs_dG = [NaN; diff(gs_G)]; gs_lr = 1; df_set('au_gstpt_lr', gs_lr);   % 100*: the gap is a FRACTION, the law percent\n"
"gs_R = 100*m2_c('gst_rate'); gs_dR = [NaN; diff(gs_R)]; gs_sr = 0; gs_nm = {'rho', 'alpha', 'sm', 'en', 'food', 'ecm', 'const'};\n"
"for gs_it = 1:50\n"
"    st = df_ols(df_y - df_T - gs_sr*gs_dG, [df_L(df_y) - df_T - gs_sr*df_L(gs_dG), df_dq - df_T, df_pim - df_T, df_en, df_fd, df_gap + gs_lr*df_L(gs_G), df_one], gs_nm, df_t);\n"
"    gs_c = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, df_pim - df_T, df_en, df_fd, df_gap, df_L(gs_R), gs_dR - st.b(1)*df_L(gs_dR), df_one], ...\n"
"        {'rho', 'alpha', 'sm', 'en', 'food', 'ecm', 'level', 'impact', 'const'}, df_t);\n"
"    if gs_c.t(8) >= 1.96, gs_new = gs_c.b(8); else, gs_new = gs_lr; end   % the rule: estimated if significant, else the identity\n"
"    if abs(gs_new - gs_sr) < 1e-12, break; end\n"
"    gs_sr = gs_new;\n"
"end\n"
"assert(gs_it < 50, 'prices ROW GST: the impact pass-through did not settle');\n"
"assert(gs_sr > 0 && gs_sr <= 1.5, 'prices ROW GST: the impact pass-through %+.4f is outside (0, 1.5]', gs_sr);\n"
"df_set('au_gstpt_sr', gs_sr);\n"
"fprintf('prices ROW GST: impact pass-through %.4f (raw-rate form: %.4f, NW t %.2f; level %.5f over ecm %.4f = long run %.3f, imposed %.0f) in %d passes\\n', ...\n"
"    gs_sr, gs_c.b(8), gs_c.t(8), gs_c.b(7), gs_c.b(6), gs_c.b(7)/gs_c.b(6), gs_lr, gs_it);\n")
t2 = sub(t2, old_ols, new_ols, '(3a) regression')
t2 = sub(t2, "       + pval('au_pc_gst')*100*df_gst + pval('au_b_ecm_pc')*df_gap + df_legs;\n",
         "       + pval('au_gstpt_sr')*(gs_dG - pval('au_pc_rho')*df_L(gs_dG)) + pval('au_b_ecm_pc')*(df_gap + pval('au_gstpt_lr')*df_L(gs_G)) + df_legs;   % ROW GST\n",
         '(3a) fitted value')
old_rep = "df_rep = [df_rep, {df_est('au_pc_rho', st, 1, 'consumption deflator, own lag'),"
new_rep = ("if gs_c.t(8) >= 1.96, gs_tag = sprintf('ESTIMATED (ROW GST, programme A3: on the raw GST rate with the 2000Q3 step, NW t %.2f; n %d)', gs_c.t(8), gs_c.n);\n"
           "else, gs_tag = sprintf('CALIBRATED (ROW GST: the raw-rate estimate %+.3f is not significant, NW t %.2f; the identity, = the long run)', gs_c.b(8), gs_c.t(8)); end\n"
           "df_rep = [df_rep, {sprintf('  %-24s = %+.16g   <- %s', 'au_gstpt_sr', pval('au_gstpt_sr'), gs_tag), ...\n"
           "    sprintf('  %-24s = %+.16g   <- IMPOSED (ROW GST: the budget books the whole gap on nominal consumption; raw-rate point %.3f)', 'au_gstpt_lr', pval('au_gstpt_lr'), gs_c.b(7)/gs_c.b(6))}];\n")
t2 = sub(t2, old_rep, new_rep + old_rep, '(3a) report')
t2 = sub(t2, "fprintf(fid, '  %-24s = %+.10f   <- production alpha_GST\\n',    'au_pc_gst',   pval('au_pc_gst'));\n",
         "fprintf(fid, '  %-24s = %+.10f   <- production alpha_GST (history copies of the superseded law only since ROW GST: the joint law reads au_gstpt_sr and au_gstpt_lr)\\n',    'au_pc_gst',   pval('au_pc_gst'));\n",
         'PQ1 report line')
open(f1, 'w', encoding='utf-8').write(t1); open(f2, 'w', encoding='utf-8').write(t2)
print('row GST applied in %s and %s' % (f1, f2))
