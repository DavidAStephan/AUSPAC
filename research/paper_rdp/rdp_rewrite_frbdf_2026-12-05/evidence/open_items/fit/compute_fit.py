#!/usr/bin/env python3
"""Fit statistics of the paper's behavioural equations from auspac/probes/contrib_history.csv (no MATLAB).
dy = diff(log(X)) for every equation (the left-hand side in consumption_joint.mod); res = res_<X> (inverted residual).
Each statistic is taken over the estimation sample; quarters of 2020-21 are blanked where the estimation excluded them,
and DW / autocorrelations use only pairs of consecutive quarters that are both present."""
import os, sys, numpy as np, pandas as pd
from scipy.stats import chi2
REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), *['..']*6))
H = os.path.join(REPO, 'auspac', 'probes', 'contrib_history.csv')
d = pd.read_csv(H, skiprows=1).set_index('date')
cov = {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'}
FIRST = '1997Q3'  # first quarter with an inverted residual in the history file
# (equation, estimation sample as stated in tables/gen_est_*.tex, exclude 2020-21 in estimation?, printed resid sd or None)
SPECS = [('AU_PQ_NM','1996Q2-2026Q2 (history starts 1997Q3)',False,0.0039),('AU_L_MKT','1996Q2-2026Q2',False,0.0155),
 ('AU_HH_COR','1996Q2-2026Q2',False,0.0164),('AU_IB_NM','1996Q2-2026Q2',False,0.0500),('AU_IB_M','1996Q2-2026Q2',False,0.0770),
 ('AU_IH','1996Q2-2026Q2',False,0.0406),('AU_W','1995Q1-2026Q2 ex 2020-21 (118 obs)',True,None),
 ('AU_X_NR','1995Q1-2026Q2 ex 2020-21 (117 obs)',True,None),('AU_X_AG','1995Q1-2026Q2 (126 obs)',False,None),
 ('AU_X_RES','1995Q1-2026Q2 (126 obs)',False,None),('AU_M','1995Q1-2026Q2 (124 obs)',False,None)]
def stats(x, dy):
    ok = ~np.isnan(x) & ~np.isnan(dy)
    r = np.where(ok, x, np.nan); n = ok.sum()
    sd = np.nanstd(r, ddof=1)
    rm = r - np.nanmean(r)
    dyc = np.where(ok, dy - np.nanmean(dy[ok]), np.nan)
    r2 = 1 - np.nansum(rm**2) / np.nansum(dyc**2)
    pair = ok[1:] & ok[:-1]
    dw = np.sum((r[1:][pair] - r[:-1][pair])**2) / np.nansum(r**2) if False else np.sum((r[1:][pair]-r[:-1][pair])**2) / np.sum(r[ok]**2)
    ss = np.sum(rm[ok]**2); Q = 0.0; rho = []
    for k in range(1, 5):
        p = ok[k:] & ok[:-k]
        rk = np.sum(rm[k:][p]*rm[:-k][p]) / ss; rho.append(rk); Q += rk**2/(n-k)
    Q *= n*(n+2)
    return n, sd, r2, dw, chi2.sf(Q, 4), rho
rows = []
for eq, samp, excl, printed in SPECS:
    lg = np.log(d[eq]); dy = lg.diff()
    res = d['res_'+eq].copy()
    mask = (res.index >= FIRST)
    out = {}
    for tag, ex in (('est', excl), ('all', False), ('ex2020_21', True)):
        m = mask & (~res.index.isin(cov) if ex else True)
        x = np.where(m, res.values, np.nan); y = np.where(m, dy.values, np.nan)
        out[tag] = stats(x, y)
    rows.append((eq, samp, out, printed))
hdr = ['equation','sample','T','resid_sd','R2','DW','LB4_p','printed_sd_in_table','how_dy_was_defined','alt_all_quarters_T/sd/R2/DW/LB4p','alt_ex2020_21_T/sd/R2/DW/LB4p']
f = lambda t: '%d/%.4f/%.3f/%.2f/%.3f' % (t[0], t[1], t[2], t[3], t[4])
with open(os.path.join(os.path.dirname(__file__), 'fit_stats.tsv'), 'w') as fh:
    fh.write('\t'.join(hdr)+'\n')
    for eq, samp, o, pr in rows:
        t = o['est']
        fh.write('\t'.join([eq, samp, str(t[0]), '%.5f'%t[1], '%.3f'%t[2], '%.2f'%t[3], '%.3f'%t[4], '' if pr is None else '%.4f'%pr,
          'dy = diff(log(%s)); R2 = 1 - SS(res)/SS(dy) about means; res = res_%s from contrib_history.csv; residual includes any add-factor in the inversion'%(eq,eq), f(o['all']), f(o['ex2020_21'])])+'\n')
print(open(os.path.join(os.path.dirname(__file__), 'fit_stats.tsv')).read())
