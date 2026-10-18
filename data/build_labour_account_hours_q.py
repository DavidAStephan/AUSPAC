#!/usr/bin/env python3
"""build_labour_account_hours_q.py -- R277 H4 (register §1.-914): Labour Account HOURS ACTUALLY WORKED by AUSPAC sector.

Source: ABS Labour Account Australia (6150.0.55.003), June quarter 2026 release, the industry data cubes downloaded from
  https://www.abs.gov.au/statistics/labour/labour-accounts/labour-account-australia/jun-2026/6150055003DO0NN.xlsx
into data/abs_rba/labour_account_2026q2/ (the ABS data API, which the employed-persons file was fetched from, was unreachable on
2026-10-18). Series: "Volume; Labour Account hours actually worked in all jobs", SEASONALLY ADJUSTED, thousands of hours per quarter,
for ANZSIC A (DO002), B (DO003), O (DO016), P (DO017), Q (DO018) and the total (DO001). Employed persons from the same cubes are written
beside them as a CONTROL: they must equal data/abs_labour_account_emp_by_division_q.csv (the API file emp_division_shares.m reads).

Output: data/abs_labour_account_hours_by_division_q.csv in the API file's long layout (TIME_PERIOD 'YYYY-Qn', LABOURACCT_IND, OBS_VALUE),
MEASURE 'HAW' (hours actually worked, all jobs) or 'M19' (employed persons, the control), TSEST 20 (seasonally adjusted).
Run from the repo root:  python3 data/build_labour_account_hours_q.py
"""
import csv
import datetime
import os
import sys

import openpyxl

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, 'data', 'abs_rba', 'labour_account_2026q2')
OUT = os.path.join(ROOT, 'data', 'abs_labour_account_hours_by_division_q.csv')
EMP = os.path.join(ROOT, 'data', 'abs_labour_account_emp_by_division_q.csv')   # reads-only: abs_labour_account_emp_by_division_q.csv (control C-E)
CUBES = {'TOTAL': 'DO001', 'A': 'DO002', 'B': 'DO003', 'O': 'DO016', 'P': 'DO017', 'Q': 'DO018'}
TITLES = {'HAW': 'Volume; Labour Account hours actually worked in all jobs ;',
          'M19': 'Persons; Labour Account employed persons ;'}


def read_cube(ind, cube):
    wb = openpyxl.load_workbook(os.path.join(SRC, cube + '.xlsx'), read_only=True)
    out = {}
    for meas, title in TITLES.items():
        for sh in [s for s in wb.sheetnames if s.startswith('Data')]:
            rows = list(wb[sh].iter_rows(values_only=True))
            hit = [j for j, x in enumerate(rows[0]) if x and str(x).startswith(title) and rows[2][j] == 'Seasonally Adjusted']
            if hit:
                break
        assert len(hit) == 1, f'{cube}: expected one SA "{title}" column, found {len(hit)}'
        j = hit[0]
        print(f'  {ind:5s} {cube} {meas} {rows[9][j]}  {str(rows[0][j])[:80]}')
        for r in rows[10:]:
            if isinstance(r[0], datetime.datetime) and r[j] is not None:
                assert r[0].month in (3, 6, 9, 12), f'{cube}: a non-quarter-end date {r[0]}'
                out[(meas, f'{r[0].year}-Q{(r[0].month - 1) // 3 + 1}')] = float(r[j])
    return out


def main():
    data = {ind: read_cube(ind, c) for ind, c in CUBES.items()}
    periods = sorted({p for d in data.values() for (m, p) in d if m == 'HAW'})
    for ind, d in data.items():
        miss = [p for p in periods if ('HAW', p) not in d or ('M19', p) not in d]
        assert not miss, f'{ind}: missing quarters {miss[:4]}'
    # CONTROL C-E: the cubes' employed persons equal the API file the model already reads, quarter by quarter (overlap only)
    api = {}
    with open(EMP) as f:
        for r in csv.DictReader(f):
            api[(r['LABOURACCT_IND'], r['TIME_PERIOD'])] = float(r['OBS_VALUE'])
    worst, n = 0.0, 0
    for ind, d in data.items():
        for p in periods:
            if (ind, p) in api:
                worst = max(worst, abs(d[('M19', p)] / api[(ind, p)] - 1)); n += 1
    print(f'C-E: cube employed persons vs {os.path.basename(EMP)}: {n} cells, max relative difference {worst:.2e}')
    assert n >= 600 and worst < 1e-6, 'C-E FAILED: the cubes are not the same employed-persons vintage as the API file'
    # CONTROL C-H: the five divisions are a strict part of the total in every quarter
    for p in periods:
        part = sum(data[i][('HAW', p)] for i in 'ABOPQ')
        assert 0 < part < data['TOTAL'][('HAW', p)], f'C-H FAILED at {p}'
    with open(OUT, 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['DATAFLOW', 'MEASURE', 'LABOURACCT_IND', 'TSEST', 'FREQ', 'TIME_PERIOD', 'OBS_VALUE', 'UNIT', 'SOURCE'])
        for meas, unit in (('HAW', 'thousand hours per quarter'), ('M19', 'thousand persons')):
            for ind in CUBES:
                for p in periods:
                    w.writerow(['ABS:6150.0.55.003', meas, ind, 20, 'Q', p, repr(data[ind][(meas, p)]), unit, CUBES[ind] + '.xlsx'])
    print(f'wrote {os.path.relpath(OUT, ROOT)}: {periods[0]}..{periods[-1]}, {len(periods)} quarters x 6 industries x 2 measures')
    return 0


if __name__ == '__main__':
    sys.exit(main())
