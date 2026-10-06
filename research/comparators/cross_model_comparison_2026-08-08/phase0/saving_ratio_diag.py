#!/usr/bin/env python3
"""F7 diagnostic: does s_H_gap (au_pac.mod:3356) plausibly reproduce measured ABS
household saving-ratio movements, and is there a units seam?

Read-only w.r.t. the model. Data: repo ABS files only
(data/abs_rba/abs_5206_household_income.xlsx SA block, abs_5206_ipd.xlsx).
Weights hardcoded here FROM model_facts (compiled model, 2026-08-08):
w_sav_L=0.896  w_sav_T=0.154  w_sav_P=0.132  c_share_sav=0.826.

Run: python3 research/comparators/cross_model_comparison_2026-08-08/phase0/saving_ratio_diag.py
"""
import numpy as np, openpyxl, datetime, os

ROOT = '/Users/davidstephan/Documents/AUSPAC'
W_L, W_T, W_P, CS = 0.896, 0.154, 0.132, 0.826   # from model_facts (au_pac.mod:4017-4020)

def load_xlsx(path, sids):
    wb = openpyxl.load_workbook(path, read_only=True)
    ws = wb['Data1']
    rows = list(ws.iter_rows(values_only=True))
    ids = rows[9]
    cols = {}
    for s in sids:
        c = [i for i, x in enumerate(ids) if x == s]
        assert c, f'{s} not in {path}'
        cols[s] = c[0]
    out = {s: {} for s in sids}
    for r in rows[10:]:
        d = r[0]
        if not isinstance(d, datetime.datetime):
            continue
        q = d.year * 4 + (d.month - 1) // 3
        for s in sids:
            v = r[cols[s]]
            if isinstance(v, (int, float)):
                out[s][q] = float(v)
    return out

def hp(y, lam=1600.0):
    n = len(y)
    I = np.eye(n)
    D = np.diff(I, 2, axis=0)
    tr = np.linalg.solve(I + lam * D.T @ D, y)
    return y - tr

hh = load_xlsx(os.path.join(ROOT, 'data/abs_rba/abs_5206_household_income.xlsx'),
               ['A2302915V', 'A2302914T', 'A2302924W', 'A2302916W', 'A2302939L',
                'A2304037L', 'A2302837X', 'A2302940W'])
ipd = load_xlsx(os.path.join(ROOT, 'data/abs_rba/abs_5206_ipd.xlsx'), ['A2303940R'])

keys = sorted(set.intersection(*[set(v) for v in hh.values()], set(ipd['A2303940R'])))
# restrict to the model estimation era (panel starts 1993Q2)
keys = [k for k in keys if k >= 1993 * 4 + 1]
g = lambda s, src=hh: np.array([src[s][k] for k in keys])
lab = g('A2302915V') + g('A2302914T')      # compensation + GMI, SA nominal
tr, pr = g('A2302924W'), g('A2302916W')    # transfers, property receivable
gdi, cn = g('A2302939L'), g('A2304037L')   # gross disposable income, nominal HFCE
netsav, cofc = g('A2302837X'), g('A2302940W')
pc = np.array([ipd['A2303940R'][k] for k in keys]) / 100.0

qstr = lambda k: f'{k // 4}Q{k % 4 + 1}'
print(f'n={len(keys)}  {qstr(keys[0])}..{qstr(keys[-1])}')

# ---- measured saving ratios (fraction units) ----
s_gross = 1.0 - cn / gdi                        # estimator concept (1 - C/GDI)
s_net = netsav / (gdi - cofc)                   # ABS published HSR concept
print(f'mean gross saving ratio 1-C/GDI : {s_gross.mean():.4f}  (model c_share_sav={CS} -> implied {1-CS:.3f})')
print(f'mean ABS net HSR (netsav/NDI)   : {s_net.mean():.4f}')

# ---- share drift check (are the calibrated weights still the sample means?) ----
print(f'sample-mean shares of GDI: wL={np.mean(lab/gdi):.3f} wT={np.mean(tr/gdi):.3f} '
      f'wP={np.mean(pr/gdi):.3f} cs={np.mean(cn/gdi):.3f}  sum(w)={np.mean((lab+tr+pr)/gdi):.3f}')

# ---- HP log-gaps of real quantities (model gaps are fraction-class log-devs) ----
lg = lambda x: hp(np.log(x / pc))
l_g, t_g, p_g, c_g, yd_g = lg(lab), lg(tr), lg(pr), lg(cn), lg(gdi)

# model-form static reconstruction of s_H_gap (weights as wired at au_pac.mod:3356)
s_model = W_L * l_g + W_T * t_g + W_P * p_g - CS * c_g
# exact linearization of the saving RATIO: d(S/YD) = cs*(yd_hat - c_hat)
s_exact = CS * (yd_g - c_g)
# exact linearization of the saving LEVEL scaled by SS GDI: dS/YD = yd_hat - cs*c_hat
s_level = yd_g - CS * c_g
# measured ratio gaps
sg_gross, sg_net = hp(s_gross), hp(s_net)

def stats(name, x, ref):
    b = np.polyfit(x, ref, 1)[0]
    print(f'{name:34s} corr={np.corrcoef(x, ref)[0,1]:+.3f}  slope(ref~x)={b:+.3f}  '
          f'std(x)={100*x.std():.2f}pp  std(ref)={100*ref.std():.2f}pp')

print('\n--- vs measured GROSS ratio gap (HP, fraction) ---')
stats('s_model (mod:3356 weights)', s_model, sg_gross)
stats('s_exact cs*(yd-c)', s_exact, sg_gross)
stats('s_level yd - cs*c', s_level, sg_gross)
stats('income proxy Sum(w*legs) vs yd_g', W_L * l_g + W_T * t_g + W_P * p_g, yd_g)
print('\n--- vs measured ABS NET HSR gap (HP, fraction) ---')
stats('s_model (mod:3356 weights)', s_model, sg_net)
stats('s_exact cs*(yd-c)', s_exact, sg_net)

# biggest historical episodes: COVID spike
i = int(np.argmax(sg_gross))
print(f'\npeak measured gross-ratio gap: {qstr(keys[i])}  +{100*sg_gross[i]:.1f}pp; '
      f's_model there = {100*s_model[i]:.1f} (fraction*100)')
