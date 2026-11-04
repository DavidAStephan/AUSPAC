#!/usr/bin/env python3
"""w3e_cancel_check.py -- W3e diagnosis (register §1.-1129), two checks of the cancellation reading of w3e_legs.py:
(A) SYNTHETIC: g(t) = a*r1^(t-96) + b*r2^(t-96) with the two dominant legs' measured Q96 values and rates (income PV +1.659e-05 at 0.97385,
    potential income -1.875e-05 at 0.98706), scored by the gate's own statistic: if two single-mode legs, each inside the bar, reproduce a
    rho1 near 1, the wall's FAIL is the statistic reading a sum of opposite-signed modes, not a slow root.
(B) LATE RATE: the target's own growth gap decay rate past the gate's windows on the same T* = 320 solve (Q205->Q255->Q280; the gate stops its
    windows at T* - 40 = 280 to keep clear of the terminal), and each leg's.  Token 'W3E CANCEL: DONE'."""
import csv, pathlib, numpy as np
E = pathlib.Path(__file__).resolve().parents[1]/'evidence'
dev = {r[0]: np.array([float(x) for x in r[1:]]) for r in list(csv.reader(open(E/'w3e_dev.csv')))[1:]}
par = {r[0]: float(r[1]) for r in csv.reader(open(E/'w3e_params.csv'))}
W = [96, 146, 196]; END = 205
def stat(g, W=W, END=END):
    e = [np.max(np.abs(g[w - 1:END])) for w in W]; return e, [(e[1]/e[0])**(1/50), (e[2]/e[1])**(1/50)]
t = np.arange(1, 321)
for nm, a, r1, b, r2 in [('measured legs', 1.659e-05, 0.97385, -1.875e-05, 0.98706), ('one leg alone (potential income)', 0.0, 0.97385, -1.875e-05, 0.98706),
                         ('same legs, SAME sign', 1.659e-05, 0.97385, 1.875e-05, 0.98706)]:
    g = a*r1**(t - 96) + b*r2**(t - 96); e, r = stat(g); am = 96 + int(np.argmax(np.abs(g[95:END])))
    print(f'(A) {nm:34} E(M) {e[0]:.3e} E(L1) {e[1]:.3e} E(L2) {e[2]:.3e} rho1 {r[0]:.5f} rho2 {r[1]:.5f} argmax Q{am} -> {"PASS" if max(r) <= 0.99288 else "FAIL"} at 0.99288')
L = lambda x: np.concatenate([[0.0], x[:-1]]); gr = lambda x: np.concatenate([[x[0]], np.diff(x)])
legs = {'TARGET': dev['AU_HH_TARGET'], 'income PV': dev['AU_PV_YH'], 'potential income (OCOR_L)': dev['AU_HH_OCOR_L'], 'wealth x c_w': par['au_c_w']*L(dev['AU_WEALTH_GAP']),
        'i-gap leg': par['au_c_tw_i_live']*dev['AU_I_GAP'], 'tax leg': par['au_c_pvtax']*dev['AU_TAU_PAYG_GAP']}
print('\n(B) growth-gap decay per quarter on later windows of the same solve (|g| at the window start, rate = (|g(b)|/|g(a)|)^(1/(b-a)))')
for k, v in legs.items():
    g = np.abs(gr(v)); rr = [(g[b-1]/g[a-1])**(1/(b-a)) for a, b in [(96, 146), (146, 196), (196, 246), (246, 280)]]
    print(f'    {k:28} |g| Q96 {g[95]:.3e} Q146 {g[145]:.3e} Q196 {g[195]:.3e} Q246 {g[245]:.3e} Q280 {g[279]:.3e} | rate 96-146 {rr[0]:.5f} 146-196 {rr[1]:.5f} 196-246 {rr[2]:.5f} 246-280 {rr[3]:.5f}')
e, r = stat(gr(legs['TARGET']), W=[196, 230, 264], END=280)
print(f'\n(B) the gate statistic itself on windows moved 100 q later (Q196/Q230/Q264 to Q280, step 34 q): rho1 {(e[1]/e[0])**(50/34/50):.5f} rho2 {(e[2]/e[1])**(1/34):.5f}')
print('\nW3E CANCEL: DONE')
