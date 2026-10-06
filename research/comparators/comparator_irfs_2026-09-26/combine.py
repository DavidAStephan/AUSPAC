#!/usr/bin/env python3
"""combine.py -- stack every per-paper comparator IRF CSV in this folder into all_models.csv, validating the README's schema.

Usage:  python3 research/comparators/comparator_irfs_2026-09-26/combine.py
Prints, per file, the row count and any schema violations; exits 1 if any file fails. all_models.csv is written from the files that
pass. Then prints the coverage: which models publish which shock x variable, so a chart can be chosen where several models overlap.
"""
import csv, glob, os, sys
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
COLS = ['model', 'paper', 'source_ref', 'shock', 'shock_definition', 'variant', 'variable', 'variable_definition', 'unit',
        'horizon', 'horizon_unit', 'horizon_q', 'value', 'method', 'precision', 'notes']
UNITS = {'pct_dev_level', 'pp', 'pp_ann', 'pct_yoy_pp'}
METHODS = {'table', 'text', 'digitised'}
# THE IMPACT CONVENTION (harmonised here, 2026-09-26). Each paper counts its impact quarter as 1 or as 0; `h` = quarters SINCE impact
# (impact = 0) is added to all_models.csv so lines from different papers align. Measured per file (the minimum horizon_q per variant):
# rba_msm and frbdf_2026 count impact = 0, EXCEPT frbdf_2026's E-SAT figures (impact = period 1); every other file counts impact = 1.
# Annual rows (horizon_unit y, horizon_q = the year's last quarter counted from 1) take offset 1.
def impact_offset(fname, r):
    if r['horizon_unit'] == 'y': return 1.0
    if fname == 'rba_msm.csv': return 0.0
    if fname == 'frbdf_2026.csv': return 1.0 if r['variant'].startswith('E-SAT') else 0.0
    return 1.0


def check(path):
    errs, rows = [], []
    with open(path, newline='', encoding='utf-8') as fh:
        rd = csv.DictReader(fh)
        if rd.fieldnames != COLS:
            return [], ['header %s != schema' % rd.fieldnames]
        for n, r in enumerate(rd, 2):
            e = []
            if r['unit'] not in UNITS: e.append('unit %r' % r['unit'])
            if r['method'] not in METHODS: e.append('method %r' % r['method'])
            if r['horizon_unit'] not in ('q', 'y'): e.append('horizon_unit %r' % r['horizon_unit'])
            for k in ('horizon_q', 'value'):
                try: float(r[k])
                except ValueError: e.append('%s not numeric %r' % (k, r[k]))
            if r['method'] == 'digitised' and not r['precision']: e.append('digitised without precision')
            if e: errs.append('line %d: %s' % (n, '; '.join(e)))
            else:
                r['h'] = '%g' % (float(r['horizon_q']) - impact_offset(os.path.basename(path), r))
                rows.append(r)
    return rows, errs


def main():
    files = sorted(f for f in glob.glob(os.path.join(HERE, '*.csv')) if os.path.basename(f) != 'all_models.csv')
    allrows, bad = [], False
    for f in files:
        rows, errs = check(f)
        print('%-28s %5d rows  %s' % (os.path.basename(f), len(rows), 'OK' if not errs else '%d ERRORS' % len(errs)))
        for e in errs[:10]: print('     ', e)
        bad = bad or bool(errs)
        allrows += rows
    with open(os.path.join(HERE, 'all_models.csv'), 'w', newline='', encoding='utf-8') as fh:
        w = csv.DictWriter(fh, COLS + ['h']); w.writeheader(); w.writerows(allrows)
    print('\nall_models.csv: %d rows from %d files' % (len(allrows), len(files)))
    cov = defaultdict(set)
    for r in allrows: cov[(r['shock'], r['variable'])].add(r['model'])
    neg = [r for r in allrows if float(r['h']) < 0]
    print('impact check: %d rows with h < 0 (must be 0)' % len(neg))
    print('\nCOVERAGE (shock x variable published by >= 2 models):')
    for (s, v), ms in sorted(cov.items(), key=lambda kv: (-len(kv[1]), kv[0])):
        if len(ms) >= 2: print('  %-16s %-22s %d: %s' % (s, v, len(ms), ', '.join(sorted(ms))))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
