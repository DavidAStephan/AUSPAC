#!/usr/bin/env python3
"""sp_d4_p1.py -- SP.D4 bar P1: the model object's consumption EC is 0.12 and its h-vector + growth-neutrality term equal the SP.D2 grid's
values at EC 0.12 (L1 at the record) to 1e-9. Usage: sp_d4_p1.py <auspac_model_object.json>. Prints 'P1: PASS|FAIL'."""
import sys, json, pathlib, scipy.io as sio, numpy as np
o = {p['name']: p['value'] for p in json.load(open(sys.argv[1]))['param']}
H = sio.loadmat(str(pathlib.Path(__file__).resolve().parent.parent / 'evidence' / 'sp_d' / 'sp_d_pacnls_H.mat'))
EC = H['EC'].ravel(); hn = [str(x[0]) if hasattr(x, '__len__') else str(x) for x in H['hn'].ravel()]
ie = int(np.argmin(abs(EC - 0.12))); assert abs(EC[ie] - 0.12) < 1e-9
grid = H['H'][:, ie, 1]
d = max(abs(o[n] - g) for n, g in zip(hn, grid)); ec = o['au_ecm_pac_consumption']
print('P1 EC %.6f (want 0.12) | max|h - h_grid(0.12)| %.3e over %d params' % (ec, d, len(hn)))
print('P1: %s' % ('PASS' if abs(ec - 0.12) < 1e-12 and d < 1e-9 else 'FAIL'))
