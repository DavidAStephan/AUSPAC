#!/usr/bin/env python3
"""WP0 (R421/R422, register §1.-1151/-1152): the market VA price target from the labour FOC on AUSPAC's own CES (supply.mod AU_QN_NM_L),
checked NUMERICALLY in double precision (no sympy/mpmath here): a central finite difference (step 1e-6 relative) for the derivative, tolerance 1e-7.
Q = G*E*[(1-a) + a*(K/(E*k0))**r]**(1/r), r = (s-1)/s. Claims: (1) MPL_E = (1-a)*G**r*(Q/E)**(1/s); (2) W/P = MPL/mu gives
log P = c0 + log W - 1/(s-1)*log[(1-a) + a*(K/(E*k0))**r], c0 = log mu - log(1-a) - log G; (3) the K/E term falls with K when s < 1."""
from math import log, exp
def Qf(E, K, G, k0, a, s):
    r = (s - 1)/s; return G*E*((1 - a) + a*(K/(E*k0))**r)**(1/r)
def tgt(W, E, K, G, k0, a, s, mu):
    r = (s - 1)/s; return log(mu) - log(1 - a) - log(G) + log(W) - 1/(s - 1)*log((1 - a) + a*(K/(E*k0))**r)
P0 = dict(a=0.35, s=0.5366, G=exp(-2.4698), k0=exp(-0.8506), E=7.3, K=5.1, mu=1.3, W=2.0)
P1 = dict(a=0.20, s=1.7, G=1.4, k0=0.6, E=3.0, K=9.0, mu=1.1, W=0.7)
ok = True
for v in (P0, P1):
    h = 1e-6*v['E']; f = lambda e: Qf(e, v['K'], v['G'], v['k0'], v['a'], v['s'])
    mpl = (f(v['E'] + h) - f(v['E'] - h))/(2*h)
    q = f(v['E']); r = (v['s'] - 1)/v['s']; claim1 = (1 - v['a'])*v['G']**r*(q/v['E'])**(1/v['s'])
    d1 = abs(mpl/claim1 - 1); d2 = abs(log(v['mu']*v['W']/claim1) - tgt(v['W'], v['E'], v['K'], v['G'], v['k0'], v['a'], v['s'], v['mu']))
    ok = ok and d1 < 1e-7 and d2 < 1e-12
    print(f'WP0 point a={v["a"]} s={v["s"]}: |MPL(fd)/claim - 1| {d1:.1e} (fd error), |log P(FOC, analytic MPL) - target| {d2:.1e}')
f = lambda K: -1/(P0['s'] - 1)*log((1 - P0['a']) + P0['a']*(K/(P0['E']*P0['k0']))**((P0['s'] - 1)/P0['s']))
print(f'WP0 sign (AUSPAC sigma 0.5366): the K/E term {f(5.1):+.6f} at K=5.1, {f(5.6):+.6f} at K=5.6 -> capital deepening {"LOWERS" if f(5.6) < f(5.1) else "RAISES"} the price target')
print('WP0: PASS' if ok else 'WP0: FAIL')
