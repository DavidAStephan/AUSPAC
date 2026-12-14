#!/usr/bin/env python3
"""r1_tabulate.py (RERUN_87A34 COPY, evidence/rerun_87a34/open_items/, 2026-12-14: the record is 87a34d84bad6, the null is the
chain's Tier D null RR_NULL, and the price-speed arms are at the native 0.0263834530; logs/ is this folder's) -- open item R1: tabulate the paper's class-table cells (GDP, unemployment rate, year-ended CPI, real exchange rate; peak
and quarter) for eps_i, eps_s, eps_tot_perm from the Tier D outputs in logs/: the R0 screens (<label>_r0_screen.txt, R0SCREEN rows:
peak value, peak quarter) and the DEV_MCE panels (DEV_OIR1_MCE_*_v<i>.csv against the cached record csv). Prints markdown tables."""
import csv, glob, os, re, sys
H = os.path.dirname(os.path.abspath(__file__)); L = os.path.join(H, 'logs')
CERTS = ['eps_i', 'eps_s', 'eps_tot_perm']
LEGS = [('gdp_pct', 'GDP %'), ('unemployment_rate_pp', 'U pp'), ('cpi_inflation_yy_pp', 'CPI y/y pp'), ('real_exchange_rate_pct', 'RER %'), ('business_investment_pct', 'bus. inv. %')]
def r0(label):
    p = os.path.join(L, f'{label}_r0_screen.txt'); d = {}
    if not os.path.isfile(p): return None
    for ln in open(p):
        if ln.startswith('R0SCREEN |'):
            f = [x.strip() for x in ln.split('|')]
            d[(f[1], f[2])] = (float(f[3]), int(f[4]))
    return d
def mce(path):
    d = {}
    for r in csv.DictReader(open(path)):
        if r['regime'] == 'MCE' and r['status'] == 'ok' and r['arm'] == '':
            d[(r['cert'], r['leg'])] = (float(r['val']), int(r['q']))
    return d
def table(title, base, var, bname='null', vname='variant'):
    print(f'\n### {title}\n')
    print(f'| shock | leg | {bname} peak @Q | {vname} peak @Q | change | change % |')
    print('|---|---|---|---|---|---|')
    for c in CERTS:
        for k, nm in LEGS:
            b = base.get((c, k)); v = var.get((c, k))
            if b is None or v is None: print(f'| {c} | {nm} | {b} | {v} | n/a | |'); continue
            ch = v[0] - b[0]; pc = 100*ch/abs(b[0]) if b[0] else float('nan')
            print(f'| {c} | {nm} | {b[0]:+.4f} @Q{b[1]} | {v[0]:+.4f} @Q{v[1]} | {ch:+.4f} | {pc:+.1f} |')
null = r0('RR_NULL')
R0V = [('OIR1_B_SRHO', 'R1(b) R0: au_s_rho 0.775 -> 0.87'),
       ('OIR1_C1_AIHALF', 'R1(c1) R0: au_rkb_i10y 0.1093 -> 0.0546 (long-run funding-rate effect on the user cost halved, persistence fixed)'),
       ('OIR1_C2_RHO929', 'R1(c2) R0: au_rkb_ar_L1 0.8907 -> 0.929, the five user-cost loadings scaled by (1-0.929)/(1-0.8907) (long-run effects kept)'),
       ('OIR1_A_PQNAT', 'R1(a) R0: au_ecm_pac_pq 0.05 -> 0.0263834530 and au_pq_rer scaled by the speed ratio (h-vector expectation weights NOT re-minted)'),
       ('OIR1_A_PQNAT_RERFIX', 'R1(a\') R0: au_ecm_pac_pq 0.05 -> 0.0263834530 only (au_pq_rer and h-vectors fixed)'),
       ('OIR1_A_REMINT', 'R1(a-remint) R0: clone pilot with the price speed at 0.0263834530 (h-vectors re-minted, block re-estimated), its joint as a DEV_PATCH')]
if null:
    for lab, t in R0V:
        v = r0(lab)
        if v: table(t, null, v)
mc = sorted(glob.glob(os.path.join(L, 'DEV_OIR1_MCE_*_v*.csv')))
rec = glob.glob(os.path.expanduser('~/AUSPAC_devws/devcache/record_87a34d84bad6_R200_M100_R0MCE_all.csv'))
names = {1: 'MCE null (au_s_rho set to its own value 0.775)', 2: 'R1(b) MCE: au_s_rho 0.87', 3: 'R1(c1) MCE: au_rkb_i10y halved',
         4: 'R1(c2) MCE: rho_r 0.929 (loadings scaled)', 5: 'R1(a) MCE: au_ecm_pac_pq 0.0263834530 + au_pq_rer scaled (the MCE recursion and its GN/WP3 terms read the speed directly)'}
if rec and mc:
    base = mce(rec[0])
    for p in mc:
        i = int(re.search(r'_v(\d+)\.csv$', p).group(1)); table(names.get(i, p), base, mce(p), 'record MCE', 'variant MCE')
extra = sys.argv[1:]
for p in extra:
    if rec: table('MCE: ' + os.path.basename(p), mce(rec[0]), mce(p), 'record MCE', 'variant MCE')
