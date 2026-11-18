#!/usr/bin/env python3
"""apply_XT.py --root <tree> -- programme A3, ROW XT (audit 3 findings 4 and 12, trade part; spec specs/a3/TRADE.md T2 and T4; data test
tools/a3/tr_exports_t0.m, evidence/a3/tr_exports_t0.txt).

The non-resource export target carried the reference's TOTAL-export price elasticity re-expressed on a host that is now 0.41 of exports, no
market-share term, and the only estimated object was its constant; the gap drifted 1.3 to 1.5 % a year, which biased the error-correction
speed toward zero (0.05 on the block sample, 0.016 on the full range). ECB-BASE and ECB-MC carry a linear trend in the export relation; with
it the Australian relation cointegrates at the margin (ADF -3.85 against -3.78) and the speed is 0.18 (t 5.4), stable across samples.

  exports.mod  target: + au_xnr_tau*AU_XNR_TR   (a new exogenous, the quarter count since 1995Q1 over 100; a new parameter)
  exports.m    AU_XNR_TR's history; au_xnr_gamma, au_xnr_tau and the constant by explicit OLS on the block range with one dummy per quarter
               2020Q1-2021Q4 (dyn_ols cannot take the dummies; it still writes the target, the constant then moved to the dummied fit's);
               the rule: gamma > 0 and the trend, each Newey-West(8) |t| >= 1.96, or the block STOPS.
               Row 1.7b then re-estimates the speeds on the new target, unchanged in form, except that the US-gap leg (au_x_us, the
               reference's ported 0.022 until now) is tested in the same frame under the row's own rule: |t| >= 2 ships the estimate,
               else it is IMPOSED 0, and the three speeds are fitted with the leg at its shipped value on the left.
On the projection the trend is FROZEN at its last value (auspac_baseline holds every exogenous level that is not in TRENDS): a constant, zero
in every deviation; non-resource exports grow with world demand as before. It matters for the estimates, which is the point."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from a3_gap_row import root_arg

root = root_arg('apply_XT.py')
f1 = os.path.join(root, 'auspac', 'blocks', 'exports.mod'); t1 = open(f1, encoding='utf-8').read()
f2 = os.path.join(root, 'auspac', 'blocks', 'exports.m'); t2 = open(f2, encoding='utf-8').read()
if 'AU_XNR_TR' in t1 or 'AU_XNR_TR' in t2: sys.exit('REFUSED: row XT is already applied')

def sub(t, old, new, what):
    assert t.count(old) == 1, 'ROW XT %s: anchor occurs %d times: %s' % (what, t.count(old), old[:90])
    return t.replace(old, new)

# ---------------------------------------------------------------- exports.mod
t1 = sub(t1, '\nvarexo\nAU_WDR_L\n', '\nvarexo\nAU_WDR_L\nAU_XNR_TR   // ROW XT (programme A3): the non-resource share trend, quarters since 1995Q1 over 100; FROZEN on the projection (not in auspac_baseline TRENDS)\n', 'varexo')
t1 = sub(t1, '\nau_xnr_wdr\nau_xnr_gamma\n;\n', '\nau_xnr_wdr\nau_xnr_gamma\nau_xnr_tau\n;\n', 'parameters')
t1 = sub(t1, 'au_xnr_wdr = 1; au_xnr_gamma = 0.8;\n', 'au_xnr_wdr = 1; au_xnr_gamma = 0.8; au_xnr_tau = 0;   // ROW XT: gamma and tau are ESTIMATED in exports.m (placeholders here)\n', 'assignment')
t1 = sub(t1, '  AU_X_NR_tmp = au_exp_tar_const + au_xnr_wdr*AU_WDR_L + au_xnr_gamma*AU_RER_PQ_GAP + res_AU_X_NR_O;\n',
         '  // ROW XT (programme A3): the share trend au_xnr_tau*AU_XNR_TR (ECB-BASE / ECB-MC carry a linear trend in the export relation); gamma and tau ESTIMATED\n'
         '  AU_X_NR_tmp = au_exp_tar_const + au_xnr_wdr*AU_WDR_L + au_xnr_gamma*AU_RER_PQ_GAP + au_xnr_tau*AU_XNR_TR + res_AU_X_NR_O;\n', 'target')

# ---------------------------------------------------------------- exports.m
t2 = sub(t2, "dbase.AU_X_NR_tmp = log(dbase.AU_X_NR);   % ROW IG3 (register 1.-545): the NON-RESOURCE O-target, written in logs\n",
         "dbase.AU_X_NR_tmp = log(dbase.AU_X_NR);   % ROW IG3 (register 1.-545): the NON-RESOURCE O-target, written in logs\n"
         "% ⭐ ROW XT (programme A3): the share trend's history, quarters since 1995Q1 over 100 (a fixed origin, so the constant does not move with the dbase's first date)\n"
         "xt_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); xt_k = xt_q1(1)*4 + xt_q1(2) - 1 + (0:dbase.nobs-1)';\n"
         "dbase.AU_XNR_TR = dseries((xt_k - 1995*4)/100, dbase.dates(1), 'AU_XNR_TR');\n", 'trend history')
old_g = "set_param_value('au_xnr_gamma', pval('au_gamma_x')/(1 - pval('au_w_x_res')));\n"
new_g = (
"% ⭐ ROW XT (programme A3, audit 3 finding 4): the target's price elasticity and share trend ESTIMATED, with the constant, by explicit OLS on the block\n"
"% range: log X_NR - au_xnr_wdr*AU_WDR_L = c + gamma*AU_RER_PQ_GAP + tau*AU_XNR_TR + one dummy per quarter 2020Q1-2021Q4. Newey-West(8) t.\n"
"% ⛔ gamma > 0 and the trend, each |t| >= 1.96, or the block STOPS (tools/a3/tr_exports_t0.m, rule R-T12). [superseded 2026-11-17, row XT] the\n"
"% reference's total-export elasticity re-expressed, au_gamma_x/(1 - au_w_x_res).\n"
"xt_ds = arrayfun(@(i) strtrim(char(dbase.dates(i))), (1:dbase.nobs)', 'UniformOutput', false);\n"
"xt_i1 = find(strcmp(xt_ds, strtrim(char(rangeOLS(1))))); xt_i2 = find(strcmp(xt_ds, strtrim(char(rangeOLS(end))))); assert(isscalar(xt_i1) && isscalar(xt_i2), 'exports ROW XT: the OLS range is not inside dbase');\n"
"xt_y = log(dbase.AU_X_NR.data(:)) - pval('au_xnr_wdr')*dbase.AU_WDR_L.data(:); xt_rer = dbase.AU_RER_PQ_GAP.data(:); xt_tr = dbase.AU_XNR_TR.data(:);\n"
"xt_r = (xt_i1:xt_i2)'; assert(all(isfinite(xt_y(xt_r))) && all(isfinite(xt_rer(xt_r))), 'exports ROW XT: a non-finite input inside the range');\n"
"xt_D = double(xt_k(xt_r) == (2020*4:2021*4+3)); xt_D = xt_D(:, any(xt_D, 1));   % a quarter outside the range gets no dummy\n"
"xt_X = [ones(numel(xt_r), 1), xt_rer(xt_r), xt_tr(xt_r), xt_D]; xt_b = xt_X \\ xt_y(xt_r); xt_e = xt_y(xt_r) - xt_X*xt_b;\n"
"xt_Q = inv(xt_X'*xt_X); xt_S = (xt_X.*xt_e)'*(xt_X.*xt_e);\n"
"for xt_L = 1:8, xt_G = (xt_X(xt_L+1:end, :).*xt_e(xt_L+1:end))'*(xt_X(1:end-xt_L, :).*xt_e(1:end-xt_L)); xt_S = xt_S + (1 - xt_L/9)*(xt_G + xt_G'); end\n"
"xt_se = sqrt(diag(xt_Q*xt_S*xt_Q)); xt_t = xt_b ./ xt_se;\n"
"fprintf('ROW XT non-resource target: c %+.4f, gamma %+.4f (NW t %.2f), trend %+.4f per 100 q (NW t %.2f; %.2f %% a year), %d obs, sd %.4f; the re-expressed reference elasticity was %.4f\\n', ...\n"
"    xt_b(1), xt_b(2), xt_t(2), xt_b(3), xt_t(3), 4*xt_b(3), numel(xt_r), std(xt_e), pval('au_gamma_x')/(1 - pval('au_w_x_res')));\n"
"assert(xt_b(2) > 0 && abs(xt_t(2)) >= 1.96 && abs(xt_t(3)) >= 1.96, 'exports ROW XT: the target is not identified (gamma %.4f t %.2f, trend %.4f t %.2f) -- STOP, the principal decides', xt_b(2), xt_t(2), xt_b(3), xt_t(3));\n"
"set_param_value('au_xnr_gamma', xt_b(2)); set_param_value('au_xnr_tau', xt_b(3));\n")
t2 = sub(t2, old_g, new_g, 'gamma')
old_d = ("                {{'au_exp_tar_const'}}, rangeOLS);\n"
         "\n"
         "% Perceived-law companion (standalone-only; balances the tmp/rename pair — not shipped).\n")
new_d = ("                {{'au_exp_tar_const'}}, rangeOLS);\n"
         "% ROW XT: dyn_ols fitted the constant with the slopes imposed and no dummies; the target's constant is the dummied fit's (the same regression as\n"
         "% gamma and tau), so the level moves by the difference, in the parameter and in the series dyn_ols wrote.\n"
         "xt_dc = xt_b(1) - pval('au_exp_tar_const'); dbase.AU_X_NR_O = dseries(dbase.AU_X_NR_O.data + xt_dc, dbase.dates(1), 'AU_X_NR_O'); set_param_value('au_exp_tar_const', xt_b(1));\n"
         "fprintf('ROW XT: the target constant %+.6f (the fit without the 2020-21 dummies gave %+.6f)\\n', xt_b(1), xt_b(1) - xt_dc);\n"
         "\n"
         "% Perceived-law companion (standalone-only; balances the tmp/rename pair — not shipped).\n")
t2 = sub(t2, old_d, new_d, 'constant')
old_y = "n7y = n7dx - (pprod('b2_x')*dbase.AU_YHAT_US.data(:)/100)/(1 - pval('au_w_x_res')); n7X = [[NaN; n7gap(1:end-1)], [NaN; n7dx(1:end-1)], n7do];\n"
new_y = ("n7us = (dbase.AU_YHAT_US.data(:)/100)/(1 - pval('au_w_x_res'));   % ROW XT: the US-gap leg's regressor (percent gap -> fraction, the visible /100), as the host reads it\n"
         "n7y = n7dx; n7X = [[NaN; n7gap(1:end-1)], [NaN; n7dx(1:end-1)], n7do];\n")
t2 = sub(t2, old_y, new_y, 'row 1.7b lhs')
old_b = "n7base = r3in & isfinite(n7y) & all(isfinite(n7X), 2);\n"
new_b = (old_b +
"% ⭐ ROW XT (audit 3 finding 12, trade part): the US-gap leg under this row's own rule, on the shipping sample (ex 2020Q1-2021Q4), beside the three speeds.\n"
"% |t| >= 2 ships the estimate; else IMPOSED 0. The three speeds are then fitted with the leg at its shipped value on the left. [superseded 2026-11-17,\n"
"% row XT] the reference's ported b2_x on the left.\n"
"n7k4 = n7base & isfinite(n7us) & ~n7cov; n7X4 = [n7X(n7k4, :), n7us(n7k4)]; n7b4 = n7X4 \\ n7y(n7k4); n7e4 = n7y(n7k4) - n7X4*n7b4;\n"
"n7t4 = n7b4 ./ sqrt(diag(((n7e4'*n7e4)/(sum(n7k4) - 4))*inv(n7X4'*n7X4)));\n"
"if strcmp(getenv('AUSPAC_XK'), 'ported'), n7us_ship = pprod('b2_x'); n7ustag = 'PORTED (AUSPAC_XK=ported: production b2_x)';\n"
"elseif abs(n7t4(4)) >= 2, n7us_ship = n7b4(4); n7ustag = sprintf('ESTIMATED (ROW XT, ex 2020Q1-2021Q4, %d obs: %.4f, t %.2f; ported b2_x %.4f)', sum(n7k4), n7b4(4), n7t4(4), pprod('b2_x'));\n"
"else, n7us_ship = 0; n7ustag = sprintf('IMPOSED 0 (ROW XT: estimated %+.4f, t %.2f, |t| < 2, ex 2020Q1-2021Q4, %d obs; ported b2_x %.4f)', n7b4(4), n7t4(4), sum(n7k4), pprod('b2_x')); end\n"
"set_param_value('au_x_us', n7us_ship); n7y = n7dx - n7us_ship*n7us; n7base = n7base & isfinite(n7y);\n"
"fprintf('ROW XT US-gap leg: %+.4f (t %.2f) beside ec %+.4f, L1 %+.4f, do %+.4f -> ships %+.4f\\n', n7b4(4), n7t4(4), n7b4(1), n7b4(2), n7b4(3), n7us_ship);\n")
t2 = sub(t2, old_b, new_b, 'row 1.7b US leg')
t2 = sub(t2, "fprintf(fid, '  %-24s = %+.10f   <- b2_x  on AU_YHAT_US/100 [percent gap -> fraction]\\n', 'au_x_us', pval('au_x_us'));\n",
         "fprintf(fid, '  %-24s = %+.10f   <- %s; on AU_YHAT_US/100 [percent gap -> fraction]\\n', 'au_x_us', pval('au_x_us'), n7ustag);\n", 'report au_x_us')
old_r = "for f3 = {'au_xnr_wdr','au_xnr_gamma'}, fprintf(fid, '  %-24s = %+.10f\\n', f3{1}, pval(f3{1})); end\n"
new_r = ("fprintf(fid, '  %-24s = %+.10f\\n', 'au_xnr_wdr', pval('au_xnr_wdr'));\n"
         "fprintf(fid, '\\n=== ROW XT (programme A3): ESTIMATED -- the non-resource target, OLS on the block range with one dummy per quarter 2020Q1-2021Q4, Newey-West(8) ===\\n');\n"
         "fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW XT: the competitiveness level, NW t %.2f, %d obs; the re-expressed reference value was %.4f)\\n', 'au_xnr_gamma', pval('au_xnr_gamma'), xt_t(2), numel(xt_r), pval('au_gamma_x')/(1 - pval('au_w_x_res')));\n"
         "fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW XT: the share trend per 100 quarters on AU_XNR_TR, NW t %.2f; %.2f %% a year; frozen on the projection)\\n', 'au_xnr_tau', pval('au_xnr_tau'), xt_t(3), 4*pval('au_xnr_tau'));\n"
         "fprintf(fid, '  (au_exp_tar_const, under \"estimated\" above, is the same regression''s constant.)\\n');\n")
t2 = sub(t2, old_r, new_r, 'report target')
open(f1, 'w', encoding='utf-8').write(t1); open(f2, 'w', encoding='utf-8').write(t2)
print('row XT applied in %s and %s' % (f1, f2))
