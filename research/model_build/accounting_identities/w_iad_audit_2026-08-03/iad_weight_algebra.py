#!/usr/bin/env python3
"""IAD weight algebra — reproducible arithmetic for IAD_AUDIT.md D1 / Tier 1a.

model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca  (values via dynare/aux/model_facts.py)
Source recipe: wp1044 = references/FR-BDF-update.pdf, Eq (106)/(107) level index, Eq (109)
log-difference => growth weights kappa_j = mu_j*D_j / sum_k mu_k*D_k (self-normalising, sum=1).

Run: python3 research/model_build/accounting_identities/w_iad_audit_2026-08-03/iad_weight_algebra.py

NOTE (2026-08-04): an earlier version of this file carried a "gamma legs are 100x too small"
section. That is REFUTED and removed -- au_pac.mod:4551-4556 puts ln_*-levels and dln_* deviations
in the FRACTION class (corroborated by CURRENT_IRF_PINS.txt's "fraction-class printed x100"), so
ln_m_ne_eq is unit-consistent and gamma_m_ne = -0.40 IS an elasticity of 0.40. See IAD_AUDIT.md
sections -1 and 1.6. Do not re-chase.
"""

# ---- compiled model values (python3 dynare/aux/model_facts.py <name>) -------------------------
w = {'c': 0.55, 'gc': 0.20, 'gi': 0.04, 'ib': 0.13, 'ih': 0.06, 'x': 0.25}
w_m, w_m_ne, w_m_e = 0.23, 0.95, 0.05
w_ib_m, w_ib_nm, omega_m_imp = 0.21, 0.79, 0.174

# ---- wp1044 contents. Eq (106) non-energy, Eq (107) energy -----------------------------------
MU_NE = {'c': 0.193, 'gc': 0.106, 'gi': 0.205, 'ib': 0.276, 'ih': 0.161, 'x': 0.337}
MU_E  = {'c': 0.027, 'gc': 0.008, 'gi': 0.009, 'ib': 0.007, 'ih': 0.001, 'x': 0.014}

# ---- as compiled in au_pac.mod:1822-1832 + :3316/:3320 ---------------------------------------
IMPL_NE = {'c': 0.193, 'gc': 0.106, 'gi': 0.0, 'ib': 0.276, 'ih': 0.161, 'x': 0.337}
IMPL_E  = {'c': 0.027, 'gc': 0.009, 'gi': 0.0, 'ib': 0.007, 'ih': 0.001, 'x': 0.014}
# NB IMPL_E['gc'] = 0.009 is wp1044's IG column, not CG's 0.008 -- the twins took opposite
# government columns for the same model variable dln_g (IAD_AUDIT.md section 2.2).


def kappa(mu, mu_ib_m, include_gi):
    """wp1044 linearisation with the mining split (IAD_AUDIT.md 1.5, review item 5).

    mu_ib_nm = (mu_ib - w_ib_m*mu_ib_m)/(1 - w_ib_m) preserves the total exactly:
      mu_ib_nm*w_ib*w_ib_nm + mu_ib_m*w_ib*w_ib_m == mu_ib*w_ib
    Returns (shares, PARAMETER values, N, mu_ib_nm). The .mod parameters differ from the shares on
    the two ib legs because the equation already carries w_ib_nm / w_ib_m inside the term.
    """
    mu_ib_nm = (mu['ib'] - w_ib_m * mu_ib_m) / (1.0 - w_ib_m)
    num = {'c':   mu['c'] * w['c'],
           'gc':  mu['gc'] * w['gc'],
           'ib':  mu_ib_nm * w['ib'] * w_ib_nm,
           'ibm': mu_ib_m * w['ib'] * w_ib_m,
           'ih':  mu['ih'] * w['ih'],
           'x':   mu['x'] * w['x']}
    if include_gi:
        num['gi'] = mu['gi'] * w['gi']
    N = sum(num.values())
    sh = {k: v / N for k, v in num.items()}
    par = dict(sh)
    par['ib'] = sh['ib'] / w_ib_nm
    par['ibm'] = sh['ibm'] / w_ib_m
    return sh, par, N, mu_ib_nm


def uniform_shock(v_ne, v_e, ibm_ne, ibm_e):
    """Elasticity of dln_m to a uniform +1% in every demand component INCLUDING dln_ib_m."""
    def blk(v, ibm):
        return (v['c'] + v['ib'] * (1 - w_ib_m) + v['ih'] + v['gc'] + v.get('gi', 0.0)
                + v['x'] + ibm * w_ib_m)
    a, b = blk(v_ne, ibm_ne), blk(v_e, ibm_e)
    return a, b, w_m_ne * a + w_m_e * b


def leak(par_ne, par_e, leg):
    """Coefficient inside w_m*dln_m -- pp of GDP per 1% of the leg's own volume (:3309 -> :3472)."""
    return w_m * (w_m_ne * par_ne.get(leg, 0.0) + w_m_e * par_e.get(leg, 0.0))


print("=" * 78)
print("STATUS QUO (au_pac.mod as compiled)")
a, b, agg = uniform_shock(IMPL_NE, IMPL_E, omega_m_imp, 0.0)
print(f"  uniform-shock elasticity: non-energy {a:.6f}  energy {b:.6f}  aggregate {agg:.6f}")
print(f"  -> non-energy over-responds {100*(a-1):+.2f}%; energy under-responds {1/b:.1f}x")
print(f"  -> the AGGREGATE is within {100*abs(agg-1):.2f}% of unit-elastic: two errors cancelling.")
print(f"     Fixing non-energy ALONE gives {w_m_ne*1.0 + w_m_e*b:.6f} -- a DEGRADATION.")

print()
print("=" * 78)
print("TIER 1a -- wp1044 linearisation, model's own w_j, NO new data, gi leg NOT yet added")
sh_ne, par_ne, N_ne, mu_ib_nm_ne = kappa(MU_NE, omega_m_imp, include_gi=False)
sh_e,  par_e,  N_e,  _           = kappa(MU_E,  0.0,         include_gi=False)
print(f"  N_iad_ne = {N_ne:.10f}   mu_ib_nm = {mu_ib_nm_ne:.7f}")
print(f"  N_iad_e  = {N_e:.10f}")
print(f"  {'leg':5s} {'status quo':>11s} {'T1a param':>11s} {'T1a/sq':>8s}")
for k in ['c', 'ib', 'ibm', 'ih', 'gc', 'x']:
    sq = omega_m_imp if k == 'ibm' else IMPL_NE[k]
    print(f"  {k:5s} {sq:11.6f} {par_ne[k]:11.6f} {par_ne[k]/sq:8.3f}")
print(f"  recombined uniform-shock elasticity: "
      f"{uniform_shock(par_ne, par_e, par_ne['ibm'], par_e['ibm'])[2]:.9f}")

print()
print("  leakage inside w_m*dln_m (pp of GDP per 1% of the leg's own volume):")
print(f"  {'leg':5s} {'status quo':>11s} {'T1a':>11s} {'ratio':>7s}")
for k in ['c', 'ib', 'ibm', 'ih', 'gc', 'x']:
    sq = w_m * (w_m_ne * (omega_m_imp if k == 'ibm' else IMPL_NE[k])
                + w_m_e * (0.0 if k == 'ibm' else IMPL_E[k]))
    t1 = leak(par_ne, par_e, k)
    print(f"  {k:5s} {sq:11.6f} {t1:11.6f} {t1/sq:7.3f}")

print()
print("=" * 78)
print("THE DISTORTION FACTOR IS mu-FREE  (why D1 needs no omega_pc and no AU I-O)")
print("  implemented_j / correct_j = mu_j / (mu_j*w_j/N) = N / w_j")
for k in ['c', 'gc', 'gi', 'ib', 'ih', 'x']:
    print(f"    {k:3s}  N/w_j = {N_ne/w[k]:8.3f}")

print()
print("=" * 78)
print("TIER 1a' -- adding the dln_ig leg (wp1044 IG = 0.205; SEQUENCE SEPARATELY)")
sh2, par2, N2, _ = kappa(MU_NE, omega_m_imp, include_gi=True)
sh2e, par2e, N2e, _ = kappa(MU_E, 0.0, include_gi=True)
print(f"  N_iad_ne = {N2:.10f}  (was {N_ne:.10f})")
for k in ['c', 'ib', 'ibm', 'ih', 'gc', 'gi', 'x']:
    print(f"    w_iad_ne_{k:4s} = {par2[k]:.6f}    w_iad_e_{k:4s} = {par2e[k]:.6f}")
print(f"  recombined uniform-shock elasticity: "
      f"{uniform_shock(par2, par2e, par2['ibm'], par2e['ibm'])[2]:.9f}")
