#!/usr/bin/env python3
"""t0g_estimate.py -- the government deflator's AU_PIBAR leg estimated on data only: AU_PI_G = non-market VA deflator (data, SP.H2b), AU_PI_W_NMK = public WPI (data from 1997Q4, SP.DN5). Newey-West t-stats, against 0 (the target) and against the model's own weight 0.46."""
import csv, math, os
import numpy as np
H = os.path.dirname(os.path.abspath(__file__)); EV = os.path.join(H, '..', 'evidence')
R = list(csv.DictReader(open(os.path.join(EV, 'g_history.csv'))))
yq = np.array([int(r['year']) + (int(r['sub']) - 1)/4 for r in R]); f = lambda n: np.array([float(r[n]) for r in R])
pg, pw, B, pc = f('AU_PI_G'), f('AU_PI_W_NMK'), f('AU_PIBAR'), f('AU_PI_AU')
print('quarters', len(R), yq[0], yq[-1], '| AU_PI_G exactly zero at', [float(y) for y, v in zip(yq, pg) if v == 0][:12], '| std PIBAR all %.4f, 1997Q4+ %.4f' % (B.std(), B[yq >= 1997.75].std()))
print('PIBAR by period:', ' '.join('%d-%d %.3f' % (a, b, B[(yq >= a) & (yq < b)].mean()) for a, b in ((1993, 1998), (1998, 2003), (2003, 2008), (2008, 2013), (2013, 2018), (2018, 2022), (2022, 2027))))
def nw(X, y, L):
    b = np.linalg.lstsq(X, y, rcond=None)[0]; e = y - X@b; XX = np.linalg.inv(X.T@X); u = X*e[:, None]; S = u.T@u
    for l in range(1, L + 1):
        G = u[l:].T@u[:-l]; S += (1 - l/(L + 1))*(G + G.T)
    return b, np.sqrt(np.diag(XX@S@XX)), 1 - (e@e)/((y - y.mean())@(y - y.mean())), e
def run(name, mask, extra=(), y=None, w=None, b0=None, L=4):
    y = pg if y is None else y; w = pw if w is None else w; b0 = B if b0 is None else b0
    Z = [w, b0, np.ones_like(y)] + list(extra); m = mask & np.all(np.isfinite(np.column_stack(Z + [y])), axis=1)
    b, s, r2, e = nw(np.column_stack([z[m] for z in Z]), y[m], L)
    print('%-44s n %3d  a_w %6.3f (t %5.2f)  b_PIBAR %6.2f (t0 %5.2f, t@0.46 %5.2f)  c %6.2f  R2 %.3f' % (name, m.sum(), b[0], b[0]/s[0], b[1], b[1]/s[1], (b[1] - .46)/s[1], b[2], r2))
    return b, s
lag = lambda x: np.r_[np.nan, x[:-1]]; ok = yq >= 1997.75; cov = (yq >= 2020) & (yq < 2022); tr = (yq - yq.mean())/10
print('\nA. the exploratory sample, for the record: everything finite, padding included')
run('1993-2026 incl. padded quarters + lag', np.ones_like(yq, bool), [lag(pg)])
print('\nB. data only, 1997Q4+')
run('base', ok); run('base ex-2020-21', ok & ~cov); run('+ lag y', ok, [lag(pg)]); run('+ lag y ex-2020-21', ok & ~cov, [lag(pg)]); run('+ linear trend', ok, [tr]); run('+ trend ex-2020-21', ok & ~cov, [tr]); run('+ lagged CPI inflation (what PIBAR filters)', ok, [lag(pc)])
run('from 2000', yq >= 2000); run('from 2003', yq >= 2003); run('to 2019', ok & (yq < 2020)); run('from 2010', yq >= 2010)
print('\nC. year-ended (4-quarter sums), Newey-West 8, data only')
ye = lambda x: np.r_[[np.nan]*3, np.convolve(x, np.ones(4), 'valid')]
run('year-ended', yq >= 1998.5, y=ye(pg), w=ye(pw), b0=ye(B), L=8); run('year-ended ex-2020-22', (yq >= 1998.5) & ~((yq >= 2020) & (yq < 2023)), y=ye(pg), w=ye(pw), b0=ye(B), L=8); run('year-ended + trend', yq >= 1998.5, [tr], y=ye(pg), w=ye(pw), b0=ye(B), L=8)
print('\nD. the two laws with no free parameter, the one the row would change: a 0.54, weight 0.46 on AU_PIBAR or on the target 0.625')
for n, m in (('1997Q4+', ok), ('ex-2020-21', ok & ~cov), ('from 2003', yq >= 2003)):
    e1 = pg[m] - .54*pw[m] - .46*B[m]; e2 = pg[m] - .54*pw[m] - .46*.625
    d = e1**2 - e2**2; dm = d.mean(); u = d - dm; S = u@u
    for l in range(1, 5): S += 2*(1 - l/5)*(u[l:]@u[:-l])
    print('  %-12s n %3d  RMSE belief %.4f  target %.4f  mean err %+.4f %+.4f  Diebold-Mariano t %+.2f (positive = target fits better)' % (n, m.sum(), math.sqrt((e1**2).mean()), math.sqrt((e2**2).mean()), e1.mean(), e2.mean(), dm/math.sqrt(S/m.sum()**2)))
