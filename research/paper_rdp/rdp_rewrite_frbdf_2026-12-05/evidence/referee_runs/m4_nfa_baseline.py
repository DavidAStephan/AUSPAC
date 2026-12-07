#!/usr/bin/env python3
"""m4_nfa_baseline.py -- referee run M4 (2026-12-07, no MATLAB): AU_NFA_GDP on the R0 no-shock baseline (auspac/probes/baseline_paths.csv).
Law (consumption_joint.mod:2846): NFA_t = NFA_{t-1} - theta*NFA_{t-1} + [TB_EFF - INC_OUT_GAP + reval + res]_t, theta = au_theta_nfa.
The file carries AU_NFA_GDP but not the flows, so the split is: dilution = -theta*NFA_{t-1}; flows (lumped) = dNFA + theta*NFA_{t-1}."""
import csv, sys, subprocess, re, math
repo = '/Users/davidstephan/Documents/AUSPAC'
out = subprocess.run(['python3', repo + '/auspac/aux/model_facts.py', 'au_theta_nfa'], capture_output=True, text=True).stdout
theta = float(re.search(r'=\s*([0-9.eE+-]+)', out).group(1))
rows = list(csv.reader(l for l in open(repo + '/auspac/probes/baseline_paths.csv') if not l.startswith('#')))
h = rows[0]; d = [r[0] for r in rows[1:]]; x = [float(r[h.index('AU_NFA_GDP')]) for r in rows[1:]]
hdr = open(repo + '/auspac/probes/baseline_paths.csv').readline().strip()
last = re.search(r'last history quarter (\d{4}Q\d)', hdr).group(1); i0 = d.index(last)
print(hdr); print(f'au_theta_nfa = {theta} (model_facts); last history quarter {last} (row {i0}); projection quarters {len(d)-1-i0}')
print(f'NFA/GDP (per cent of GDP; the unit of AU_NFA_GDP): launch {last} {x[i0]:+.4f}')
print(f"{'Q':>5} {'date':>7} {'NFA':>10} {'dNFA':>9} {'dNFA/NFA(-1) %':>15} {'dilution':>9} {'flows':>9} | cumulative from launch: {'dNFA':>9} {'dilution':>10} {'flows':>9}")
cd = cf = 0.0; tab = {}
for k in range(1, len(d) - i0):
    t = i0 + k; dn = x[t] - x[t-1]; dil = -theta * x[t-1]; fl = dn - dil; cd += dil; cf += fl; tab[k] = (x[t], dn, dil, fl, cd, cf)
    if k in (1, 2, 3, 4, 8, 12, 16, 20, 40, 60, 80, 100, 120, 160, 200):
        print(f'{k:>5} {d[t]:>7} {x[t]:>+10.4f} {dn:>+9.4f} {100*dn/x[t-1]:>+15.3f} {dil:>+9.4f} {fl:>+9.4f} | {x[t]-x[i0]:>+33.4f} {cd:>+10.4f} {cf:>+9.4f}')
def rate(a, b):   # average quarterly geometric rate of change of the stock between projection quarters a and b
    xa = x[i0 + a]; xb = x[i0 + b]
    return 100 * ((xb / xa) ** (1.0 / (b - a)) - 1) if xa * xb > 0 else float('nan')
n = len(d) - 1 - i0
print('\naverage quarterly rate of change of the stock (geometric, per cent a quarter; negative = the stock shrinks toward zero):')
for a, b in ((0, 4), (0, 20), (0, 40), (40, 80), (80, 120), (120, 160), (160, n), (0, n)):
    print(f'  Q{a}-Q{b}: {rate(a, b):+.3f}   (dilution alone would give {-100*theta:+.3f})')
print('\nflows as a share of the dilution term (flows/|dilution|), by window (sum over the window):')
for a, b in ((1, 4), (1, 20), (21, 40), (41, 80), (81, 120), (121, 160), (161, n), (1, n)):
    sd = sum(tab[k][2] for k in range(a, b + 1)); sf = sum(tab[k][3] for k in range(a, b + 1))
    print(f'  Q{a}-Q{b}: dNFA {sd+sf:+.4f} = dilution {sd:+.4f} + flows {sf:+.4f}  (flows/dilution {sf/sd:+.3f})')
