#!/usr/bin/env python3
"""build_wpi_public_q.py -- ROW SP.DN5 (R349, register 1.-1038): the ABS Wage Price Index, total hourly rates of pay excluding bonuses (THRPEB), seasonally adjusted (TSEST 20), Australia,
by SECTOR: 1 Private, 2 Public, 7 Private and Public (codelist CL_SECTOR of ABS:WPI(1.2.0), read from the ABS structure download, not typed from memory).
RAW file only: data/abs_rba/abs_6345_wpi_sector_sa_q_2026q2_raw.csv (SDMX download of 2026-10-27,
https://data.api.abs.gov.au/rest/data/ABS,WPI,1.2.0/1.THRPEB.1+2+7.TOT.20.AUS.Q?format=csvfile). Writes data/wpi_public_q.csv (date YYYYQn; wpi_public, wpi_total, wpi_private; index levels).
CONTROLS: C1 (the OLD vintage) SECTOR 7 of data/abs_6345_wpi_sector_public_private_sa.csv equals data/abs_rba/abs_6345_wpi_total_sa.csv exactly, so 7 is the total and 2 is public;
C2 the new vintage vs the old on the overlap: max level revision <= 0.25 index points (SA revisions; reported); C3 quarters contiguous, no gaps; C4 private and public growth bracket the total.
Token 'WPI PUBLIC: DONE'. Run from anywhere."""
import csv, pathlib, math
HERE = pathlib.Path(__file__).resolve().parent
RAW = HERE / 'abs_rba' / 'abs_6345_wpi_sector_sa_q_2026q2_raw.csv'
qk = lambda s: (lambda y, q: (int(y), int(q)))(*s.split('-Q'))
def load(path, sector=None):
    s = {}
    for r in csv.DictReader(open(path)):
        if r['INDEX'] != 'THRPEB' or r['TSEST'] != '20' or r['INDUSTRY'] != 'TOT' or r['REGION'] != 'AUS' or r['FREQ'] != 'Q' or not r['OBS_VALUE']: continue
        if sector is None or r['SECTOR'] == sector: s.setdefault(r['SECTOR'], {})[qk(r['TIME_PERIOD'])] = float(r['OBS_VALUE'])
    return s
new = load(RAW); assert set(new) == {'1', '2', '7'}, sorted(new)
old = load(HERE / 'abs_6345_wpi_sector_public_private_sa.csv')
tot = {qk(r['TIME_PERIOD']): float(r['OBS_VALUE']) for r in csv.DictReader(open(HERE / 'abs_rba' / 'abs_6345_wpi_total_sa.csv')) if r['OBS_VALUE']}
c1 = max(abs(tot[k] - old['7'][k]) for k in old['7'] if k in tot); n1 = sum(k in tot for k in old['7'])
assert c1 == 0 and n1 >= 100, 'C1: sector 7 is not the total file (max diff %.3f over %d q)' % (c1, n1)
c2 = max(abs(old[s][k] - new[s][k]) for s in ('2', '7') for k in old[s] if k in new[s])
assert c2 <= 0.25, 'C2: revision %.3f index points exceeds 0.25' % c2
ks = sorted(new['2']); idx = [y * 4 + q - 1 for y, q in ks]
assert all(b - a == 1 for a, b in zip(idx, idx[1:])) and set(new['1']) == set(new['2']) == set(new['7']), 'C3: gap in the quarters or sectors differ'
g = lambda s, i: math.log(new[s][ks[i]] / new[s][ks[i - 1]])
c4 = sum(1 for i in range(1, len(ks)) if not (min(g('1', i), g('2', i)) - 0.003 <= g('7', i) <= max(g('1', i), g('2', i)) + 0.003))
assert c4 <= 3, 'C4: the total is outside the private/public bracket in %d quarters' % c4
with open(HERE / 'wpi_public_q.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['date', 'wpi_public', 'wpi_total', 'wpi_private'])
    for k in ks: w.writerow(['%dQ%d' % k, new['2'][k], new['7'][k], new['1'][k]])
print('WPI PUBLIC | %dQ%d..%dQ%d (%d q); C1 sector 7 == total file (%d q, max %.3f); C2 revision vs the old vintage max %.2f index pts; C3 contiguous; C4 %d bracket misses' % (*ks[0], *ks[-1], len(ks), n1, c1, c2, c4))
print('WPI PUBLIC: DONE')
