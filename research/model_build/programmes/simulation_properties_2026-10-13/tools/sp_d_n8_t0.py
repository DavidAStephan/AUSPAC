#!/usr/bin/env python3
"""sp_d_n8_t0.py -- batch SP.D row N8 (R349, register 1.-1038) TIER 0: the AU_PCOM_GAP history against the live identity.
MATLAB-free, read-only. Usage: sp_d_n8_t0.py <repo>. Prints to stdout (the caller tees into evidence/sp_d_t0/).

 C0  the record's AU_PCOM_GAP is mining.m:381-389 exactly: g(t) = rho*g(t-1) + AU_DPCOM(t-1), rho = 1 - au_lambda_pcom, g(i0) = 0, then demeaned.
 T1  the history convention: AU_PCOM_BAR == AU_PCOM_L and AU_DPCOM == diff(AU_PCOM_L) on the whole panel (build_dbase.m:1032-1033).
 T2  candidates: (I) the live identity AU_PCOM_L - AU_PCOM_BAR (joint :2311-2312) applied to the data = 0;
                 (B) the block's OWN belief law (mining.mod:255-256) applied to the data under the same convention, i.e. WITH its
                     - res_AU_PCOM_BAR term, which on history is diff(AU_PCOM_BAR) = diff(AU_PCOM_L): g = rho g(-1) + DPCOM(-1) - dBAR.
     Reported: sd, range, launch value, and the h-weighted term the PAC host reads, h_pac_mining_var_AU_PCOM_GAP_lag_1 * g(t-1).
"""
import sys, json, numpy as np, pandas as pd, scipy.io as sio

repo = sys.argv[1] if len(sys.argv) > 1 else '.'
d = sio.loadmat(repo + '/auspac/data/dbase_updated.mat')
names = [str(x[0]) for x in d['NAMES__'].ravel()]
D = d['DATA__']
dates = pd.period_range(str(d['INIT__'][0]), periods=D.shape[0], freq='Q')
S = lambda v: D[:, names.index(v)].astype(float)
mo = json.load(open(repo + '/auspac/aux/auspac_model_object.json'))
P = {r['name']: float(r['value']) for r in mo['param']}
print('model object: mod_sha1 %s generated %s' % (mo['stamp']['mod_sha1'], mo['stamp']['generated']))
lam = P['au_lambda_pcom']; rho = 1 - lam; h = P['h_pac_mining_var_AU_PCOM_GAP_lag_1']
print('au_lambda_pcom %.4f -> rho %.4f; h_pac_mining_var_AU_PCOM_GAP_lag_1 %+.6f (h on PCOM_BAR %+.6f, DPCOM %+.6f)' % (
    lam, rho, h, P['h_pac_mining_var_AU_PCOM_BAR_lag_1'], P['h_pac_mining_var_AU_DPCOM_lag_1']))
G, L, BAR, DP = S('AU_PCOM_GAP'), S('AU_PCOM_L'), S('AU_PCOM_BAR'), S('AU_DPCOM')
T = len(dates)

# ---- C0
g = np.full(T, np.nan); i0 = np.where(np.isfinite(DP))[0][0]; g[i0] = 0.0
for t in range(i0 + 1, T):
    g[t] = rho * g[t - 1] + DP[t - 1] if np.isfinite(DP[t - 1]) else g[t - 1]
g = g - np.nanmean(g)
e = np.nanmax(np.abs(g - G))
print('\nC0 record AU_PCOM_GAP = mining.m:381-389 law: max|diff| %.2e over %d q -> %s' % (e, np.isfinite(G).sum(), 'PASS' if e < 1e-12 else 'STOP'))

# ---- T1
dL = np.r_[np.nan, np.diff(L)]
print('T1 history convention: max|BAR - L| %.2e; max|DPCOM - dL| %.2e  (R292 class: on history the TOTAL change sits in BOTH DPCOM and dBAR)' % (
    np.nanmax(np.abs(BAR - L)), np.nanmax(np.abs(DP - dL))))

# ---- T2
gi = L - BAR
dB = np.r_[np.nan, np.diff(BAR)]
gb = np.full(T, np.nan); gb[i0] = 0.0
for t in range(i0 + 1, T):
    gb[t] = rho * gb[t - 1] + DP[t - 1] - dB[t]
st = lambda x: (np.nanstd(x), np.nanmin(x), np.nanmax(x), x[-1])
print('\nT2 candidate histories (launch %s):' % dates[-1])
for lab, x in (('record (AR on DPCOM, demeaned)', G), ('I  identity L - BAR', gi), ('B  belief law incl. -res_AU_PCOM_BAR', gb)):
    s = st(x)
    hx = h * np.r_[np.nan, x[:-1]]
    print('  %-38s sd %.4f  min %+.4f  max %+.4f  launch %+.4f | h*g(-1): sd %.5f, launch-quarter term h*g(launch) %+.5f' % (lab, *s, np.nanstd(hx), h * x[-1]))
m = np.isfinite(G) & np.isfinite(gb)
print('  corr(record, B) %.3f' % np.corrcoef(G[m], gb[m])[0, 1])
# the record against the commodity cycle it is meant to carry
lvl = L - pd.Series(L).rolling(9, center=True, min_periods=5).mean().values
mm = np.isfinite(lvl) & np.isfinite(G)
print('  corr(record, L minus its centred 9q mean) %.3f; corr(record, L - mean L) %.3f' % (np.corrcoef(G[mm], lvl[mm])[0, 1],
      np.corrcoef(G[np.isfinite(G)], (L - np.nanmean(L))[np.isfinite(G)])[0, 1]))
# what the record's AR history is, algebraically: g = sum_k rho^k dL(t-1-k) = a geometric distributed lag of the level's own changes
print('  ⇒ the record is a rho-weighted distributed lag of the level changes: the LEVEL relative to an exponentially-weighted past, '
      'i.e. a transitory gap the convention (BAR = L) says is zero.')
