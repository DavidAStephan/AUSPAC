#!/usr/bin/env python3
"""t0h_make.py -- writes tools/t0h_lr.m, a copy of auspac/probes/lr_probe.m with the report path from T0F_REPORT and the R0 arm solve through t0h_strip. The tracked probe is not touched."""
import os
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.abspath(os.path.join(H, '..', '..', '..', '..', '..'))
t = open(os.path.join(R, 'auspac', 'probes', 'lr_probe.m'), encoding='utf-8').read()
a = "report  = fullfile(root, 'probes', 'lr_neutrality_report.txt');"; b = "s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));"
assert t.count(a) == 1 and t.count(b) == 1
t = t.replace(a, "report  = getenv('T0F_REPORT');").replace(b, "s1 = t0h_strip(initB, T, X1, lastB, exonB, sim0, innov0B, A(k).id);")
open(os.path.join(H, 't0h_lr.m'), 'w', encoding='utf-8').write(t); print('wrote t0h_lr.m')
