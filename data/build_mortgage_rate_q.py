#!/usr/bin/env python3
"""build_mortgage_rate_q.py -- ROW SP.M3 data (R291 queue item 5; audit M3): the quarterly household lending rate from the RAW RBA F5 file
(data/abs_rba/rba_f5_data.csv): FILRHLBVS 'Lending rates; Housing loans; Banks; Variable; Standard; Owner-occupier', per cent per annum, monthly ->
quarterly mean (a quarter with fewer than three months is flagged `months` and kept when it is the last quarter of the data).
CONTROL C1: the existing comparator file data/au_mortgage_rate_q.csv (to 2024Q4) is reproduced on its overlap (max |diff| reported; bar 0.01 pp).
Output data/mortgage_rate_q.csv (date YYYYQn, mortgage_rate_ann_pct, months); token 'MORTGAGE RATE: DONE'. Run from the repo root."""
import csv, re, datetime, collections, pathlib
H = pathlib.Path(__file__).resolve().parent
rows = list(csv.reader(open(H / 'abs_rba' / 'rba_f5_data.csv', encoding='utf-8-sig')))
ids = next(r for r in rows if r and r[0] == 'Series ID'); j = ids.index('FILRHLBVS')
m = collections.defaultdict(list)
for r in rows:
    if r and re.match(r'\d{2}/\d{2}/\d{4}$', r[0]) and j < len(r) and r[j]:
        d = datetime.datetime.strptime(r[0], '%d/%m/%Y'); m[(d.year, (d.month - 1) // 3 + 1)].append(float(r[j]))
last = max(m); q = {k: (sum(v) / len(v), len(v)) for k, v in m.items() if len(v) == 3 or k == last}
old = {(int(r['date'][:4]), int(r['date'][-1])): float(r['mortgage_rate_ann_pct']) for r in csv.DictReader(open(H / 'au_mortgage_rate_q.csv'))}
ov = [k for k in old if k in q]; c1 = max(abs(old[k] - q[k][0]) for k in ov)
with open(H / 'mortgage_rate_q.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['date', 'mortgage_rate_ann_pct', 'months'])
    for k in sorted(q):
        if k >= (1990, 1): w.writerow([f'{k[0]}Q{k[1]}', f'{q[k][0]:.6f}', q[k][1]])
print(f'MORTGAGE RATE | FILRHLBVS quarterly mean 1990Q1..{last[0]}Q{last[1]} (last quarter {q[last][1]} month(s))')
print(f'  C1 vs data/au_mortgage_rate_q.csv on {len(ov)} q: max |diff| {c1:.4f} pp -> {"PASS" if c1 <= 0.01 else "FAIL (a different series or averaging)"}')
print('MORTGAGE RATE: DONE')
