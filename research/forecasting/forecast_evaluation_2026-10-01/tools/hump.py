#!/usr/bin/env python3
"""hump.py -- the unemployment launch-hump test, PREREG §11 (P3). MATLAB-free, on the saved T2 paths.
  python3 hump.py [--runset exante] [--tier T2]
Per origin: D_n = AU_N_TARGET(t) - log AU_N_MKT(t); the forecast change du_hat(h) = AU_U(t+h) - AU_U(t), h = 4, 8, and its peak over h <= 12;
the outturn du(h) = u_obs(t+h) - u_obs(t). Test 1 (Mincer-Zarnowitz) du(h) = a + b du_hat(h) + e with Newey-West (h-1 lags) s.e.:
PREDICTIVE iff b > 0 with one-sided p < 0.05. Test 2: du(8) = a + c D_n + e. Descriptive: origins with du_hat(8) >= +0.5 pp.
"""
import argparse, math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import score as S


def ols_nw(y, X, L):
    y, X = np.asarray(y, float), np.asarray(X, float); n, k = X.shape
    b = np.linalg.lstsq(X, y, rcond=None)[0]; e = y - X @ b
    XtXi = np.linalg.inv(X.T @ X); Su = X * e[:, None]; Sm = Su.T @ Su
    for l in range(1, L + 1):
        G = Su[l:].T @ Su[:-l]; Sm += (1 - l / (L + 1)) * (G + G.T)
    V = XtXi @ Sm @ XtXi * n / (n - k)
    return b, np.sqrt(np.diag(V)), n


def main():
    ap = argparse.ArgumentParser(); ap.add_argument('--runset', default='exante'); ap.add_argument('--tier', default='T2'); a = ap.parse_args()
    obs = S.load_observed(); recs = []
    for o in S.origins_all():
        P, tok = S.read_model(a.runset, a.tier, o)
        if P is None: continue
        k0 = S.qkey(o)
        dn = P[k0]['AU_N_TARGET'] - math.log(P[k0]['AU_N_MKT'])
        dh = {h: P[k0 + h]['AU_U'] - P[k0]['AU_U'] for h in range(1, 13)}
        recs.append({'o': o, 'dn': dn, 'dh4': dh[4], 'dh8': dh[8], 'peak': max(dh.values()), 'peakq': max(dh, key=dh.get),
                     'du4': obs['U'][k0 + 4] - obs['U'][k0], 'du8': obs['U'][k0 + 8] - obs['U'][k0], 'gap0': P[k0]['AU_U_GAP']})
    L = [f'# Launch-hump test (PREREG §11) — runset {a.runset}, tier {a.tier}\n',
         'PSEUDO out-of-sample, final-vintage data. Written by `tools/hump.py`; nothing typed.\n',
         '| origin | D_n | du_hat(4) | du_hat(8) | peak (q) | du(4) | du(8) |', '|---|---|---|---|---|---|---|']
    for r in recs:
        L.append(f"| {r['o']} | {r['dn']:+.4f} | {r['dh4']:+.3f} | {r['dh8']:+.3f} | {r['peak']:+.3f} (Q{r['peakq']}) | {r['du4']:+.3f} | {r['du8']:+.3f} |")
    for sname, smp in (('HEADLINE (ex-COVID)', set(S.origins_headline())), ('FULL', set(S.origins_all()))):
        R = [r for r in recs if r['o'] in smp]
        L.append(f'\n## {sname}, N = {len(R)}\n')
        if len(R) < 8: L.append('too few origins'); continue
        for h in (4, 8):
            y = [r[f'du{h}'] for r in R]; x = [r[f'dh{h}'] for r in R]
            b, se, n = ols_nw(y, np.column_stack([np.ones(len(R)), x]), h - 1)
            t = b[1] / se[1]; p1 = 1 - S.tcdf(t, n - 2)
            verdict = 'PREDICTIVE' if (b[1] > 0 and p1 < 0.05) else 'NOT PREDICTIVE'
            lo, hi = b[1] - 1.96 * se[1], b[1] + 1.96 * se[1]
            L.append(f'- **Test 1, h = {h}:** du = {b[0]:+.3f} + {b[1]:+.3f}·du_hat (NW s.e. {se[0]:.3f}, {se[1]:.3f}); one-sided p(b>0) = {p1:.4f} → '
                     f'**{verdict}**; 95 % CI of b [{lo:+.3f}, {hi:+.3f}] {"contains" if lo <= 1 <= hi else "excludes"} 1.')
        y = [r['du8'] for r in R]; x = [r['dn'] for r in R]
        b, se, n = ols_nw(y, np.column_stack([np.ones(len(R)), x]), 7); t = b[1] / se[1]; p2 = 2 * (1 - S.tcdf(abs(t), n - 2))
        L.append(f'- **Test 2:** du(8) = {b[0]:+.3f} + {b[1]:+.3f}·D_n (NW s.e. {se[1]:.3f}); two-sided p = {p2:.4f}.')
        big = [r for r in R if r['dh8'] >= 0.5]
        if big:
            L.append(f"- **Descriptive:** {len(big)} origins forecast du_hat(8) ≥ +0.5 pp: mean forecast {np.mean([r['dh8'] for r in big]):+.3f}, mean outturn {np.mean([r['du8'] for r in big]):+.3f} pp.")
        else:
            L.append('- **Descriptive:** no origin forecast du_hat(8) ≥ +0.5 pp.')
        dd = sorted(r['dh8'] for r in R)
        L.append(f'- du_hat(8) across origins: min {dd[0]:+.3f}, median {dd[len(dd)//2]:+.3f}, max {dd[-1]:+.3f}; the record launch (2026Q2) has +1.154 pp, '
                 f'above {sum(1 for d in dd if d < 1.154)} of {len(dd)} origins.')
    out = os.path.join(S.FE, 'results', a.runset); os.makedirs(out, exist_ok=True)
    open(os.path.join(out, f'HUMP_{a.tier}.md'), 'w').write('\n'.join(L) + '\n'); print('\n'.join(L))


if __name__ == '__main__':
    main()
