#!/usr/bin/env python3
"""apply_FC2a.py -- ROW FC2a (register 1.-609): the vintage hard-codes found by FC2's rehearsal, made vintage-relative. The panel's
launch quarter is DERIVED (the last quarter AU_YER is observed) instead of typed as 2026Q1/2025Q4. At the record vintage the derived
dates equal the typed ones, so the compiled model must be byte-identical (asserted by the pilot's hash).
Usage: python3 apply_FC2a.py --root <dd_twin dir>"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[3] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW FC2a (register 1.-609)'
def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_FC2a: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_FC2a: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_FC2a: edited {rel} ({len(pairs)} anchors)')
edit('blocks/consumption.m', [
    ("rangeOLS    = dates('1995Q1'):dates('2026Q1');\nrangeExtVar = dates('1995Q1'):dates('2026Q1');\n",
     "% " + SENT + ": the end is the panel's LAUNCH quarter (the last observed AU_YER), DERIVED -- it was typed 2026Q1, which a vintage\n"
     "% update had to hand-edit (FC2's rehearsal aborted here). At the 2026Q1 vintage it is 2026Q1, so nothing moves.\n"
     "fc2a_launch = dbase.dates(find(isfinite(dbase.AU_YER.data), 1, 'last'));\n"
     "rangeOLS    = dates('1995Q1'):fc2a_launch;\nrangeExtVar = dates('1995Q1'):fc2a_launch;\n", 1, 'consumption ranges'),
])
edit('blocks/financial.m', [
    ("assert(isequal(char(rangeOLS(1)), '1995Q1') && isequal(char(rangeOLS(end)), '2026Q1'), ...\n"
     "    'financial ROW 3.1 (C4): rangeOLS %s..%s is not byte-equal to L29B''s printed range 1995Q1..2026Q1', ...\n"
     "    char(rangeOLS(1)), char(rangeOLS(end)));\n",
     "fc2a_launch = dbase.dates(find(isfinite(dbase.AU_YER.data), 1, 'last'));   % " + SENT + ": the panel's launch, DERIVED\n"
     "assert(isequal(char(rangeOLS(1)), '1995Q1') && rangeOLS(end) == fc2a_launch, ...\n"
     "    'financial ROW 3.1 (C4) / FC2a: rangeOLS %s..%s is not 1995Q1..the panel launch %s', ...\n"
     "    char(rangeOLS(1)), char(rangeOLS(end)), char(fc2a_launch));\n", 1, 'rangeOLS assert'),
    ("assert(rangeRKB(end) == dates('2025Q4'), 'ROW 2.4c (C4b): rangeRKB no longer ends 2025Q4');\n",
     "assert(rangeRKB(end) == fc2a_launch - 1 || rangeRKB(end) == fc2a_launch, 'ROW 2.4c (C4b) / FC2a: rangeRKB ends %s, neither the panel launch %s nor one quarter before it (the source-file stagger)', char(rangeRKB(end)), char(fc2a_launch));   % " + SENT + "\n", 1, 'rangeRKB assert'),
])
print('apply_FC2a: done')
