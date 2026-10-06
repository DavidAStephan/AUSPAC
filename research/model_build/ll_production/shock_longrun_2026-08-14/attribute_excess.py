#!/usr/bin/env python3
"""Attribute the REGIME=1/2 long-run excess (vs REGIME=0) to specific endogenous states.

Reads longrun_regime{0,1,2}.mat (all-endo IRF paths to Q1200 for eps_pop_bar and
eps_tot_perm, normalised identically). For each shock:
  - top |R1 - R0| and |R2 - R0| divergences at Q1199 across all endo
  - gap-class variables that fail to close (|value| > tol at Q1199) per regime
  - convergence check: |Q1199 - Q1100| drift per regime for headline aggregates
"""
import scipy.io as sio
import numpy as np
import sys

D = {}
for r in range(3):
    D[r] = sio.loadmat(f'longrun_regime{r}.mat', simplify_cells=True)

def names(d):
    en = d['endo_names']
    if isinstance(en, str):
        # char matrix flattened? simplify_cells gives list usually
        return [en]
    return [str(x).strip() for x in en]

N0 = names(D[0]); N1 = names(D[1]); N2 = names(D[2])

for shock in ['eps_pop_bar', 'eps_tot_perm']:
    print(f'\n================ {shock} ================')
    Y = {r: D[r]['data'][shock] for r in range(3)}
    q = Y[0].shape[1] - 2  # Q1199 (0-based index 1198)
    print(f'scales: R0 {D[0]["scale"][shock]:.6g}  R1 {D[1]["scale"][shock]:.6g}  R2 {D[2]["scale"][shock]:.6g}')

    # map by NAME (R1 has different endo set: 416 vs 430)
    idx = {r: {n: i for i, n in enumerate(names(D[r]))} for r in range(3)}
    common01 = [n for n in N0 if n in idx[1]]
    common02 = [n for n in N0 if n in idx[2]]

    for other, common in [(1, common01), (2, common02)]:
        rows = []
        for n in common:
            v0 = Y[0][idx[0][n], q]
            vx = Y[other][idx[other][n], q]
            rows.append((abs(vx - v0), n, v0, vx))
        rows.sort(reverse=True)
        print(f'\n-- top 25 |R{other} - R0| at Q1199 --')
        for d_, n, v0, vx in rows[:25]:
            print(f'  {n:28s} R0={v0:+.5f}  R{other}={vx:+.5f}  diff={vx-v0:+.5f}')

    # headline drift check
    print('\n-- drift |Q1199 - Q1100| for headline vars --')
    for n in ['ln_Q', 'ln_QN', 'yhat_au', 'ln_C', 'ln_K_m', 'ln_ib_m_cyc', 'ib_m_hat',
              'ln_Leff_cyc', 'nfa_gdp', 'nfa_bar', 's_gap', 's_bar', 'i_gap', 'u_gap',
              'ln_rw_level', 'wealth_gap', 'pcom_bar']:
        line = f'  {n:14s}'
        for r in range(3):
            if n in idx[r]:
                Yr = Y[r][idx[r][n], :]
                line += f'  R{r}: Q1199={Yr[q]:+.5f} d100={Yr[q]-Yr[q-99]:+.5f}'
            else:
                line += f'  R{r}: (absent)'
        print(line)
