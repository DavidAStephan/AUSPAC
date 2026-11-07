#!/usr/bin/env python3
"""merge_batches.py -- stack auspac_ddform.csv (the first run's R0 rows) with every auspac_ddform_<suffix>.csv written by
run_batches.sh into auspac_ddform.csv, later files replacing earlier rows with the same (source_ref, variant, variable, unit, horizon).
Also concatenates the batch reports into comparator_arms_report.txt (after the first run's R0 section)."""
import csv, glob, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
main = os.path.join(HERE, 'auspac_ddform.csv')
# IR1 (2026-10-05): --only PREFIX builds auspac_ddform.csv FRESH from auspac_ddform_<PREFIX>*.csv alone (and the report from
# comparator_arms_report_<PREFIX>*.txt alone), so a re-run with a new arm set carries no rows from an earlier run. Default unchanged.
ONLY = sys.argv[sys.argv.index('--only') + 1] if '--only' in sys.argv else None
# R417 (register §1.-1145, the T3 comparator trim): --over PREFIX keeps the RECORD auspac_ddform.csv and layers ONLY auspac_ddform_<PREFIX>*.csv over
# it (the re-run families replace their rows; the cited families keep theirs). The default glob would also stack every historical batch, the
# sentinels among them; --over never reads anything but the record and the named batches.
OVER = sys.argv[sys.argv.index('--over') + 1] if '--over' in sys.argv else None
if ONLY:
    files = sorted(glob.glob(os.path.join(HERE, 'auspac_ddform_%s*.csv' % ONLY)), key=os.path.getmtime)
elif OVER:
    files = [main] + sorted(glob.glob(os.path.join(HERE, 'auspac_ddform_%s*.csv' % OVER)), key=os.path.getmtime)
else:
    files = [main] + sorted(glob.glob(os.path.join(HERE, 'auspac_ddform_*.csv')), key=os.path.getmtime)
rows, hdr = {}, None
for f in files:
    with open(f, encoding='utf-8') as fh:
        rd = csv.DictReader(fh); hdr = hdr or rd.fieldnames
        n = 0
        for r in rd:
            rows[(r['source_ref'], r['variant'], r['variable'], r['unit'], r['horizon'])] = r; n += 1
    print('%-60s %7d rows' % (os.path.basename(f), n))
with open(main, 'w', encoding='utf-8', newline='') as fh:
    w = csv.DictWriter(fh, fieldnames=hdr); w.writeheader()
    for k in sorted(rows, key=lambda k: (k[0], k[1], k[2], k[3], int(k[4]))): w.writerow(rows[k])
print('merged -> auspac_ddform.csv:', len(rows), 'rows')
arms = sorted({(k[0], k[1]) for k in rows})
print('arm x regime cells:', len(arms))
rep = os.path.join(HERE, 'comparator_arms_report.txt')
parts = [] if ONLY else ([open(rep, encoding='utf-8').read()] if OVER else [open(rep, encoding='utf-8').read().split('\nPF SETUP')[0]])
pat = 'comparator_arms_report_%s*.txt' % (ONLY or OVER) if (ONLY or OVER) else 'comparator_arms_report_*.txt'
for f in sorted(glob.glob(os.path.join(HERE, pat)) + ([] if (ONLY or OVER) else glob.glob(os.path.join(HERE, 'comparator_arms_report_*.csv'))), key=os.path.getmtime):
    parts.append('\n===== %s =====\n' % os.path.basename(f) + open(f, encoding='utf-8').read())
open(rep, 'w', encoding='utf-8').write('\n'.join(parts))
print('report merged')
