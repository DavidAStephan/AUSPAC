import pandas as pd, numpy as np, sys
S = sys.argv[1]; arm = 'prod_1pct_phased_ruleoff_neerw'
P = {v: pd.read_csv(f'{S}/{v}/dump/{arm}_R0_params.csv') for v in ('rec', 'xnr0b')}
for v, p in P.items():
    c = p.columns; row = p[p[c[0]] == 'au_xnr_leff'] if 'au_xnr_leff' in set(p[c[0]]) else None
    print(v, 'au_xnr_leff =', None if row is None else row.iloc[0, 1])
LOGV = ['AU_YER', 'AU_X', 'AU_X_NR', 'AU_X_RES', 'AU_X_AG', 'AU_M', 'AU_HH_COR', 'AU_IB', 'AU_Q_M', 'AU_PQ_NM', 'AU_W', 'AU_P_C', 'AU_PQ']
LEV = ['AU_RER_PQ_GAP', 'AU_PQ_NM_CYC', 'AU_X_NR_GAP', 'AU_X_NR_O', 'AU_E_L', 'AU_S_GAP', 'AU_RW_L', 'AU_ELS_L']
H = [8, 20, 39, 80, 120, 199]
for v in ('rec', 'xnr0b'):
    s1 = pd.read_csv(f'{S}/{v}/dump/{arm}_R0_s1.csv'); s0 = pd.read_csv(f'{S}/{v}/dump/{arm}_R0_s0.csv')
    hcol = s1.columns[0]; idx = [int(np.where(s1[hcol] == h)[0][0]) for h in H if h in set(s1[hcol])]
    print(f'\n== {v}: shocked - no-shock (log vars in %, level vars x100 where fraction; raw otherwise) at h =', [int(s1[hcol][i]) for i in idx])
    for n in LOGV:
        if n in s1: print(f'  {n:14s}', ' '.join(f'{100*np.log(s1[n][i]/s0[n][i]):+8.3f}' for i in idx))
    for n in LEV:
        if n in s1: print(f'  {n:14s}', ' '.join(f'{(s1[n][i]-s0[n][i]):+8.4f}' for i in idx), ' (raw)')
s0r = pd.read_csv(f'{S}/rec/dump/{arm}_R0_s0.csv'); s0x = pd.read_csv(f'{S}/xnr0b/dump/{arm}_R0_s0.csv'); hcol = s0r.columns[0]
idx = [int(np.where(s0r[hcol] == h)[0][0]) for h in [0, 8, 20, 39, 80, 199] if h in set(s0r[hcol])]
print('\n== NO-SHOCK baselines, xnr0 vs rec, % (the uncalibrated constant / lost trend) at h = 0 8 20 39 80 199')
for n in ['AU_X_NR', 'AU_X', 'AU_M', 'AU_YER', 'AU_PQ_NM']:
    print(f'  {n:14s}', ' '.join(f'{100*np.log(s0x[n][i]/s0r[n][i]):+8.2f}' for i in idx))
print('  rec AU_X_NR share of AU_X at h=0: %.3f' % (s0r['AU_X_NR'][idx[0]]/s0r['AU_X'][idx[0]]))
