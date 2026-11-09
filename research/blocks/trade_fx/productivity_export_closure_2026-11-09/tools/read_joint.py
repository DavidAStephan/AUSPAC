# read_joint.py <evidence/joint> -- the three variants' R0 LR rows at Q(T)=200, side by side, per arm; and the wall FAIL count per arm.
import sys, re, os
d = sys.argv[1]; V = ['REC', 'XA', 'XB', 'XC']
R = {}
for v in V:
    f = os.path.join(d, f'lr_report_{v}.txt')
    if not os.path.exists(f): continue
    for ln in open(f):
        if not ln.startswith('  LRROW'): continue
        c = [x.strip() for x in ln.split('|')]
        R[(v, c[2], c[4])] = (c[10], c[11])
    print(v, [l.strip()[:110] for l in open(f) if 'LR NEUTRALITY PROBE' in l][-1:])
VARS = ['AU_YER', 'AU_HH_COR', 'AU_IB', 'AU_IH', 'AU_G', 'AU_X', 'AU_M', 'AU_K', 'AU_N', 'AU_Y_GAP', 'AU_U_GAP', 'real_wage', 'RER', 'AU_PQ', 'AU_NFA_GDP', 'AU_PI_AU']
for arm in ['eps_eff_bar', 'eps_wdr_perm', 'eps_eff_wdr']:
    print(f'\n== {arm}  Q(200)      ' + '  '.join(f'{v:>14s}' for v in V))
    for n in VARS:
        row = [R.get((v, arm, n)) for v in V]
        if any(row): print(f'  {n:12s}       ' + '  '.join(f'{(r[0] + (" F" if r and "FAIL" in r[1] else "  ")) if r else "":>14s}' for r in row))
    print('  wall FAILs        ' + '  '.join(f'{sum(1 for k, r in R.items() if k[0] == v and k[1] == arm and "FAIL" in r[1]):>14d}' for v in V))
