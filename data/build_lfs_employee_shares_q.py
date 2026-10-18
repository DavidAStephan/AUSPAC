#!/usr/bin/env python3
"""build_lfs_employee_shares_q.py -- R277 H7 (register §1.-917): the NATIONAL-ACCOUNTS EMPLOYEE SHARE of employed persons by AUSPAC sector.

Compensation of employees (ABS 5206) pays EMPLOYEES and OWNER MANAGERS OF INCORPORATED ENTERPRISES (OMIEs are employees of their company in the SNA);
owner managers of UNINCORPORATED enterprises and contributing family workers earn mixed income, outside COE. AUSPAC's AU_W was COE / ALL employed
persons (audit H7). This builds share_j = (employees + OMIEs) / employed persons for AUSPAC's sectors from

  ABS 6291.0.55.001 Labour Force, Australia, Detailed, pivot EQ05 "Employed persons by Industry division (ANZSIC) and Status in employment of main job,
  February 1991 onwards" (released 26 March 2026; data/abs_rba/lfs_status_in_employment/EQ05.xlsx), ORIGINAL, mid-quarter months,

sectors as emp_division_shares.m: ag = A, m = B, nmk = O + P + Q, mkt = the other 14 divisions, tot = all. Employees are 'Employee, nfd' (to 2014) plus
'Employee with / without paid leave entitlements' (from 2014). The series is ORIGINAL: each log share is seasonally adjusted by removing its own
quarter-of-year means (deterministic seasonal, the four quarterly effects sum to zero, estimated on the full sample) -- disclosed.
CONTROL C-T: EQ05's all-status, all-industry total equals Table 08's (data/abs_rba/lfs_status_in_employment/6291008.xlsx) employed total at every
mid-quarter month to 0.1 thousand persons, and the two tables' all-industry employee shares agree to 1e-4.
Output: data/lfs_employee_shares_by_sector_q.csv  (date 'YYYYQn'; share_<j>_sa and share_<j>_orig for j in tot, mkt, m, ag, nmk).
Run from the repo root: python3 data/build_lfs_employee_shares_q.py
"""
import collections
import csv
import datetime
import os
import sys

import numpy as np
import openpyxl

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, 'data', 'abs_rba', 'lfs_status_in_employment')
OUT = os.path.join(ROOT, 'data', 'lfs_employee_shares_by_sector_q.csv')
SECT = {'Agriculture, Forestry and Fishing': 'ag', 'Mining': 'm', 'Public Administration and Safety': 'nmk',
        'Education and Training': 'nmk', 'Health Care and Social Assistance': 'nmk'}
KEYS = ['tot', 'mkt', 'm', 'ag', 'nmk']


def is_na_employee(status):
    return status.startswith('Employee') or status.startswith('Owner manager of incorporated')


def main():
    wb = openpyxl.load_workbook(os.path.join(SRC, 'EQ05.xlsx'), read_only=True)
    hdr = list(wb['Data 1'].iter_rows(min_row=4, max_row=4, values_only=True))[0]
    assert hdr[3].startswith('Employed full-time') and hdr[4].startswith('Employed part-time'), 'EQ05: unexpected column layout %r' % (hdr[:5],)
    rows = [r for r in wb['Data 1'].iter_rows(min_row=5, values_only=True) if isinstance(r[0], datetime.datetime) and r[1] and r[2]]
    statuses = {r[1] for r in rows}
    assert {'Employee, nfd', 'Contributing family worker', 'Owner manager of incorporated enterprise with employees'} <= statuses, statuses
    assert len({r[2] for r in rows}) == 19, 'EQ05: expected the 19 ANZSIC divisions'
    A = collections.defaultdict(float)
    for r in rows:
        v = (r[3] or 0.0) + (r[4] or 0.0)
        for k in (SECT.get(r[2], 'mkt'), 'tot'):
            A[(r[0], k, 'all')] += v
            if is_na_employee(r[1]):
                A[(r[0], k, 'emp')] += v
    dates = sorted({r[0] for r in rows})
    assert all(d.month in (2, 5, 8, 11) for d in dates) and len(dates) == (dates[-1].year - dates[0].year) * 4 + (dates[-1].month - dates[0].month) // 3 + 1, 'EQ05: not a gap-free quarterly series'
    # CONTROL C-T against Table 08
    wb8 = openpyxl.load_workbook(os.path.join(SRC, '6291008.xlsx'), read_only=True)
    r8 = list(wb8['Data1'].iter_rows(values_only=True))
    ids = r8[9]
    col = {s: ids.index(s) for s in ('A84596220L', 'A84596193T', 'A84596205R', 'A84596211K')}   # total; employee; OMIE with; OMIE without
    t8 = {r[0]: r for r in r8[10:] if isinstance(r[0], datetime.datetime)}
    dmax, smax, n = 0.0, 0.0, 0
    for d in dates:
        if d in t8:
            r = t8[d]; tot8 = r[col['A84596220L']]
            dmax = max(dmax, abs(A[(d, 'tot', 'all')] - tot8))
            smax = max(smax, abs(A[(d, 'tot', 'emp')] / A[(d, 'tot', 'all')]
                                 - (r[col['A84596193T']] + r[col['A84596205R']] + r[col['A84596211K']]) / tot8)); n += 1
    print(f'C-T: EQ05 vs Table 08 at {n} mid-quarter months: max |total diff| {dmax:.3f} thousand, max |employee-share diff| {smax:.2e}')
    assert n >= 130 and dmax < 0.1 and smax < 1e-4, 'C-T FAILED'
    q = np.array([(d.month - 2) // 3 for d in dates])          # 0..3 = Q1..Q4
    out = {'date': ['%dQ%d' % (d.year, (d.month - 2) // 3 + 1) for d in dates]}
    for k in KEYS:
        s = np.array([A[(d, k, 'emp')] / A[(d, k, 'all')] for d in dates])
        ls = np.log(s)
        eff = np.array([ls[q == j].mean() for j in range(4)]); eff -= eff.mean()
        out['share_%s_orig' % k] = s
        out['share_%s_sa' % k] = np.exp(ls - eff[q])
        print(f'  {k:4s} {out["date"][0]} {s[0]:.4f}  {out["date"][-1]} {s[-1]:.4f}  seasonal effects (log, Q1..Q4) {np.round(eff, 4).tolist()}')
    with open(OUT, 'w', newline='') as f:
        w = csv.writer(f); cols = ['date'] + ['share_%s_%s' % (k, t) for k in KEYS for t in ('sa', 'orig')]
        w.writerow(cols)
        for i in range(len(dates)):
            w.writerow([out['date'][i]] + ['%.10f' % out[c][i] for c in cols[1:]])
    print(f'wrote {os.path.relpath(OUT, ROOT)}: {out["date"][0]}..{out["date"][-1]}, {len(dates)} quarters')
    return 0


if __name__ == '__main__':
    sys.exit(main())
