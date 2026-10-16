#!/usr/bin/env python3
"""sp_k3_spreads.py -- ROW SP.K3 (PREREG_SP_K3.md): quarterly lending rates and the BBB 10-year spread for the Tier 0. Quarterly averages of
monthly F5 / F3 and daily F2 (RBA). BBB: data/au_corporate_spreads_q.csv to 2024Q4, extended with F3 FNFYBBB10M - F2 FCMYGBAG10D; control C-S on
the overlap. Writes evidence/sp_k3/spreads_q.csv (ANNUAL percent; the MATLAB tool converts to percent per quarter)."""
import csv, datetime, pathlib, statistics as st, sys
REPO = pathlib.Path(__file__).resolve().parents[5]; D = REPO / 'data'
OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'sp_k3' / 'spreads_q.csv'
def rba(path, codes, fmt):
    rows = list(csv.reader(open(path, encoding='utf-8-sig', errors='replace')))
    ids = [r for r in rows if r and r[0].startswith('Series ID')][0]; acc = {c: {} for c in codes}
    for r in rows:
        if not r or not r[0][:1].isdigit(): continue
        try: d = datetime.datetime.strptime(r[0].strip(), fmt)
        except ValueError: continue
        qk = f'{d.year}Q{(d.month - 1)//3 + 1}'
        for c in codes:
            i = ids.index(c)
            if len(r) > i and r[i].strip():
                try: acc[c].setdefault(qk, []).append(float(r[i]))
                except ValueError: pass
    return {c: {k: st.mean(v) for k, v in acc[c].items()} for c in codes}
f5 = rba(D / 'abs_rba' / 'rba_f5_data.csv', ['FILRSBVRT', 'FILRLBWAV'], '%d/%m/%Y')
f3 = rba(D / 'abs_rba' / 'rba_f3_data.csv', ['FNFYBBB10M'], '%d/%m/%Y')
# Addendum A: the BBB spread file is not reproducible (PROVENANCE_GAPS.md:12) and the F2 rebuild disagreed with it (C-S, max 0.84 pp); the RAW
# BBB yield is written and the MATLAB tool subtracts the model's own 10-year yield (AU_I10Y_GAP), as for the lending rate.
sb = f3['FNFYBBB10M']
keys = sorted(set(f5['FILRSBVRT']) | set(sb), key=lambda k: (int(k[:4]), int(k[-1])))
with open(OUT, 'w', newline='') as fh:
    w = csv.writer(fh); w.writerow(['date', 'filrsbvrt_ann', 'filrlbwav_ann', 'ybbb10_ann'])
    for k in keys:
        if int(k[:4]) < 1990: continue
        w.writerow([k] + [f'{x:.6f}' if x is not None else '' for x in (f5['FILRSBVRT'].get(k), f5['FILRLBWAV'].get(k), sb.get(k))])
kk = lambda k: (int(k[:4]), int(k[-1]))
print(f'wrote {OUT.relative_to(REPO)}: FILRSBVRT {min(f5["FILRSBVRT"], key=kk)}..{max(f5["FILRSBVRT"], key=kk)}; FILRLBWAV ..{max(f5["FILRLBWAV"], key=kk)}; BBB yield {min(sb, key=kk)}..{max(sb, key=kk)}')
