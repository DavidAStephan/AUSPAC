#!/usr/bin/env python3
"""build_expenditure_deflators_q.py -- ROW SP.H2a (R280, register §1.-916): the expenditure deflators the model's price laws stand for, as quarterly SA data.

Sources: ABS 5206.0 Table 5 implicit price deflators, seasonally adjusted (data/abs_rba/abs_5206_ipd.xlsx): A2303710J total private business investment,
A2303713R private dwellings, A2303728F exports of goods and services, A2303729J imports of goods and services, A2303939F general government final
consumption, A2303723V general government GFCF; ABS 6457.0 Table 1 import price index, SITC 3 mineral fuels (A2295777T; June-2026 release,
data/abs_rba/itpi_2026q2/645701.xlsx; original, the fuel series the model's energy-import law stands for).
CONTROL C-F: the 6457 fuels series equals data/abs_6457_mpi_fuels.csv (the ABS data-API copy, INDEX 6013004) on their overlap to 0.05 index points.
Output: data/abs_expenditure_deflators_q.csv (date 'YYYYQn'; ipd_ib, ipd_ih, ipd_x, ipd_m, ipd_g, ipd_ig, mpi_fuel). Run from the repo root.
"""
import csv, datetime, os, sys
import openpyxl
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'data', 'abs_expenditure_deflators_q.csv')
OLD = os.path.join(ROOT, 'data', 'abs_6457_mpi_fuels.csv')   # reads-only: abs_6457_mpi_fuels.csv (control C-F)
COLS = [('ipd_ib', 'A2303710J'), ('ipd_ih', 'A2303713R'), ('ipd_x', 'A2303728F'), ('ipd_m', 'A2303729J'), ('ipd_g', 'A2303939F'), ('ipd_ig', 'A2303723V')]


def series(path, sheet, sid, want_type=None):
    rows = list(openpyxl.load_workbook(path, read_only=True)[sheet].iter_rows(values_only=True))
    hits = [j for j, x in enumerate(rows[9]) if x == sid]
    assert len(hits) == 1, f'{os.path.basename(path)}: {sid} found {len(hits)}x'
    j = hits[0]
    if want_type: assert rows[2][j] == want_type, f'{sid} is {rows[2][j]}, not {want_type}'
    return {f'{r[0].year}Q{(r[0].month - 1) // 3 + 1}': float(r[j]) for r in rows[10:] if isinstance(r[0], datetime.datetime) and r[j] is not None}


def main():
    ipd = os.path.join(ROOT, 'data', 'abs_rba', 'abs_5206_ipd.xlsx')
    S = {c: series(ipd, 'Data1', sid, 'Seasonally Adjusted') for c, sid in COLS}
    S['mpi_fuel'] = series(os.path.join(ROOT, 'data', 'abs_rba', 'itpi_2026q2', '645701.xlsx'), 'Data1', 'A2295777T')
    old = {r['TIME_PERIOD'].replace('-', ''): float(r['OBS_VALUE']) for r in csv.DictReader(open(OLD))}
    ov = [k for k in S['mpi_fuel'] if k in old]; dmax = max(abs(S['mpi_fuel'][k] - old[k]) for k in ov)
    print(f'C-F: 6457 fuels (Jun-2026 release) vs {os.path.basename(OLD)}: {len(ov)} quarters, max |diff| {dmax:.3f} index points')
    assert len(ov) > 150 and dmax <= 0.05, 'C-F FAILED'
    keys = sorted(set().union(*[set(v) for v in S.values()]), key=lambda k: (int(k[:4]), int(k[-1])))
    with open(OUT, 'w', newline='') as f:
        w = csv.writer(f); cols = [c for c, _ in COLS] + ['mpi_fuel']; w.writerow(['date'] + cols)
        for k in keys:
            w.writerow([k] + [repr(S[c][k]) if k in S[c] else '' for c in cols])
    for c in S:
        ks = sorted(S[c], key=lambda k: (int(k[:4]), int(k[-1]))); print(f'  {c:9s} {ks[0]}..{ks[-1]} ({len(ks)})')
    print(f'wrote {os.path.relpath(OUT, ROOT)}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
