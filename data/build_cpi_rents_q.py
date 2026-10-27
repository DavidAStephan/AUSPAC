#!/usr/bin/env python3
"""build_cpi_rents_q.py -- ROW SP.DN6 (R349, register 1.-1038): the CPI RENT leg's data. ABS 6401 CPI, ABS:CPI(2.0.0) quarterly series of the complete monthly CPI, weighted average of the eight
capitals (REGION 50), original (TSEST 10): INDEX 30014 'Rents' (expenditure class) and 115522 'Rents' (sub-group); the codes are read from the ABS codelist CL_CPI_INDEX saved with the Tier 0
(evidence/sp_d_t0/raw_abs/abs_cpi_2.0.0_structure.xml), not typed from memory. RAW file only: data/abs_rba/abs_6401_cpi_v2_core_rents_q_raw.csv (SDMX download of 2026-10-27,
https://data.api.abs.gov.au/rest/data/ABS,CPI,2.0.0/1.10001+115522+30014+999902+999903+131197+20001+40055+40081+115524.10+20.50.Q?format=csvfile ; 999902/999903/131197 are not in the quarterly
dataflow). Writes data/abs_cpi_rents_q.csv (date YYYYQn; rents, rents_sub). CONTROLS: C1 the two Rents codes' q/q growth agree to 0.03 %/q (Tier 0: 0.023, rounding); C2 contiguous quarters
1972Q3..; C3 the dataflow's headline (10001) q/q growth agrees with data/abs_cpi_components_q.csv cpi (the series the model panel's AU_PQ is spliced from) to 0.15 %/q (re-referencing rounding; Tier 0 0.137).
Token 'CPI RENTS: DONE'. Run from anywhere."""
import csv, math, pathlib
HERE = pathlib.Path(__file__).resolve().parent
RAW = HERE / 'abs_rba' / 'abs_6401_cpi_v2_core_rents_q_raw.csv'
s = {}
for r in csv.DictReader(open(RAW)):
    if r['REGION'] == '50' and r['TSEST'] == '10' and r['FREQ'] == 'Q' and r['MEASURE'] == '1' and r['OBS_VALUE']:
        y, q = r['TIME_PERIOD'].split('-Q'); s.setdefault(r['INDEX'], {})[(int(y), int(q))] = float(r['OBS_VALUE'])
for c in ('30014', '115522', '10001'): assert c in s, 'CPI index %s missing from the raw file' % c
ks = sorted(s['30014']); idx = [y * 4 + q - 1 for y, q in ks]
assert all(b - a == 1 for a, b in zip(idx, idx[1:])) and set(s['115522']) == set(s['30014']), 'C2: gap in the quarters, or the two Rents codes cover different quarters'
gr = lambda c, i: 100 * math.log(s[c][ks[i]] / s[c][ks[i - 1]])
c1 = max(abs(gr('30014', i) - gr('115522', i)) for i in range(1, len(ks))); assert c1 < 0.03, 'C1: the two Rents codes differ by %.4f %%/q' % c1
comp = {}
for r in csv.DictReader(open(HERE / 'abs_cpi_components_q.csv')): y, q = r['date'].split('Q'); comp[(int(y), int(q))] = float(r['cpi'])
prev = lambda k: (k[0] - (k[1] == 1), (k[1] - 2) % 4 + 1)
d = [abs(100 * math.log(s['10001'][k] / s['10001'][prev(k)]) - 100 * math.log(comp[k] / comp[prev(k)])) for k in sorted(comp) if k in s['10001'] and prev(k) in s['10001'] and prev(k) in comp]
c3 = max(d); assert len(d) > 100 and c3 < 0.15, 'C3: headline growth differs from the components file by %.3f %%/q over %d q' % (c3, len(d))
with open(HERE / 'abs_cpi_rents_q.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['date', 'rents', 'rents_sub'])
    for k in ks: w.writerow(['%dQ%d' % k, s['30014'][k], s['115522'][k]])
print('CPI RENTS | %dQ%d..%dQ%d (%d q); C1 two Rents codes max growth diff %.4f; C2 contiguous; C3 headline vs components file max %.3f over %d q' % (*ks[0], *ks[-1], len(ks), c1, c3, len(d)))
print('CPI RENTS: DONE')
