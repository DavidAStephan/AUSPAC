#!/usr/bin/env python3
"""check_c4.py -- CONTROL C4 (PREREG §9): the T2 build on real data and on post-cut-off-perturbed data must be BIT-IDENTICAL on everything the
forecast reads. python3 check_c4.py ORIGIN <real clone AUSPAC> <pert clone AUSPAC> <real run dir> <pert run dir>"""
import filecmp, glob, os, sys
import numpy as np, scipy.io as sio

o, ra, pa, rr, pr = sys.argv[1:6]
k0 = int(o[:4]) * 4 + int(o[5]) - 1
ok = True


def mat(p):
    m = sio.loadmat(p); names = [str(x[0][0]) for x in m['NAMES__']]; init = str(m['INIT__'][0])
    k = int(init[:4]) * 4 + int(init[5]) - 1
    return names, m['DATA__'], k


for f in ('dd_twin/data/dbase.mat', 'dd_twin/data/dbase_updated.mat'):
    n1, d1, k1 = mat(os.path.join(ra, f)); n2, d2, k2 = mat(os.path.join(pa, f))
    same_names = n1 == n2 and k1 == k2
    rows = k0 - k1 + 1
    a, b = d1[:rows], d2[:rows]
    eq = same_names and a.shape == b.shape and np.array_equal(a, b, equal_nan=True)
    bad = [] if eq or not same_names else [n1[j] for j in range(a.shape[1]) if not np.array_equal(a[:, j], b[:, j], equal_nan=True)]
    print(f'C4 {f}: {len(n1)} series, {rows} quarters <= {o}: {"BIT-IDENTICAL" if eq else "DIFFERS"}' + (f' ({len(bad)} series: {", ".join(bad[:12])})' if bad else '') +
          ('' if same_names else ' (series names or start differ)'))
    ok &= eq
files = ['dd_twin/model/consumption_joint.mod', 'dd_twin/parity/rebase_calibration.txt', 'dd_twin/data/supply_calib.mat'] + \
        sorted(os.path.relpath(p, ra) for p in glob.glob(os.path.join(ra, 'dd_twin/simulation/estimation/*/parameter-values.inc'))) + \
        sorted(os.path.relpath(p, ra) for p in glob.glob(os.path.join(ra, 'dd_twin/simulation/identities/parameter*.inc')))
for f in files:
    if f.endswith('rebase_calibration.txt'):   # its stamp line carries the run time
        s1 = [l for l in open(os.path.join(ra, f)) if not l.startswith('stamp=')]; s2 = [l for l in open(os.path.join(pa, f)) if not l.startswith('stamp=')]
        eq = s1 == s2
    elif f.endswith('.mat'):
        A, B = sio.loadmat(os.path.join(ra, f)), sio.loadmat(os.path.join(pa, f))
        eq = sorted(k for k in A if not k.startswith('__')) == sorted(k for k in B if not k.startswith('__')) and \
             all(np.array_equal(A[k], B[k], equal_nan=True) for k in A if not k.startswith('__'))
    else:
        eq = filecmp.cmp(os.path.join(ra, f), os.path.join(pa, f), shallow=False)
    print(f'C4 {f}: {"BIT-IDENTICAL" if eq else "DIFFERS"}'); ok &= eq
eq = filecmp.cmp(os.path.join(rr, 'paths.csv'), os.path.join(pr, 'paths.csv'), shallow=False)
print(f'C4 forecast paths.csv: {"BIT-IDENTICAL" if eq else "DIFFERS"}'); ok &= eq
print('C4:', 'PASS' if ok else 'FAIL')
