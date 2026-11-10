# gdp_contrib.py <dumpdir> <arm_REG> <H list>: share-weighted contributions (pp of GDP) of each AU_YER component, shocked - no-shock
import pandas as pd, numpy as np, sys
D, a, H = sys.argv[1], sys.argv[2], [int(h) for h in sys.argv[3].split(',')]
s1 = pd.read_csv(f'{D}/{a}_s1.csv'); s0 = pd.read_csv(f'{D}/{a}_s0.csv'); hc = s1.columns[0]
C = ['AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IB_AG','AU_IH','AU_X','AU_M','AU_G','AU_IG','AU_IV_L','AU_REST_DEM','res_AU_YER','AU_C_RDEV']
print(f'{a}: contributions to %GDP, pp (sign: imports enter negative)')
print('  %-12s' % 'h', ' '.join(f'{h:>8d}' for h in H))
tot = {h: 0 for h in H}
for c in C:
    if c not in s1: continue
    sg = -1 if c == 'AU_M' else 1; row = []
    for h in H:
        i = int(np.where(s1[hc] == h)[0][0]); v = sg*100*(s1[c][i]-s0[c][i])/s0['AU_YER'][i]; tot[h] += v; row.append(v)
    print('  %-12s' % c, ' '.join(f'{v:+8.4f}' for v in row))
print('  %-12s' % 'SUM', ' '.join(f'{tot[h]:+8.4f}' for h in H))
print('  %-12s' % '%GDP', ' '.join(f'{100*np.log(s1["AU_YER"][int(np.where(s1[hc]==h)[0][0])]/s0["AU_YER"][int(np.where(s1[hc]==h)[0][0])]):+8.4f}' for h in H))
