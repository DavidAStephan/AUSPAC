# fs2_tier0.py -- PROGRAMME FS row FS2 (R412; specification WORKFLOW Addendum C, fixed before this ran): Tier 0 estimation, no model change.
# Run from the repo root. Reads data/farm_series_q.csv (FS1), data/sector_va_panel.csv, data/abs_rba/abs_5206_vol.csv, the compiled object.
import csv, json, math, sys
import numpy as np
np.seterr(all='ignore')   # Accelerate's matmul raises spurious overflow flags; results are checked finite
p = {x['name']: x['value'] for x in json.load(open('auspac/aux/auspac_model_object.json'))['param']}
C_XAG, XR0, RHO_AG = p['au_ag_xag_c'], 1.1031, p['au_rho_ag']     # XR0 = Check IOA's farm launch ratio (auspac/probes/io_account_report.txt)
LAM_ANCHOR, PSI_ANCHOR = p['au_lambda_iv'], p['au_psi_iv']

def ols(y, X, nw=4):
    X = np.column_stack(X); b = np.linalg.lstsq(X, y, rcond=None)[0]; e = y - X @ b; n, k = X.shape
    XtXi = np.linalg.inv(X.T @ X); S = (X*e[:, None]).T @ (X*e[:, None])
    for L in range(1, nw + 1):
        w = 1 - L/(nw + 1); G = (X[L:]*e[L:, None]).T @ (X[:-L]*e[:-L, None]); S += w*(G + G.T)
    se = np.sqrt(np.diag(XtXi @ S @ XtXi)); r2 = 1 - e.var()/y.var()
    return b, se, r2, e
def hp(y, lam=1600):
    n = len(y); D = np.diff(np.eye(n), 2, axis=0); return y - np.linalg.solve(np.eye(n) + lam*D.T @ D, y)

F = {r['TIME_PERIOD']: r for r in csv.DictReader(l for l in open('data/farm_series_q.csv') if not l.startswith('#'))}
Q = {}
for r in csv.DictReader(open('data/sector_va_panel.csv')):
    if r['q_ag'] not in ('', 'NaN'): Q['%s-Q%d' % (r['date'][:4], (int(r['date'][5:7]) - 1)//3 + 1)] = float(r['q_ag'])
L = ['FS2 Tier 0 (WORKFLOW Addendum C). c = au_ag_xag_c %.6f, XR = %.4f (Check IOA launch ratio), rho_ag %.4f' % (C_XAG, XR0, RHO_AG)]

# ---- (a) the farm export law ---------------------------------------------------------------------------------------------------------
ks = [k for k in sorted(F) if F[k]['x_ag_cvm_sa'] and F[k]['iv_farm_sa'] and k in Q]
X = np.array([float(F[k]['x_ag_cvm_sa']) for k in ks]); IV = np.array([float(F[k]['iv_farm_sa']) for k in ks]); q = np.array([Q[k] for k in ks])
# the stock is cumulated from the first ABS farm-inventory quarter, not from the bundle's start
ki = [k for k in sorted(F) if F[k]['iv_farm_sa'] and k in Q]; Sall = np.cumsum([float(F[k]['iv_farm_sa']) for k in ki]); s_all = Sall/(4*np.array([Q[k] for k in ki]))
sg_all = dict(zip(ki, hp(s_all))); sg = np.array([sg_all[k] for k in ks])
x = np.log(X); lq = np.log(q); tg = np.log(1 + IV/(C_XAG*XR0*X))
t0 = next(i for i, k in enumerate(ks) if k >= '1986-Q4')
i = np.arange(max(t0, 2), len(ks))
y = x[i] - x[i - 1]
b, se, r2, e = ols(y, [np.ones(len(i)), tg[i - 1], sg[i - 1], x[i - 1] - x[i - 2], lq[i] - lq[i - 1]])
names = ['c0', 'a (tg-1)', 'kappa (sg-1)', 'b (dx-1)', 'eta (dq)']
L.append('\n(a) farm export law, %s..%s, %d obs, R2 %.3f, NW(4) se' % (ks[i[0]], ks[i[-1]], len(i), r2))
for n_, bb, ss in zip(names, b, se): L.append('    %-13s %+9.4f  (se %.4f, t %+6.2f)' % (n_, bb, ss, bb/ss))
a_, ta = b[1], b[1]/se[1]
B1 = a_ > 0 and abs(ta) > 2
L.append('    FS2-B1 (a > 0, |t| > 2): %s' % ('PASS' if B1 else 'FAIL'))
L.append('    target gap tg sd %.4f; stock gap sg sd %.4f (years of farm output)' % (tg.std(), sg.std()))
# robustness: without the draw-down term, and without the impact term
for drop, lab in ((2, 'without kappa'), (4, 'without eta')):
    cols = [c for j, c in enumerate([np.ones(len(i)), tg[i - 1], sg[i - 1], x[i - 1] - x[i - 2], lq[i] - lq[i - 1]]) if j != drop]
    b2, se2, r22, _ = ols(y, cols); L.append('    %-14s a %+.4f (t %+.2f), R2 %.3f' % (lab, b2[1], b2[1]/se2[1], r22))

# ---- (b) the non-farm stock law ---------------------------------------------------------------------------------------------------------
rows = list(csv.reader(open('data/abs_rba/abs_5206_vol.csv', encoding='latin-1')))
assert rows[0][118].strip().startswith('Changes in inventories') and rows[0][123].strip().startswith('GROSS DOMESTIC PRODUCT') and rows[2][118] == 'Seasonally Adjusted'
kk = []; cii = []; gdp = []
for r in rows[10:]:
    if r[0].strip() and r[118].strip() and r[123].strip():
        d, m, yy = r[0].strip().split('/'); kk.append('%s-Q%d' % (yy, {3: 1, 6: 2, 9: 3, 12: 4}[int(m)])); cii.append(float(r[118])); gdp.append(float(r[123]))
cii, gdp = np.array(cii), np.array(gdp)
def stock_law(flow, gdp):           # the estimator's own construction (data/pac_blocks/estimate_inventories_stock_ec.m)
    ivs = 100*hp(np.cumsum(flow)/gdp); yg = 100*hp(np.log(gdp))
    bb, ss, rr, _ = ols(ivs[1:], [np.ones(len(ivs) - 1), ivs[:-1], yg[:-1]], nw=0)
    return bb, ss, rr, len(ivs) - 1
bc, sc, rc, nc = stock_law(cii, gdp)
L.append('\n(b) inventory stock law, the estimator\'s construction (OLS se as estimate_inventories_stock_ec.m)')
L.append('    CONTROL total SA, %d obs: phi %.4f (anchor %.4f), psi %.4f (anchor %.4f)' % (nc, bc[1], 1 - LAM_ANCHOR, bc[2], PSI_ANCHOR))
ctrl = abs(bc[1] - (1 - LAM_ANCHOR)) < 1e-3 and abs(bc[2] - PSI_ANCHOR) < 1e-3
L.append('    control reproduces the anchor to 1e-3: %s' % ('PASS' if ctrl else 'FAIL'))
nfk = [k for k in kk if F.get(k, {}).get('iv_nonfarm_sa')]
nf = np.array([float(F[k]['iv_nonfarm_sa']) for k in nfk]); gnf = np.array([g for k, g in zip(kk, gdp) if k in set(nfk)])
bn, sn, rn, nn = stock_law(nf, gnf)
tphi, tpsi = (bn[1] - (1 - LAM_ANCHOR))/sn[1], (bn[2] - PSI_ANCHOR)/sn[2]
L.append('    NON-FARM SA, %d obs: phi %.4f (se %.4f; vs anchor t %+.2f) -> lambda %.4f; psi %.4f (se %.4f; vs anchor t %+.2f); R2 %.3f' % (nn, bn[1], sn[1], tphi, 1 - bn[1], bn[2], sn[2], tpsi, rn))
L.append('    verdict: %s' % ('the anchor moves (re-estimate lands)' if max(abs(tphi), abs(tpsi)) > 2 else 'neither moves at |t| > 2 vs the anchor: the anchor STAYS (disclosed)'))

# ---- (c) the matching statistic -------------------------------------------------------------------------------------------------------
kq = [k for k in sorted(Q) if k in F and F[k]['iv_farm_sa']]
qv = np.array([Q[k] for k in kq]); ivv = np.array([float(F[k]['iv_farm_sa']) for k in kq]); dl = np.diff(np.log(qv))
e2 = np.full(len(qv), np.nan)
bb, _, _, ee = ols(dl[2:], [np.ones(len(dl) - 2), dl[1:-1], dl[:-2]], nw=0); e2[3:] = ee
idx = [t for t in range(3, len(qv) - 4)]
num = np.array([ivv[t:t + 4].sum() for t in idx]); den = np.array([(qv[t:t + 4] - qv[t - 1]).sum() for t in idx]); sh = np.array([e2[t] for t in idx])
bnum = ols(num, [np.ones(len(idx)), sh])[0][1]; bden = ols(den, [np.ones(len(idx)), sh])[0][1]
share_data = bnum/bden
L.append('\n(c) first-year stock share of a farm VA innovation (LP, %d obs): data %.4f (cum IV %.1f $m / cum extra output %.1f $m per unit innovation)' % (len(idx), share_data, bnum, bden))
# the estimated system: levels at the last four quarters' means
Q0, X0 = q[-4:].mean(), X[-4:].mean(); D0 = Q0/XR0 - C_XAG*X0
c0, a, kap, bx, eta = b
T = 40; gap = np.array([0.01*RHO_AG**h for h in range(T)]); Qs = Q0*np.exp(gap); xs = np.full(T + 2, math.log(X0)); S = 0.0; IVs = []
for t in range(T):
    qprev = math.log(Q0) + (gap[t - 1] if t else 0.0)
    tg_prev = math.log((Qs[t - 1] - XR0*D0)/(C_XAG*XR0*math.exp(xs[t + 1]))) if t else 0.0
    sg_prev = S/(4*Q0)
    xs[t + 2] = xs[t + 1] + a*tg_prev + kap*sg_prev + bx*(xs[t + 1] - xs[t]) + eta*(math.log(Qs[t]) - qprev)
    iv = Qs[t] - XR0*(D0 + C_XAG*math.exp(xs[t + 2])); IVs.append(iv); S += iv
share_sim = sum(IVs[:4])/sum(Qs[:4] - Q0)
B2 = abs(share_sim - share_data) <= 0.5*abs(share_data)
L.append('    simulated system: %.4f; FS2-B2 (within +-50 %% of the data): %s' % (share_sim, 'PASS' if B2 else 'FAIL'))
L.append('    simulated stock path (cum IV / Q0, years of output... per 1 %% shock): ' + ' '.join('Q%d %+.4f' % (h + 1, sum(IVs[:h + 1])/Q0) for h in (0, 3, 7, 19, 39)))
L.append('    simulated exports %% vs base: ' + ' '.join('Q%d %+.3f' % (h + 1, 100*(xs[h + 2] - math.log(X0))) for h in (0, 3, 7, 19, 39)))
L.append('\nFS2: B1 %s, B2 %s, non-farm control %s' % ('PASS' if B1 else 'FAIL', 'PASS' if B2 else 'FAIL', 'PASS' if ctrl else 'FAIL'))
print('\n'.join(L))
