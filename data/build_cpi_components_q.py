#!/usr/bin/env python3
"""build_cpi_components_q.py -- ROW SP.H2c data (audit H2, R277): quarterly ABS 6401 CPI indices for the model's CPI components, weighted average of
the eight capitals (REGION 50), original (TSEST 10):
  cpi  10001 all groups        food 20001 food and non-alcoholic beverages
  elec 40055 electricity       fuel 40081 automotive fuel        gas 115524 gas and other household fuels
Sources (raw files only): data/abs_6401_cpi_components.csv (the discontinued quarterly CPI dataflow ABS:CPI(1.1.0), to 2025Q3) and
data/abs_rba/abs_6401_cpi_v2_q_raw.csv (ABS:CPI(2.0.0), the quarterly series of the complete monthly CPI, re-referenced; fetched 2026-10-20 from
https://data.api.abs.gov.au/rest/data/ABS,CPI,2.0.0/1.10001+20001+40055+40081+115524..50.Q?format=csvfile). After the old series' last quarter the v2
quarter-on-quarter growth is spliced onto the old level -- the splice the model panel's headline CPI already carries (data/manual_data_quarterly.csv).
CONTROLS: C1 the headline splice reproduces manual_data_quarterly.csv's au_cpi for every spliced quarter (to its 2-decimal rounding); C2 on the overlap
the v2 and old q/q growth agree (reported: max |diff| per series, the re-referencing rounding). Output data/abs_cpi_components_q.csv; token
'CPI COMPONENTS: DONE'. Run from the repo root."""
import csv, math, pathlib, collections
HERE = pathlib.Path(__file__).resolve().parent
COLS = [('cpi', '10001'), ('food', '20001'), ('elec', '40055'), ('fuel', '40081'), ('gas', '115524')]
def load(path):
    s = collections.defaultdict(dict)
    for r in csv.DictReader(open(path)):
        if r['REGION'] == '50' and r['TSEST'] == '10' and r['FREQ'] == 'Q' and r['OBS_VALUE']:
            y, q = r['TIME_PERIOD'].split('-Q'); s[r['INDEX']][(int(y), int(q))] = float(r['OBS_VALUE'])
    return s
old, new = load(HERE / 'abs_6401_cpi_components.csv'), load(HERE / 'abs_rba' / 'abs_6401_cpi_v2_q_raw.csv')
prev = lambda k: (k[0] - (k[1] == 1), (k[1] - 2) % 4 + 1)
out, rep = {}, []
for nm, code in COLS:
    o, v = old[code], new[code]; last = max(o); s = dict(o)
    for k in sorted(x for x in v if x > last):
        s[k] = s[prev(k)] * v[k] / v[prev(k)]
    ov = [k for k in o if k in v and prev(k) in o and prev(k) in v and k[0] >= 1993]
    g = max(abs(100 * math.log(o[k] / o[prev(k)]) - 100 * math.log(v[k] / v[prev(k)])) for k in ov)
    rep.append(f'  C2 {nm:5s} ({code}): old to {last[0]}Q{last[1]}, spliced {sum(1 for k in v if k > last)} q; overlap {len(ov)} q, max |q/q growth diff| {g:.3f} %')
    out[nm] = s
man = {}
for r in csv.DictReader(open(HERE / 'manual_data_quarterly.csv')):
    if r['au_cpi']: y, m = int(r['date'][:4]), int(r['date'][5:7]); man[(y, (m - 1) // 3 + 1)] = float(r['au_cpi'])
lastold = max(old['10001']); sp = [k for k in out['cpi'] if k > lastold]
c1 = max(abs(out['cpi'][k] - man[k]) for k in sp)
rep.insert(0, f'  C1 headline splice vs manual_data_quarterly au_cpi over {len(sp)} spliced quarters: max |diff| {c1:.4f} (2-decimal rounding: <= 0.005) -> {"PASS" if c1 <= 0.005 else "FAIL"}')
assert c1 <= 0.005, rep[0]
keys = sorted(set.intersection(*[set(out[n]) for n, _ in COLS]))
with open(HERE / 'abs_cpi_components_q.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['date'] + [n for n, _ in COLS] + ['spliced'])
    for k in keys: w.writerow([f'{k[0]}Q{k[1]}'] + [f'{out[n][k]:.6f}' for n, _ in COLS] + [int(k > lastold)])
print(f'CPI COMPONENTS | {keys[0][0]}Q{keys[0][1]}..{keys[-1][0]}Q{keys[-1][1]} ({len(keys)} q)'); print('\n'.join(rep)); print('CPI COMPONENTS: DONE')
