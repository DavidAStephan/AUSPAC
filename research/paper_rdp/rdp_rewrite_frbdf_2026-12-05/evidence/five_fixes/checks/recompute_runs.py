#!/usr/bin/env python3
"""recompute_runs.py -- independent recomputation of the numbers the paper prints from the five-fixes runs A and B (2026-12-08 verification).

A: from runs/ffa_u_launch_paths.csv alone, with the u-gap identity consumption_joint.mod:3491
   AU_U_GAP = 100*(1-AU_UBAR_EFF/100)*(1-exp(AU_N_LEVEL-au_phi_lfp*AU_LFP_GAP)) + res_AU_U_GAP, au_phi_lfp = 0.5 (model_facts),
   and the launch residuals of the H_GAP and LFP_GAP laws printed in runs/ffa_u_launch_report.txt section 2:
   identity-residual history, the exact split of the first-quarter change, and the counterfactual cells.
   The split of employment uses arithmetic shares (the report uses log weights), so the third decimal can differ; the total cannot.
B: from runs/logs/record_f6c35d675e6f_R200_M100_R0MCE_all.csv and runs/logs/DEV_FFB_J4_MCE_20261208_122842_v1.csv (dev_panel, R0 T=200, MCE T=100):
   the headline J4 cells and the sign-change count; the MCE null control against the record.
Run from the repo root.
"""
import csv
import math
import os

R = 'research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/five_fixes/runs'
rows = list(csv.DictReader(open(os.path.join(R, 'ffa_u_launch_paths.csv'))))
g = lambda run, q, v: float(next(r for r in rows if r['run'] == run and r['date'] == q)[v])
PHI = 0.5
print('== RUN A')
for r in rows:
    if r['run'] == 'default' and r['date'] <= '2026Q3':
        ub, ug, nl, lfp = (float(r[k]) for k in ('AU_UBAR_EFF', 'AU_U_GAP', 'AU_N_LEVEL', 'AU_LFP_GAP'))
        print(f"  {r['date']}  U {float(r['AU_U']):.4f}  identity residual {ug - 100*(1-ub/100)*(1-math.exp(nl-PHI*lfp)):+.4f}")
q0, q1 = '2026Q2', '2026Q3'
A = 100 * (1 - g('default', q0, 'AU_UBAR_EFF') / 100)
x = lambda q: g('default', q, 'AU_N_LEVEL') - PHI * g('default', q, 'AU_LFP_GAP')
res0 = g('default', q0, 'AU_U_GAP') - A * (1 - math.exp(x(q0)))
k = -A * (math.exp(x(q1)) - math.exp(x(q0))) / (x(q1) - x(q0))
dNL = g('default', q1, 'AU_N_LEVEL') - g('default', q0, 'AU_N_LEVEL')
dLFP = g('default', q1, 'AU_LFP_GAP') - g('default', q0, 'AU_LFP_GAP')
N0 = g('default', q0, 'AU_N')
shares = sum((g('default', q1, v) - g('default', q0, v)) / N0 for v in ('AU_N_MKT', 'AU_N_M', 'AU_N_NMK', 'AU_N_AG'))
s = math.log(g('default', q1, 'AU_N') / N0) / shares
wM = g('default', q0, 'AU_N_MKT') / N0
dH = g('default', q1, 'AU_H_GAP') - g('default', q0, 'AU_H_GAP')
HRES, LRES = 0.00333494, 0.000903331          # launch residuals, ffa_u_launch_report.txt section 2
parts = {
    'identity residual dropped': -res0,
    'hours-per-worker residual dropped': k * wM * HRES * s,
    'hours-per-worker own law': k * wM * (-(dH + HRES)) * s,
    'participation residual dropped': k * (-PHI) * (-LRES),
    'participation own law': k * (-PHI) * (dLFP + LRES),
}
parts['employment (market hours and other industries) less trend'] = k * dNL - k * wM * (-dH) * s
for kname, v in parts.items():
    print(f'  {kname:58s} {v:+.4f}')
tot = sum(parts.values())
dU = g('default', q1, 'AU_U') - g('default', q0, 'AU_U')
print(f'  SUM {tot:+.4f}   simulated dU {dU:+.4f}   difference {tot - dU:+.1e}')
print(f"  three residuals {parts['identity residual dropped'] + parts['hours-per-worker residual dropped'] + parts['participation residual dropped']:+.4f}")
for run in ('default', 'hold_ugapres', 'hold_all4', 'r184off'):
    print(f"  {run:14s} U 2026Q3 {g(run, q1, 'AU_U'):.4f}")

print('== RUN B')
L = os.path.join(R, 'logs')
load = lambda f: {(r['regime'], r['cert'], r['arm'], r['leg']): (float(r['val']), int(r['q'])) for r in csv.DictReader(open(os.path.join(L, f)))}
rec = load('record_f6c35d675e6f_R200_M100_R0MCE_all.csv')
j4 = load('DEV_FFB_J4_MCE_20261208_122842_v1.csv')
null = load('DEV_FFB_MCE_NULL_20261208_111509_v1.csv')
for reg in ('R0', 'MCE'):
    for sh, leg in (('eps_i', 'gdp_pct'), ('eps_i', 'unemployment_rate_pp'), ('eps_i', 'cpi_inflation_yy_pp'), ('eps_s', 'gdp_pct'), ('eps_g', 'gdp_pct')):
        a, b = rec[(reg, sh, '', leg)], j4[(reg, sh, '', leg)]
        print(f'  {reg:3s} {sh:6s} {leg:22s} record {a[0]:+.4f}@Q{a[1]:<3d} J4 {b[0]:+.4f}@Q{b[1]:<3d} change {100*(abs(b[0])-abs(a[0]))/abs(a[0]):+.1f} %')
sc = {'R0': 0, 'MCE': 0}
for key, a in rec.items():
    if key in j4 and abs(a[0]) > 0.005 and a[0] * j4[key][0] < 0:
        sc[key[0]] += 1
print(f'  sign changes |peak| > 0.005: {sc} of {len(rec)} cells')
print(f'  MCE null control: max |null - record| = {max(abs(null[kk][0] - rec[kk][0]) for kk in rec):.1e} over {len(rec)} cells')
