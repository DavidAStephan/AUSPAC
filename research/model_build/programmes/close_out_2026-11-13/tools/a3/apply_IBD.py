#!/usr/bin/env python3
"""apply_IBD.py -- ROW IBD (ruling R465, the principal 2026-11-21: "Yes" to "say if you want the business-investment deflator re-estimated in
FR-BDF's form"; register 1.-1202).

FR-BDF (2026 update, eq. 55) and ECB-MC (DE_BU_OITD) carry deterministic time trends in the business-investment deflator's long-run target.
AUSPAC's target (the ported weights on the market value-added price and the import price) carries none, so the error-correction speed was
estimated on a gap that trends: 0.0119 (t 3.3), a half-life of 58 quarters, against FR-BDF's 0.131. With FR-BDF's two trends in the FIT (a
linear trend, and a trend that stops at a kink date) the speed is 0.09 to 0.19 for any kink between 2007 and 2015 (evidence/a3/pg/
defl_ib_tier0b.txt); the kink is FIXED at 2011Q3, the date that fits best on that grid (the terms-of-trade peak).

ONE FILE: auspac/blocks/prices.m, section (3b) of programme DF. The two trends are regressors that stay OUT of the law, as the constant does:
the joint model's law is unchanged, and the projection holds the target's level where the launch leaves it (auspac_baseline ROW SP.LD3a), so
no price drifts (ruling R461). Four estimated coefficients change (own lag, market VA inflation, import inflation, the speed) and the law's
history residual with them. AUSPAC_PIB=notrend restores the fit before the row.
Run once per tree; every anchor is asserted."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from a3_gap_row import root_arg

root = root_arg('apply_IBD.py')
f = os.path.join(root, 'auspac', 'blocks', 'prices.m'); t = open(f, encoding='utf-8').read()
if 'ROW IBD' in t: sys.exit('REFUSED: row IBD is already applied')
def sub(t, old, new, what):
    assert t.count(old) == 1, 'IBD %s: anchor occurs %d times: %s' % (what, t.count(old), old[:90]); return t.replace(old, new)

t = sub(t,
"st = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, df_pim - df_T, df_gap, df_one], {'rho', 'alpha', 'beta_m', 'ecm', 'const'}, df_t);\n"
"assert(st.b(4) > 0, 'prices ROW DF (3b): the business-investment EC is wrong-signed (%+.4f)', st.b(4));\n",
"% ⭐ ROW IBD (ruling R465, register §1.-1202; FR-BDF 2026 update eq. 55, ECB-MC DE_BU_OITD): the FIT carries the target's two deterministic trends, a\n"
"% linear trend and a trend that stops at 2011Q3 (FIXED: the kink that fits best on a half-yearly grid 2000 to 2019, the terms-of-trade peak; the speed is\n"
"% 0.09 to 0.19 for any kink between 2007 and 2015, close_out_2026-11-13/evidence/a3/pg/defl_ib_tier0b.txt). Like the constant they stay OUT of the law:\n"
"% the projection holds the target's level where the launch leaves it (auspac_baseline ROW SP.LD3a), so no price drifts (ruling R461).\n"
"% AUSPAC_PIB=notrend restores the fit before the row. [superseded 2026-11-21, ROW IBD] the fit with no trend: its EC is kept in the report (ibd_st0).\n"
"ibd_st0 = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, df_pim - df_T, df_gap, df_one], {'rho', 'alpha', 'beta_m', 'ecm', 'const'}, df_t);\n"
"if strcmp(getenv('AUSPAC_PIB'), 'notrend')\n"
"    st = ibd_st0; ibd_how = 'EC on the ported target (AUSPAC_PIB=notrend: the fit before ROW IBD, no target trend)';\n"
"    ibd_line = sprintf('    (3b) constant %+.4f (t %.2f), out of the law (the relative-price drift); residual sd %.3f %%/q', st.b(5), st.t(5), st.sd);\n"
"else\n"
"    ibd_tr = (1:numel(df_T))'; ibd_kq = find(dbase.dates == dates('2011Q3'), 1); assert(~isempty(ibd_kq), 'prices ROW IBD: 2011Q3 is not in dbase');\n"
"    st = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, df_pim - df_T, df_gap, df_L(ibd_tr), df_L(min(ibd_tr, ibd_kq)), df_one], ...\n"
"                {'rho', 'alpha', 'beta_m', 'ecm', 'trend', 'kink', 'const'}, df_t);\n"
"    ibd_how = 'EC on the ported target with FR-BDF''s two target trends in the fit (ROW IBD, R465)';\n"
"    ibd_line = sprintf(['    (3b) ROW IBD: out of the law -- constant %+.4f (t %.2f), linear trend %+.5f (t %.2f), trend to 2011Q3 %+.5f (t %.2f): the target moves %+.2f %% a year ' ...\n"
"        'before 2011Q3 and %+.2f after; residual sd %.3f %%/q; the fit with no trend: EC %+.4f (t %.2f), sd %.3f'], st.b(7), st.t(7), st.b(5), st.t(5), st.b(6), st.t(6), ...\n"
"        4*(st.b(5) + st.b(6))/st.b(4), 4*st.b(5)/st.b(4), st.sd, ibd_st0.b(4), ibd_st0.t(4), ibd_st0.sd);\n"
"end\n"
"assert(st.b(4) > 0, 'prices ROW DF (3b): the business-investment EC is wrong-signed (%+.4f)', st.b(4));\n"
"assert(st.b(4) < 0.5, 'prices ROW IBD: the business-investment EC %.4f is implausibly fast', st.b(4));\n", 'the fit')
t = sub(t, "df_est('au_b_ecm_pib', st, 4, 'EC on the ported target'), ...\n", "df_est('au_b_ecm_pib', st, 4, ibd_how), ...\n", 'the report line')
t = sub(t, "    sprintf('    (3b) constant %+.4f (t %.2f), out of the law (the relative-price drift); residual sd %.3f %%/q', st.b(5), st.t(5), st.sd)}];\n",
           "    ibd_line}];\n", 'the constant line')
open(f, 'w', encoding='utf-8').write(t)
print('ROW IBD applied to %s: prices.m (3b), the fit with two target trends' % root)
