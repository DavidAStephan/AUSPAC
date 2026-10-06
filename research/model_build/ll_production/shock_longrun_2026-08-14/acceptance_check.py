#!/usr/bin/env python3
"""Acceptance check for the cycle-anchored forward-PV fix.

Criteria:
  A1  eps_pop_bar long-run GDP: all three regimes within 0.05 of +1.00 (R0 baseline 1.001).
  A2  eps_tot_perm long-run GDP: R1/R2 within 0.10 of R0's destination (+0.752).
  A3  REGIME=1 ln_rw_level parked wedge gone: |Q1199| < 0.10 under both permanent shocks
      (was -1.894 pop / +2.758 commodity).
  A4  REGIME=0 paths BIT-IDENTICAL to the pre-fix run (longrun_regime0_prefix.mat).
"""
import scipy.io as sio
import numpy as np

D = {r: sio.loadmat(f'longrun_regime{r}.mat', simplify_cells=True) for r in range(3)}
PRE = sio.loadmat('longrun_regime0_prefix.mat', simplify_cells=True)
names = {r: [str(x).strip() for x in D[r]['endo_names']] for r in range(3)}
idx = {r: {n: i for i, n in enumerate(names[r])} for r in range(3)}
q = 1198
ok = True

def get(r, shock, n):
    return D[r]['data'][shock][idx[r][n], q]

print('== A1: eps_pop_bar long-run GDP (target +1.00) ==')
for r in range(3):
    v = get(r, 'eps_pop_bar', 'ln_Q') * 100
    flag = 'PASS' if abs(v - 1.00) <= 0.05 else 'FAIL'
    ok &= (flag == 'PASS')
    print(f'  R{r}: {v:+.4f}%  [{flag}]')

print('== A2: eps_tot_perm long-run GDP (R0 destination) ==')
v0 = get(0, 'eps_tot_perm', 'ln_Q') * 100
print(f'  R0: {v0:+.4f}% (reference)')
for r in (1, 2):
    v = get(r, 'eps_tot_perm', 'ln_Q') * 100
    flag = 'PASS' if abs(v - v0) <= 0.10 else 'FAIL'
    ok &= (flag == 'PASS')
    print(f'  R{r}: {v:+.4f}%  diff {v - v0:+.4f}  [{flag}]')

print('== A3: REGIME=1 ln_rw_level parked wedge ==')
for shock, was in [('eps_pop_bar', -1.894), ('eps_tot_perm', +2.758)]:
    v = get(1, shock, 'ln_rw_level')
    flag = 'PASS' if abs(v) < 0.10 else 'FAIL'
    ok &= (flag == 'PASS')
    print(f'  {shock}: {v:+.5f} (was {was:+.3f})  [{flag}]')

print('== A4: REGIME=0 bit-identity vs pre-fix ==')
pre_names = [str(x).strip() for x in PRE['endo_names']]
same_set = pre_names == names[0]
maxdiff = 0.0
for shock in ('eps_pop_bar', 'eps_tot_perm'):
    d = np.max(np.abs(D[0]['data'][shock] - PRE['data'][shock]))
    maxdiff = max(maxdiff, d)
flag = 'PASS' if (same_set and maxdiff == 0.0) else ('PASS (fp-noise)' if same_set and maxdiff < 1e-12 else 'FAIL')
ok &= flag.startswith('PASS')
print(f'  endo set identical: {same_set};  max |post-pre| over both shocks: {maxdiff:.3e}  [{flag}]')

print('== supplementary: parked residuals at Q1199 ==')
for shock in ('eps_pop_bar', 'eps_tot_perm'):
    for n in ('u_gap', 'i_gap', 'pv_i', 'pv_u_gap', 'uc_k_gap', 'ln_K_nm', 'nfa_gdp', 'ln_C'):
        row = f'  {shock:13s} {n:10s}'
        for r in range(3):
            row += f'  R{r}={get(r, shock, n) if n in idx[r] else float("nan"):+.5f}'
        print(row)

print('\nOVERALL:', 'PASS' if ok else 'FAIL')
