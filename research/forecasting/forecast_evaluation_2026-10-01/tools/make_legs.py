#!/usr/bin/env python3
"""make_legs.py ORIGIN [RUNSET] -- the conditional run's leg file (PREREG §10): each foreign/fiscal driver set to its outturn over t+1..t+8,
CHANGE-ANCHORED: path(h) = the origin build's value at t + [record-build value(t+h) - record-build value(t)]. The origin build's value is
read from runs/<RUNSET>/T2/<ORIGIN>/paths.csv, the record build's from dd_twin/data/dbase_updated.mat (the record pilot's database).
Writes runs/cond/T2/<ORIGIN>/legs.txt in forecast_eval_origin's leg format (var,instr,v1..v8; mode level, window [1 8])."""
import csv, os, sys
import scipy.io as sio
here = os.path.dirname(os.path.abspath(__file__)); FE = os.path.dirname(here); REPO = os.path.dirname(os.path.dirname(FE))
LEGS = [('AU_WDR_L', 'AU_WDR_L'), ('AU_PCOM_L', 'res_AU_PCOM'), ('AU_YHAT_US', 'res_AU_YHAT_US'), ('AU_I_US', 'res_AU_I_US'),
        ('AU_PI_US_GAP', 'res_AU_PI_US_GAP'), ('AU_P_FUEL_USD_L', 'res_AU_P_FUEL_USD_L'), ('AU_G', 'res_AU_G'), ('AU_IG', 'res_AU_IG')]
o = sys.argv[1]; rs = sys.argv[2] if len(sys.argv) > 2 else 'exante'
k0 = int(o[:4]) * 4 + int(o[5]) - 1
P = {r['quarter']: r for r in csv.DictReader(open(os.path.join(FE, 'runs', rs, 'T2', o, 'paths.csv')))}
m = sio.loadmat(os.path.join(REPO, 'dd_twin', 'data', 'dbase_updated.mat'))
names = [str(x[0][0]) for x in m['NAMES__']]; D = m['DATA__']; init = str(m['INIT__'][0]); ki = int(init[:4]) * 4 + int(init[5]) - 1
rec = lambda v, k: float(D[k - ki, names.index(v)])
out = os.path.join(FE, 'runs', 'cond', 'T2', o); os.makedirs(out, exist_ok=True)
L = [f'# conditional legs for origin {o} (PREREG §10): path(h) = origin build at t + record build (t+h) - record build (t), h = 1..8']
for var, ins in LEGS:
    base = float(P[o][var]); p = [base + rec(var, k0 + h) - rec(var, k0) for h in range(1, 9)]
    L.append(','.join([var, ins] + ['%.15g' % x for x in p]))
open(os.path.join(out, 'legs.txt'), 'w').write('\n'.join(L) + '\n'); print(os.path.join(out, 'legs.txt'))
