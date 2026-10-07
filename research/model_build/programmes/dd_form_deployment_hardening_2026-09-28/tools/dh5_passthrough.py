#!/usr/bin/env python3
"""dh5_passthrough.py -- DH5.6 (measurement only): how far do AUD fuel import prices pass into CPI food and automotive fuel, on ABS data?
Y/Y log changes, OLS with a constant, full sample and ex-2020/21; the implied CPI y/y response to an 8 % AUD fuel-price rise (the model's
eps_tot_perm moves USD oil +10 % and the AUD about -2 %) uses the CPI weights the auspac itself carries (au_cpi_w_food, au_cpi_w_en and the
fuel share of energy, 0.50 per data/DATA_DICTIONARY.md). Compared with the model's +0.275 (and +0.107 with the oil-into-food leg off)."""
import csv, math, pathlib, re, numpy as np
R = pathlib.Path(__file__).resolve().parents[3]
def ser(f, idx, extra=None):
    d = {}
    for r in csv.DictReader(open(R/'data'/f)):
        if r['INDEX'] == idx and (extra is None or all(r[k] == v for k, v in extra.items())) and r['OBS_VALUE']:
            d[r['TIME_PERIOD']] = float(r['OBS_VALUE'])
    return d
food, fuel, allg = ser('abs_6401_cpi_components.csv', '20001'), ser('abs_6401_cpi_components.csv', '40081'), ser('abs_6401_cpi_components.csv', '10001')
mpi = ser('abs_6457_mpi_fuels.csv', '6013004')
q = sorted(set(food) & set(fuel) & set(mpi))
def yy(s): return {t: math.log(s[t]) - math.log(s[u]) for t, u in zip(q[4:], q[:-4]) if t in s and u in s}
F, U, M = yy(food), yy(fuel), yy(mpi)
jm = open(R/'auspac'/'model'/'consumption_joint.mod').read(); par = lambda n: float(re.search(r'(?m)^%s = ([-0-9.e]+);' % n, jm).group(1))
wf, we = par('au_cpi_w_food'), par('au_cpi_w_en')
out = [f'dh5_passthrough | sample {q[4]}..{q[-1]} | auspac CPI weights food {wf:.4f}, energy {we:.4f} (fuel 0.50 of energy)']
res = {}
for name, Y in (('food', F), ('fuel', U)):
    for tag, keep in (('full', lambda t: True), ('ex-2020/21', lambda t: not ('2020' <= t[:4] <= '2021'))):
        ts = [t for t in sorted(set(Y) & set(M)) if keep(t)]; y = np.array([Y[t] for t in ts]); x = np.array([M[t] for t in ts])
        X = np.column_stack([x, np.ones_like(x)]); b, *_ = np.linalg.lstsq(X, y, rcond=None); e = y - X@b
        se = math.sqrt((e@e)/(len(y)-2)*np.linalg.inv(X.T@X)[0, 0]); res[(name, tag)] = b[0]
        out.append(f'  CPI {name:4s} y/y on AUD fuel import price y/y [{tag:10s}]: {b[0]:+.4f} (t {b[0]/se:+.2f}), N {len(y)}')
for tag in ('full', 'ex-2020/21'):
    imp = 100*0.08*(wf*res[('food', tag)] + we*0.5*res[('fuel', tag)])
    out.append(f'  implied CPI y/y from +8 % AUD fuel prices [{tag}]: {imp:+.3f} pp  (model +0.275; +0.107 with the oil-into-food leg off)')
p = R/'research'/'model_build'/'programmes'/'dd_form_deployment_hardening_2026-09-28'/'evidence'/'dh5'/'passthrough.txt'; p.write_text('\n'.join(out)+'\n'); print('\n'.join(out))
