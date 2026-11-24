#!/usr/bin/env python3
"""apply_TR2.py -- BATCH TR2 (ruling R466, the principal 2026-11-22: "1,2 and 3 all together", after the trend screen across every error-correction
equation, evidence/a3/pg/ecm_trend_screen.txt; register 1.-1202). Three rows; ROW IBD (apply_IBD.py, R465) is the batch's fourth.

Where the distance between a target and its variable TRENDED over the sample, the error-correction speed was estimated on a gap that is not stationary
and is biased to zero. Each row re-estimates the speed with a deterministic trend in the target IN THE FIT ONLY (FR-BDF 2026 update eqs 52-55 and
ECB-MC carry such trends in their targets). The trend stays OUT of the law, like the constant: the joint model's equations are unchanged, and the
baseline holds each target's level where the launch leaves it (auspac_baseline: 'T' mode, 'H' mode, ROW SP.LD2a), so nothing drifts on the projection.

  ROW PMT  auspac/blocks/prices.m (1a), non-energy import prices: a linear trend and one that stops at 2011Q3 (the kink fixed where ROW IBD's is)
           speed 0.018 -> 0.157 (NW t 3.7); 0.12 to 0.18 for any kink from 2010 to 2017      AUSPAC_PMT=notrend restores the fit before the row
  ROW IGT  auspac/blocks/fiscal.m ROW IGE, public investment: a linear trend
           speed 0.072 -> 0.435 (t 5.0), momentum -0.315 -> -0.137; a kink adds nothing       AUSPAC_IGT=notrend restores
  ROW IHT  auspac/blocks/dwelling.m, the dwelling-investment host: the PAC-consistent profile with a linear trend
           speed 0.05 -> 0.15 (95 % set 0.09..0.22; 0.05 rejected, LR 8.1); own lag 0.20 kept  AUSPAC_IHT=notrend restores
  NOT BUILT: mining investment. In the block's own frame (its commodity-price and capital-stock legs, the PAC expectation) the trends are not jointly
           significant (LR 4.8 against 5.99) and the calibrated 0.03 lies inside every 95 % set (evidence/a3/tr2/tr_pac_t0_mining.txt).
Evidence: close_out_2026-11-13/evidence/a3/tr2/ (tr_ols_t0.txt, tr_pac_t0_dwelling.txt). Run once per tree; every anchor is asserted."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from a3_gap_row import root_arg

root = root_arg('apply_TR2.py')
def rd(p): return open(os.path.join(root, p), encoding='utf-8').read()
def wr(p, t): open(os.path.join(root, p), 'w', encoding='utf-8').write(t)
def sub(t, old, new, what):
    assert t.count(old) == 1, 'TR2 %s: anchor occurs %d times: %s' % (what, t.count(old), old[:90]); return t.replace(old, new)

# ---------------------------------------------------------------- ROW PMT: prices.m (1a)
f = 'auspac/blocks/prices.m'; t = rd(f)
if 'ROW PMT' in t: sys.exit('REFUSED: batch TR2 is already applied (ROW PMT in prices.m)')
t = sub(t,
"st = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, [NaN; diff(df_pcm)], df_gap, df_one], {'rho', 'alpha', 'sr', 'ecm', 'const'}, df_t);\n"
"assert(st.b(4) > 0, 'prices ROW DF (1a): the non-energy import EC is wrong-signed (%+.4f)', st.b(4));\n",
"% ⭐ ROW PMT (BATCH TR2, ruling R466, register §1.-1202; ROW IBD's form): the FIT carries two deterministic trends in the target, a linear trend and a\n"
"% trend that stops at 2011Q3 (FIXED where ROW IBD's kink is, the exchange rate's peak: non-energy import prices fell 2.6 % a year against the target\n"
"% until then and have kept pace since). The speed is 0.12 to 0.18 for any kink from 2010 to 2017 and 0.16 with the kinked trend alone\n"
"% (close_out_2026-11-13/evidence/a3/tr2/tr_ols_t0.txt). Like the constant the trends stay OUT of the law: the projection holds the target's level\n"
"% where the launch leaves it (auspac_baseline ROW SP.LD2a). AUSPAC_PMT=notrend restores the fit before the row; its EC is kept in the report (pmt_st0).\n"
"pmt_st0 = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, [NaN; diff(df_pcm)], df_gap, df_one], {'rho', 'alpha', 'sr', 'ecm', 'const'}, df_t);\n"
"if strcmp(getenv('AUSPAC_PMT'), 'notrend')\n"
"    st = pmt_st0; pmt_how = 'EC on the ported target (AUSPAC_PMT=notrend: the fit before ROW PMT, no target trend)';\n"
"    pmt_line = sprintf('    (1a) constant %+.4f (t %.2f), out of the law; residual sd %.3f %%/q', st.b(5), st.t(5), st.sd);\n"
"else\n"
"    pmt_tr = (1:numel(df_T))'; pmt_kq = find(dbase.dates == dates('2011Q3'), 1); assert(~isempty(pmt_kq), 'prices ROW PMT: 2011Q3 is not in dbase');\n"
"    st = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, [NaN; diff(df_pcm)], df_gap, df_L(pmt_tr), df_L(min(pmt_tr, pmt_kq)), df_one], ...\n"
"                {'rho', 'alpha', 'sr', 'ecm', 'trend', 'kink', 'const'}, df_t);\n"
"    pmt_how = 'EC on the ported target with a linear and a kinked target trend in the fit (ROW PMT, R466)';\n"
"    pmt_line = sprintf(['    (1a) ROW PMT: out of the law -- constant %+.4f (t %.2f), linear trend %+.5f (t %.2f), trend to 2011Q3 %+.5f (t %.2f): the target moves %+.2f %% a year ' ...\n"
"        'before 2011Q3 and %+.2f after; residual sd %.3f %%/q; the fit with no trend: EC %+.4f (t %.2f), sd %.3f'], st.b(7), st.t(7), st.b(5), st.t(5), st.b(6), st.t(6), ...\n"
"        4*(st.b(5) + st.b(6))/st.b(4), 4*st.b(5)/st.b(4), st.sd, pmt_st0.b(4), pmt_st0.t(4), pmt_st0.sd);\n"
"end\n"
"assert(st.b(4) > 0, 'prices ROW DF (1a): the non-energy import EC is wrong-signed (%+.4f)', st.b(4));\n"
"assert(st.b(4) < 0.5, 'prices ROW PMT: the non-energy import EC %.4f is implausibly fast', st.b(4));\n", 'PMT the fit')
t = sub(t, "df_est('au_pmne_ecm', st, 4, 'EC on the ported target'), ...\n", "df_est('au_pmne_ecm', st, 4, pmt_how), ...\n", 'PMT the report line')
t = sub(t, "    sprintf('    (1a) constant %+.4f (t %.2f), out of the law; residual sd %.3f %%/q', st.b(5), st.t(5), st.sd)}];\n", "    pmt_line}];\n", 'PMT the constant line')
wr(f, t)

# ---------------------------------------------------------------- ROW IGT: fiscal.m ROW IGE
f = 'auspac/blocks/fiscal.m'; t = rd(f); assert 'ROW IGT' not in t
t = sub(t,
"ige_y  = (ige_l - ige_l1) - ige_g; ige_X = [ones(numel(ige_y), 1), (ige_l1 - ige_l2) - ige_g, ige_t1 - ige_l1];\n"
"ige_k  = isfinite(ige_y) & all(isfinite(ige_X), 2); ige_b = ige_X(ige_k, :)\\ige_y(ige_k);\n"
"ige_e  = ige_y(ige_k) - ige_X(ige_k, :)*ige_b; ige_se = sqrt(diag(((ige_e'*ige_e)/(sum(ige_k) - 3))*inv(ige_X(ige_k, :)'*ige_X(ige_k, :)))); %#ok<MINV>\n",
"% ⭐ ROW IGT (BATCH TR2, ruling R466, register §1.-1202): the FIT carries a LINEAR TREND in the target. Public investment outgrew AU_QN_G_TARGET by 2.2 % a\n"
"% year over the sample (t -19 on the gap's trend), so the gap the fit above read was not stationary and its speed was biased to zero; with the trend the\n"
"% gap is stationary (Dickey-Fuller t -6.5) and a kink adds nothing (close_out_2026-11-13/evidence/a3/tr2/tr_ols_t0.txt). Like the constant the trend\n"
"% stays OUT of the law: the baseline holds the level where the launch leaves it ('H' mode). AUSPAC_IGT=notrend restores the fit before the row (ige_b0).\n"
"ige_y  = (ige_l - ige_l1) - ige_g; ige_X0 = [ones(numel(ige_y), 1), (ige_l1 - ige_l2) - ige_g, ige_t1 - ige_l1];\n"
"ige_k  = isfinite(ige_y) & all(isfinite(ige_X0), 2); ige_b0 = ige_X0(ige_k, :)\\ige_y(ige_k);\n"
"ige_trend = ~strcmp(getenv('AUSPAC_IGT'), 'notrend'); ige_X = ige_X0; if ige_trend, ige_X = [ige_X0, (1:numel(ige_y))']; end\n"
"ige_b  = ige_X(ige_k, :)\\ige_y(ige_k);\n"
"ige_e  = ige_y(ige_k) - ige_X(ige_k, :)*ige_b; ige_se = sqrt(diag(((ige_e'*ige_e)/(sum(ige_k) - size(ige_X, 2)))*inv(ige_X(ige_k, :)'*ige_X(ige_k, :)))); %#ok<MINV>\n", 'IGT the fit')
t = sub(t,
"fprintf(fid, '    roots of the law %+.4f and %+.4f (the ported pair: complex, 0.9 +- 0.2i)\\n', ige_r(1), ige_r(2));\n",
"fprintf(fid, '    roots of the law %+.4f and %+.4f (the ported pair: complex, 0.9 +- 0.2i)\\n', ige_r(1), ige_r(2));\n"
"if ige_trend\n"
"    fprintf(fid, '    ROW IGT (R466): a linear target trend in the fit, OUT of the law (t %+.2f: the target moves %+.2f %% a year); the fit with no trend: momentum %+.4f, error correction %+.4f\\n', ...\n"
"        ige_b(4)/ige_se(4), 400*ige_b(4)/ige_b(3), ige_b0(2), ige_b0(3));\n"
"else\n"
"    fprintf(fid, '    AUSPAC_IGT=notrend: the fit before ROW IGT, no target trend\\n');\n"
"end\n", 'IGT the report')
wr(f, t)

# ---------------------------------------------------------------- ROW IHT: dwelling.m
f = 'auspac/blocks/dwelling.m'; t = rd(f); assert 'ROW IHT' not in t
t = sub(t,
"set_param_value('au_ecm_pac_ih', 0.05);   % ⭐ ROW SP.L1 (R259, §1.-877): ESTIMATED, PAC-consistent profile (interval 0.020..0.080; b0_ih 0.5397 rejected, LR 236)\n",
"% ⭐ ROW IHT (BATCH TR2, ruling R466, register §1.-1202): the speed is the PAC-consistent profile's optimum WITH A LINEAR TREND IN THE TARGET in the fit\n"
"% (ECB-MC carries a trend in its residential-investment target). The target outgrew dwelling investment by 1.1 % a year over 1996-2026, so the gap the\n"
"% no-trend profile read was not stationary and its speed was biased to zero: the optimum is 0.07 (95 % set 0.03..0.11) with no trend and 0.15\n"
"% (0.09..0.22) with it; the trend's t is -4.7 and the speed before the row is rejected (LR 8.1). The same with a dummy on each quarter of 2020-21 and\n"
"% with the short-run legs held; a kink adds nothing (close_out_2026-11-13/tools/a3/tr_pac_t0.m, evidence/a3/tr2/tr_pac_t0_dwelling.txt). The trend\n"
"% stays OUT of the law: the baseline re-bases the target at the launch ('T' mode). AUSPAC_IHT=notrend restores the speed before the row.\n"
"% [superseded 2026-11-22, ROW IHT] set_param_value('au_ecm_pac_ih', 0.05): ROW SP.L1 (R259, §1.-877), the no-trend profile (interval 0.020..0.080).\n"
"iht_ec = 0.15; iht_how = 'ROW IHT, R466: the profile with a linear target trend in the fit, 95% LR set 0.09..0.22; the no-trend speed 0.05 [superseded] rejected, LR 8.1';\n"
"if strcmp(getenv('AUSPAC_IHT'), 'notrend'), iht_ec = 0.05; iht_how = 'AUSPAC_IHT=notrend, ROW SP.L1: the no-trend profile, 95% LR interval 0.020..0.080'; end\n"
"set_param_value('au_ecm_pac_ih', iht_ec);   % ⭐ ROW IHT / ROW SP.L1: ESTIMATED, PAC-consistent profile (b0_ih 0.5397 rejected, LR 236)\n", 'IHT the speed')
t = sub(t, "port_ok = abs(pval('au_ecm_pac_ih') - 0.05) < 1e-12 && abs(pval('au_ih_pac_L1') - 0.20) < 1e-12 ...\n",
           "port_ok = abs(pval('au_ecm_pac_ih') - iht_ec) < 1e-12 && abs(pval('au_ih_pac_L1') - 0.20) < 1e-12 ...\n", 'IHT port_ok')
t = sub(t, "fprintf(fid, '  %-24s = %+.10f   (95%% LR interval 0.020..0.080; production b0_ih 0.5397 rejected, LR 236)\\n', 'au_ecm_pac_ih', pval('au_ecm_pac_ih'));\n",
           "fprintf(fid, '  %-24s = %+.10f   (%s; production b0_ih 0.5397 rejected, LR 236)\\n', 'au_ecm_pac_ih', pval('au_ecm_pac_ih'), iht_how);\n", 'IHT the report')
wr(f, t)
print('BATCH TR2 applied to %s: prices.m (1a) ROW PMT, fiscal.m ROW IGT, dwelling.m ROW IHT' % root)
