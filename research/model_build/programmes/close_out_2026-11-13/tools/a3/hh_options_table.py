#!/usr/bin/env python3
"""hh_options_table.py <record panel csv> <label=variant csv> ... -- the options sweep's read: selected class cells of each variant beside the
record's, R0 and MCE. Each cell is the dev panel's statistic (the largest move and its quarter). Columns of the panel csv: regime,cert,arm,leg,val,q,status."""
import csv, sys

CELLS = [('eps_i', 'consumption_pct', '+100 bp: consumption'), ('eps_i', 'gdp_pct', '+100 bp: GDP'), ('eps_i', 'unemployment_rate_pp', '+100 bp: unemployment'),
         ('eps_i', 'cpi_inflation_yy_pp', '+100 bp: CPI y/y'), ('eps_i', 'dwelling_investment_pct', '+100 bp: dwellings'),
         ('eps_tp', 'consumption_pct', 'term premium +1 pt: consumption'), ('eps_tp', 'gdp_pct', 'term premium +1 pt: GDP'),
         ('eps_tot_perm', 'consumption_pct', 'commodity +10 %: consumption (bar 0.72)'), ('eps_tot_perm', 'gdp_pct', 'commodity +10 %: GDP'),
         ('eps_g', 'consumption_pct', 'government +1 % GDP: consumption'), ('eps_g', 'gdp_pct', 'government +1 % GDP: GDP'),
         ('eps_c', 'consumption_pct', 'consumption shock: consumption'), ('eps_c', 'gdp_pct', 'consumption shock: GDP'),
         ('eps_s', 'consumption_pct', '10 % appreciation: consumption'), ('eps_pQ_nm', 'consumption_pct', 'cost push: consumption'),
         ('eps_wdr', 'consumption_pct', 'world demand +1 %: consumption'), ('eps_eff_bar', 'consumption_pct', 'efficiency +1 %: consumption'),
         ('eps_pibar_au', 'consumption_pct', 'trend inflation +1 pt: consumption')]


def load(f):
    d = {}
    for r in csv.DictReader(open(f)):
        if r['status'] == 'ok' and not r['arm']: d[(r['regime'], r['cert'], r['leg'])] = (float(r['val']), int(float(r['q'])))
    return d


rec = load(sys.argv[1]); V = [(a.split('=', 1)[0], load(a.split('=', 1)[1])) for a in sys.argv[2:]]
for reg in ('R0', 'MCE'):
    print('\n%s  (largest move, %% or pp; the quarter in brackets for the record)' % reg)
    print('%-42s %14s' % ('', 'record') + ''.join(' %9s' % n[:9] for n, _ in V))
    for cert, leg, lab in CELLS:
        k = (reg, cert, leg)
        if k not in rec: continue
        print('%-42s %+8.3f (Q%-3d)' % (lab, rec[k][0], rec[k][1]) + ''.join(' %+9.3f' % d[k][0] if k in d else ' %9s' % 'n/a' for _, d in V))
print('\nvariants: ' + ' | '.join(n for n, _ in V))
