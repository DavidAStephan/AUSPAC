#!/usr/bin/env python3
"""sentinel_compare.py <TAG> -- compare a sentinel comparator run (run_rerun_sentinel.sh <TAG>) against the record CSV.

Reads auspac_ddform.csv (the record; column schema model,paper,source_ref,...,variant,variable,...,value,...,h) and the three sentinel
batch CSVs auspac_ddform_sent_<TAG>_{r0,mce,hy}.csv. For every (source_ref, variant, variable, unit) present in the sentinel, prints
the record's and the sentinel's peak (max |value| over h, with its h) and the largest absolute difference over the common horizons.
A difference above FLOOR on an arm the row did NOT pre-register as reachable is a finding for the row's adjudication; one on a
pre-registered arm is the row's own measurement. FLOOR defaults to 1e-6 (the forward solver's correctness wall is 1e-10 relative;
the class-table probe's measured solver floor per leg is larger on permanent arms, so read the floor per arm, never one number).

Usage: python3 sentinel_compare.py <TAG> [--floor 1e-6] [--unit pct_dev_level]
Exit 0; it never writes a file.
"""
import csv, glob, os, sys
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))


def load(path):
    d = defaultdict(dict)
    with open(path, newline='') as fh:
        for r in csv.DictReader(fh):
            try:
                v = float(r['value']); h = int(float(r['h']))
            except (ValueError, KeyError):
                continue
            d[(r['source_ref'], r['variant'], r['variable'], r['unit'])][h] = v
    return d


def main(argv):
    if not argv or argv[0].startswith('-'):
        print(__doc__); return 0
    tag = argv[0]; floor = 1e-6; unit = None
    if '--floor' in argv: floor = float(argv[argv.index('--floor') + 1])
    if '--unit' in argv: unit = argv[argv.index('--unit') + 1]
    rec = load(os.path.join(HERE, 'auspac_ddform.csv'))
    sent = {}
    for f in glob.glob(os.path.join(HERE, f'auspac_ddform_sent_{tag}_*.csv')):
        for k, v in load(f).items(): sent[k] = v
    if not sent:
        print(f'no sentinel CSVs for {tag} (expected auspac_ddform_sent_{tag}_*.csv)'); return 0
    print(f'{"arm":32s} {"reg":4s} {"variable":26s} {"unit":14s} {"record peak":>14s} {"sentinel peak":>14s} {"max |diff|":>11s}  flag')
    n = nf = 0
    for k in sorted(sent):
        if unit and k[3] != unit: continue
        s = sent[k]; r = rec.get(k)
        if not r:
            print(f'{k[0]:32s} {k[1]:4s} {k[2]:26s} {k[3]:14s} {"(not in record)":>14s}'); continue
        hs = sorted(set(s) & set(r))
        if not hs: continue
        ph = max(hs, key=lambda h: abs(s[h])); rh = max(hs, key=lambda h: abs(r[h]))
        md = max(abs(s[h] - r[h]) for h in hs)
        flag = 'DIFF' if md > floor else ''
        n += 1; nf += bool(flag)
        print(f'{k[0]:32s} {k[1]:4s} {k[2]:26s} {k[3]:14s} {r[rh]:+10.4f}@{rh:<3d} {s[ph]:+10.4f}@{ph:<3d} {md:11.3e}  {flag}')
    print(f'{n} cells compared, {nf} above the floor {floor:g}. A DIFF on an arm the row did not pre-register is a finding.')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
