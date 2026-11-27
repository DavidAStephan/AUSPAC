#!/usr/bin/env python3
"""uf_legs.py <sw_solve report> G1 C1 P1 W1 G2 C2 P2 W2 -- PROGRAMME SW stage S11, ROW UF: each R0 leg interpolated to a zero unemployment gap at
the last printed quarter (stages/S10.md §6's two-point method; the steady state is linear in the leg). Arms: public spending <- au_ga_theta,
private demand <- au_pd_theta, commodity <- au_pcib_theta, world demand <- au_wd_theta. The supply arms (FEER) and the temporary controls are
printed for reading. A read."""
import re, sys
rep = sys.argv[1]; v1 = [float(x) for x in sys.argv[2:6]]; v2 = [float(x) for x in sys.argv[6:10]]
txt = open(rep, encoding='utf-8').read()
var = {}
for vb in re.split(r'\n######## VARIANT ', txt)[1:]:
    vlab = vb.split(' (')[0].strip(); var[vlab] = {}
    for ab in re.split(r'\n== ', vb)[1:]:
        arm = re.match(r'\[[^\]]*\] (\S+)', ab).group(1); rows = {}
        for ln in ab.splitlines()[1:]:
            p = ln.split()
            if len(p) > 4 and p[0].startswith(('AU_', 'SUM')):
                key = p[0] if p[0] != 'SUM' else 'SUM ' + p[1]
                nums = [float(x) for x in p if re.match(r'^[+-][0-9.]+$', x)]
                rows[key] = nums
        var[vlab][arm] = rows
assert set(var) >= {'legs', 'legs perturbed'}, 'variants found: %s' % list(var)
legs = [('perm:res_AU_G=0.0021861', 0, 'au_ga_theta'), ('perm:res_AU_HH_OCOR=0.01', 2, 'au_pd_theta'),
        ('eps_tot_perm', 1, 'au_pcib_theta'), ('perm:AU_WDR_L=0.01', 3, 'au_wd_theta')]
print('| arm | leg | u gap Q-last, legs / perturbed | policy rate Q-last | S_BAR Q-last | leg -> calibrated | S_BAR at zero u gap (interpolated) |')
print('|---|---|---|---|---|---|---|')
out = {}
for arm, k, nm in legs:
    a, b = var['legs'][arm], var['legs perturbed'][arm]
    u1, u2 = a['AU_U_GAP'][-1], b['AU_U_GAP'][-1]; s1, s2 = a['AU_S_BAR'][-1], b['AU_S_BAR'][-1]; i1 = a['AU_I_GAP'][-1]
    w = -u1 / (u2 - u1); th = v1[k] + w * (v2[k] - v1[k]); sb = s1 + w * (s2 - s1); out[nm] = th
    print('| %s | %s | %+.5f / %+.5f | %+.5f | %+.4f / %+.4f | %.6g -> %.6g | %+.4f |' % (arm, nm, u1, u2, i1, s1, s2, v1[k], th, sb))
for arm in ('perm:AU_EFF_L=0.01', 'perm:AU_UBAR=-1', 'eps_c', 'eps_i'):
    if arm not in var['legs']: continue
    a = var['legs'][arm]
    print('| %s | (FEER / none) | %+.5f | %+.5f | %+.4f | | |' % (arm, a['AU_U_GAP'][-1], a['AU_I_GAP'][-1], a['AU_S_BAR'][-1]))
print('CALIBRATED: ' + ' '.join('%s=%.6g' % kv for kv in out.items()))
if 'integral' in var:   # the closure-gap test (stages/S10.md §6): the integral's own long-run level against this closure's balanced one
    print('\n| arm | real rate Q-last, integral (u gap) | this closure balanced (interpolated) | gap |')
    print('|---|---|---|---|')
    for arm, k, nm in legs:
        if arm not in var['integral']: continue
        a, b, c = var['legs'][arm], var['legs perturbed'][arm], var['integral'][arm]
        u1, u2 = a['AU_U_GAP'][-1], b['AU_U_GAP'][-1]; w = -u1 / (u2 - u1)
        q1 = a['AU_S_BAR'][-1] + a['AU_S_GAP'][-1]; q2 = b['AU_S_BAR'][-1] + b['AU_S_GAP'][-1]; qb = q1 + w * (q2 - q1)
        qi = c['AU_S_BAR'][-1] + c['AU_S_GAP'][-1]
        print('| %s | %+.4f (%+.5f) | %+.4f | %+.4f |' % (arm, qi, c['AU_U_GAP'][-1], qb, qb - qi))
