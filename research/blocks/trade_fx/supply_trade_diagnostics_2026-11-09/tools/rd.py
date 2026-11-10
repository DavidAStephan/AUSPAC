# rd.py <dumpdir> <arm_REG> <H list> <vars...> : shocked - no-shock; log-diff in % for positive level series (prefix L:), raw diff otherwise
import pandas as pd, numpy as np, sys
D, a, H, V = sys.argv[1], sys.argv[2], [int(h) for h in sys.argv[3].split(',')], sys.argv[4:]
s1 = pd.read_csv(f'{D}/{a}_s1.csv'); s0 = pd.read_csv(f'{D}/{a}_s0.csv'); hc = s1.columns[0]
idx = [int(np.where(s1[hc] == h)[0][0]) for h in H]
print(f'{a}: h =', H)
for v in V:
    lg = v.startswith('L:'); n = v[2:] if lg else v
    if n not in s1: print(f'  {n:18s} ABSENT'); continue
    d = 100*np.log(s1[n]/s0[n]) if lg else s1[n]-s0[n]
    print(f'  {("%"+n) if lg else n:18s}', ' '.join(f'{d[i]:+9.4f}' for i in idx))
