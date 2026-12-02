#!/usr/bin/env python3
"""sens_table.py -- build the calibration-sensitivity tables from the Tier D dev-panel CSVs and path dumps in evidence/sens/.

Reads only. Each CSV row: regime,cert,arm,leg,val,q,status (val = the leg's extremum over T=200, q = its quarter).
Path dumps (DEV_PATHS) are appended per variant in run order; the run that computed the record (RFS1) wrote the record's block first.
Usage: python3 sens_table.py > tables.md
"""
import csv, os, re, sys
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'evidence', 'sens')
REC = os.path.join(D, 'record_547db798bba7_R200_M100_R0_all.csv')
BANDS = '/Users/davidstephan/Documents/AUSPAC/auspac/parity/class_bands.txt'

V = [  # (id, run file stem, variant index, label, DEV_SET / DEV_PATCH)
 ('N',   'DEV_RFS1_20261202_141132', 1, 'null control (in-run)', 'au_binv_k=0.750'),
 ('1a',  'DEV_RFS1_20261202_141132', 2, 'au_pq_ygap_sr x0.5', 'au_pq_ygap_sr=0.0771869639794168'),
 ('1b',  'DEV_RFS1_20261202_141132', 3, 'au_pq_ygap_sr x2', 'au_pq_ygap_sr=0.3087478559176672'),
 ('1c',  'DEV_RFS1_20261202_141132', 4, 'au_pq_ygap_sr 0.09 undivided', 'au_pq_ygap_sr=0.09'),
 ('2a',  'DEV_RFS2_20261202_142013', 1, 'rho 0.9435, LR gains kept', 'au_taylor_rho=0.9435,au_taylor_pi_r=0.05758847591038826,au_taylor_u_r=-0.01928458'),
 ('2b',  'DEV_RFS2_20261202_142013', 2, 'rho 0.9615, LR gains kept', 'au_taylor_rho=0.9615,au_taylor_pi_r=0.039241704823892866,au_taylor_u_r=-0.01314082'),
 ('2c',  'DEV_RFS8_20261202_164850', 1, 'rho 0.9600 (block report), LR gains kept', 'au_taylor_rho=0.96,au_taylor_pi_r=0.04077060241443415,au_taylor_u_r=-0.0136528'),
 ('2d',  'DEV_RFS8_20261202_164850', 2, 'rho 0.9600 as estimated (pi_r 0.040731, u_r held)', 'au_taylor_rho=0.96,au_taylor_pi_r=0.040731,au_taylor_u_r=-0.0273056'),
 ('3',   'DEV_RFS2_20261202_142013', 3, 'au_ecm_pac_pq 0.025 (native)', 'au_ecm_pac_pq=0.025'),
 ('5',   'DEV_RFS2_20261202_142013', 4, 'hh stock propensities x2', 'au_hh_gn=0.019,au_hh_gi=0.019,au_hh_gh=0.019'),
 ('6',   'DEV_RFS2_20261202_142013', 5, 'au_binv_df halved', 'au_binv_df=0.3881'),
 ('4a',  'DEV_RFS3_20261202_163104', 1, 'au_binv_k 0.36', 'au_binv_k=0.36'),
 ('4b',  'DEV_RFS3_20261202_163104', 2, 'au_binv_k 0.71', 'au_binv_k=0.71'),
 ('4c',  'DEV_RFS3_20261202_163104', 3, 'au_binv_k 0.83', 'au_binv_k=0.83'),
 ('7a',  'DEV_RFS3_20261202_163104', 4, 'S_BAR slow commodity part off', 'au_pcib_theta=0'),
 ('7b',  'DEV_RFS4_20261202_163705', 1, 'mining inv. direct commodity response off', 'DEV_PATCH=patches/sens_7b_mining_strip.py'),
 ('7c',  'DEV_RFS6_20261202_164127', 1, 'S_BAR immediate commodity part off', 'DEV_PATCH=patches/sens_7a_sbar_immediate.py (DEV_SET au_binv_k=0.75, a no-op)'),
 ('7d',  'DEV_RFS7_20261202_164539', 1, 'S_BAR both commodity parts off', 'DEV_PATCH=patches/sens_7a_sbar_immediate.py + au_pcib_theta=0'),
 ('8a',  'DEV_RFS5_20261202_163829', 1, 'oil + fuel decoupled from PCOM step', 'DEV_PATCH=patches/sens_8_oil_fuel_decouple.py (DEV_SET au_binv_k=0.75, a no-op)'),
 ('8b',  'DEV_RFS5_20261202_163829', 2, '8a + foreign manuf. price link off', 'DEV_PATCH=patches/sens_8_oil_fuel_decouple.py + au_beta_pcmf_com=0'),
]

def load(p):
    out = {}
    for r in csv.DictReader(open(p)):
        if r['regime'] == 'R0':
            out[(r['cert'], r['leg'])] = (float(r['val']), int(r['q']), r['status'])
    return out

def bands():
    gen, reg = {}, {}
    for ln in open(BANDS):
        s = ln.strip()
        if s.startswith('#REGIME'):
            f = [x.strip() for x in s[len('#REGIME'):].split('|')]
            if f[2] == 'R0':
                reg[(f[0], f[1])] = (f[3], f[4])
        elif s and not s.startswith('#'):
            f = [x.strip() for x in s.split('|')]
            if len(f) >= 4:
                gen[(f[0], f[1])] = (f[2], f[3])
    return gen, reg

def inside(v, b):
    if b is None: return ''
    lo = None if b[0] == 'NA' else float(b[0]); hi = None if b[1] == 'NA' else float(b[1])
    ok = (lo is None or v >= lo) and (hi is None or v <= hi)
    return 'in' if ok else 'OUT'

def bandstr(b):
    return '' if b is None else '[%s, %s]' % b

rec = load(REC)
gen, reg = bands()
var = {}
for vid, stem, k, lab, setstr in V:
    p = os.path.join(D, '%s_v%d.csv' % (stem, k))
    var[vid] = load(p) if os.path.exists(p) and os.path.getsize(p) > 8000 else None

def table(cert, legs, ids, extra_band=None):
    print('| variant | DEV_SET / patch | ' + ' | '.join(L for L, _ in legs) + ' |')
    print('|---|---|' + '---|' * len(legs))
    row = ['**record 547db798bba7**', '--']
    for leg, _ in legs:
        v, q, _s = rec[(cert, leg)]
        b = reg.get((cert, leg)) or gen.get((cert, leg))
        row.append('%+.3f @Q%d %s' % (v, q, ('(' + inside(v, b) + ')') if b else ''))
    print('| ' + ' | '.join(row) + ' |')
    for vid in ids:
        lab = [x for x in V if x[0] == vid][0]
        d = var[vid]
        row = ['%s %s' % (vid, lab[3]), '`%s`' % lab[4]]
        for leg, _ in legs:
            if d is None:
                row.append('n/a'); continue
            v, q, s = d[(cert, leg)]
            r0 = rec[(cert, leg)][0]
            b = reg.get((cert, leg)) or gen.get((cert, leg))
            rel = '' if abs(r0) < 1e-9 else ' (%+.0f%%)' % (100 * (v - r0) / abs(r0))
            row.append('%+.3f @Q%d%s %s' % (v, q, rel, ('(' + inside(v, b) + ')') if b else ''))
        print('| ' + ' | '.join(row) + ' |')
    print()
    print('Class bands used (R0 #REGIME row where one exists, else the generic row): ' +
          '; '.join('%s %s' % (L, bandstr(reg.get((cert, L)) or gen.get((cert, L))) or 'none') for L, _ in legs))
    if cert == 'eps_i':
        print('; RBA year-ended CPI comparator per +100 bp %s.' % bandstr(gen.get(('eps_i', 'cpi_inflation_yy_pp@RBA'))))
    print()

LEGS_I = [('gdp_pct', ''), ('consumption_pct', ''), ('business_investment_pct', ''), ('cpi_inflation_yy_pp', ''),
          ('unemployment_rate_pp', ''), ('real_exchange_rate_pct', '')]
LEGS_T = LEGS_I[:]
LEGS_T.insert(4, ('policy_rate_ann_pp', ''))
LEGS_T.insert(5, ('exports_pct', ''))
LEGS_T.insert(6, ('imports_pct', ''))
LEGS_T += [('dwelling_investment_pct', '')]

groups = [('1', ['N', '1a', '1b', '1c']), ('2', ['2a', '2b', '2c', '2d']), ('3', ['3']), ('4', ['4a', '4b', '4c']),
          ('5', ['5']), ('6', ['6']), ('7', ['7a', '7b', '7c', '7d']), ('8', ['8a', '8b'])]
which = sys.argv[1] if len(sys.argv) > 1 else 'all'
for g, ids in groups:
    if which not in ('all', g): continue
    print('#### item %s: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)\n' % g)
    table('eps_i', LEGS_I, ids)
    if g in ('7', '8'):
        print('#### item %s: eps_tot_perm (+10 %% permanent commodity price), R0 extrema over T=200\n' % g)
        table('eps_tot_perm', LEGS_T, ids)

# path reads at fixed horizons for eps_tot_perm (items 7 and 8), from the DEV_PATHS dumps
def paths(fn):
    out = {}
    for ln in open(os.path.join(D, fn)):
        f = ln.split()
        if len(f) < 4: continue
        key = (f[1], f[2]); vals = dict((f[i], float(f[i + 1])) for i in range(3, len(f) - 1, 2))
        out.setdefault(key, []).append(vals)
    return out
if which in ('all', 'paths'):
    P = {'RFS1': paths('RFS1_paths.txt'), 'RFS3': paths('RFS3_paths.txt'), 'RFS4': paths('RFS4_paths.txt'),
         'RFS5': paths('RFS5_paths.txt'), 'RFS6': paths('RFS6_paths.txt'), 'RFS7': paths('RFS7_paths.txt')}
    pick = [('record', 'RFS1', 0), ('null N', 'RFS1', 1), ('7a slow off', 'RFS3', 3), ('7b mining off', 'RFS4', 0),
            ('7c immediate off', 'RFS6', 0), ('7d both off', 'RFS7', 0), ('8a oil+fuel', 'RFS5', 0), ('8b 8a+manuf', 'RFS5', 1)]
    H = ['Q1', 'Q4', 'Q8', 'Q12', 'Q20', 'Q40', 'Q80']
    for leg in ['gdp_pct', 'business_investment_pct', 'consumption_pct', 'exports_pct', 'real_exchange_rate_pct',
                'cpi_inflation_yy_pp', 'cpi_inflation_qtr_pp', 'unemployment_rate_pp', 'policy_rate_ann_pp']:
        print('\n**eps_tot_perm %s, path** (R0)\n' % leg)
        print('| variant | ' + ' | '.join(H) + ' |'); print('|---|' + '---|' * len(H))
        for lab, run, i in pick:
            L = P[run].get(('eps_tot_perm', leg), [])
            if i >= len(L): print('| %s | ' % lab + ' | '.join(['n/a'] * len(H)) + ' |'); continue
            print('| %s | ' % lab + ' | '.join('%+.3f' % L[i][h] for h in H) + ' |')
