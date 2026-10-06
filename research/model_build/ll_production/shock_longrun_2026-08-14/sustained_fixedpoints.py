#!/usr/bin/env python3
"""Held-permanently fixed points for the NAIRU and inflation-target experiments, R0 and R1.

Consumes nairu_pibar_regime{0,1}.mat (unit-impulse all-endo IRFs, T=1200) and builds, by
superposition (the model is linear at order 1):

  A. NAIRU held at -1pp forever: eps_ustar sequence -1, -0.03, -0.03, ...
     (u_star_gap = 0.97*lag + eps  =>  u_star_gap == -1 for all t, exactly).
  B. Inflation target REALIZED path held at +0.25 %/q forever: eps_pibar_au sequence solved
     from the lower-triangular Toeplitz system L @ eps = 0.25*ones, where L is pibar_au's own
     unit-impulse response. This is the exact "target is 1pp(ann) higher forever" experiment
     despite pibar_au's omega_pibar=0.3 error-correction toward lagged actual inflation.

Reported at Q1199 (fixed point): the mapping u_level = -1 + u_meas_rep for A (u_meas_rep is the
deviation from the MOVING trend, which absorbs the NAIRU), and the Fisher decomposition for B.
"""
import scipy.io as sio
import numpy as np
from scipy.linalg import solve_triangular, toeplitz

def sustained(irf_matrix, eps):
    """Response of every endo row to shock sequence eps (length T) via FFT convolution."""
    T = irf_matrix.shape[1]
    out = np.zeros_like(irf_matrix)
    n = 1
    while n < 2 * T:
        n *= 2
    E = np.fft.rfft(eps, n)
    for i in range(irf_matrix.shape[0]):
        out[i] = np.fft.irfft(np.fft.rfft(irf_matrix[i], n) * E, n)[:T]
    return out

for r in (0, 1):
    d = sio.loadmat(f'nairu_pibar_regime{r}.mat', simplify_cells=True)
    names = [str(x).strip() for x in d['endo_names']]
    ix = {n: i for i, n in enumerate(names)}
    T = int(d['T'])
    q = T - 2  # Q1199

    print(f'================ REGIME={r} ================')

    # --- A: NAIRU held at -1pp ---
    IRF = d['data']['eps_ustar']
    rho = IRF[ix['u_star_gap'], 1] / IRF[ix['u_star_gap'], 0]
    eps = np.full(T, -(1 - rho)); eps[0] = -1.0
    S = sustained(IRF, eps)
    ug = S[ix['u_star_gap'], q]
    um = S[ix['u_meas_rep'], q]
    print(f'A. NAIRU held at -1pp forever   (u_star_gap @Q1199 = {ug:+.5f}, rho_ustar={rho:.3f})')
    print(f'   measured-u deviation from MOVING trend (u_meas_rep): {um:+.4f} pp')
    print(f'   => actual unemployment LEVEL vs baseline: {-1 + um:+.4f} pp   (theory: -1.00)')
    for n, lab, sc in [('ln_Q', 'GDP %', 100), ('ln_C', 'C %', 100), ('pi_c', 'CPI infl %/q', 1),
                       ('pi_au', 'infl pi_au %/q', 1), ('i_au', 'cash pp(ann)', 4),
                       ('i_gap', 'i_gap %/q', 1), ('ln_rw_level', 'real wage lvl', 1)]:
        if n in ix:
            v = S[ix[n], q]
            dr_ = v - S[ix[n], q - 40]
            print(f'   {lab:16s} @Q1199 {sc*v:+.4f}   (40q drift {sc*dr_:+.5f})')

    # --- B: pibar_au REALIZED path held at +0.25 %/q ---
    IRF = d['data']['eps_pibar_au']
    h = IRF[ix['pibar_au'], :]
    L = toeplitz(h, np.zeros(T))
    eps = solve_triangular(L, np.full(T, 0.25), lower=True)
    S = sustained(IRF, eps)
    pb = S[ix['pibar_au'], q]
    print(f'B. Inflation target held: REALIZED pibar_au == +0.25 %/q forever (check @Q1199: {pb:+.5f})')
    pic = S[ix['pi_c'], q]
    print(f'   CPI inflation @Q1199: {pic:+.4f} %/q  => attainment pi_c/pibar = {pic/pb:.4f}  (1.0 = inflation rises 1:1 with target)')
    for n, lab, sc in [('pi_au', 'infl pi_au %/q', 1), ('piQ', 'VA infl %/q', 1),
                       ('i_au', 'cash pp(ann)', 4), ('ibar', 'neutral ibar pp(ann)', 4),
                       ('ln_Q', 'GDP %', 100), ('ln_C', 'C %', 100),
                       ('u_meas_rep', 'u_meas pp', 1), ('s_gap', 's_gap', 100)]:
        if n in ix:
            v = S[ix[n], q]
            dr_ = v - S[ix[n], q - 40]
            print(f'   {lab:20s} @Q1199 {sc*v:+.4f}   (40q drift {sc*dr_:+.5f})')
    real = 4 * S[ix['i_au'], q] - 4 * pic
    print(f'   => REAL cash rate change (annualised): {real:+.3f} pp   (theory under long-run Fisher: 0.00)')
    print()
