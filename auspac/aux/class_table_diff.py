#!/usr/bin/env python3
"""class_table_diff.py -- ROW LS1 (R284, register §1.-921): the ROW SCREEN's R0 critical-response panel, scored.

Reads the screen's R0 dump (auspac/probes/class_table_r0_screen.txt, written by class_table_probe.m under CT_REGIMES=R0) and the RECORD's full class table
(auspac/probes/class_table_report.txt, or --record <path>), and prints, cell by cell (12 class shocks x their legs, R0 only):
  SIGN   the R0 value changed sign (both |values| > 1e-4)                     -- the D3 class-sign kills of SP.P3/P6 were R0 cells
  BAND   a banded cell moved INSIDE -> OUTSIDE or OUTSIDE -> INSIDE           -- the D2 count's R0 column
  MOVE   |screen - record| > 10 % of max(|record|, 1e-3)                       -- a magnitude change worth reading
A REPORT, not a wall (R0 only; D2/D3 are scored by the landing battery across all three regimes). Exit 0 always; exit 2 if either file is unreadable.
Token: 'R0 SCREEN DIFF: <s> sign, <b> band (<in> in / <out> out), <m> move | <n> cells'.
"""
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); AUS = os.path.dirname(HERE)
SCREEN = os.path.join(AUS, 'probes', 'class_table_r0_screen.txt')
RECORD = sys.argv[sys.argv.index('--record') + 1] if '--record' in sys.argv else os.path.join(AUS, 'probes', 'class_table_report.txt')
NUM = r'[+-]?(?:\d+\.\d*|\.\d+|\d+)(?:[eE][+-]?\d+)?'


def band_of(tok):
    m = re.match(r'^(%s|-?NaN|-?Inf)\.\.(%s|-?NaN|-?Inf)$' % (NUM, NUM), tok)
    if not m: return None
    f = lambda x: float('nan') if 'NaN' in x else (float('inf') if x in ('Inf', '+Inf') else (float('-inf') if x == '-Inf' else float(x)))
    lo, hi = f(m.group(1)), f(m.group(2))
    lo = -float('inf') if lo != lo else lo; hi = float('inf') if hi != hi else hi
    return lo, hi


def record_cells(path):
    cells, arm = {}, None
    for l in open(path, encoding='utf-8', errors='replace'):
        m = re.match(r'^-- (\S+) \(', l)
        if m: arm = m.group(1); continue
        m = re.match(r'^  (\w+)\s+(\(no band\)|\S+)\s+(%s)\s' % NUM, l)
        if m and arm:
            cells[(arm, m.group(1))] = (band_of(m.group(2)), float(m.group(3)))
    return cells


def main():
    if not (os.path.isfile(SCREEN) and os.path.isfile(RECORD)):
        print('R0 SCREEN DIFF: NOT MEASURED -- missing %s' % (SCREEN if not os.path.isfile(SCREEN) else RECORD)); return 2
    rec = record_cells(RECORD); scr = {}
    for l in open(SCREEN, encoding='utf-8'):
        if l.startswith('R0SCREEN |'):
            p = [x.strip() for x in l.split('|')]; scr[(p[1], p[2])] = float(p[3])
    if not any('CLASS TABLE R0 SCREEN: DONE' in l for l in open(SCREEN, encoding='utf-8')):
        print('R0 SCREEN DIFF: NOT MEASURED -- the screen dump has no DONE token (crashed run)'); return 2
    ns = nb = nin = nout = nm = n = 0; rows = []
    for k, sv in sorted(scr.items()):
        if k not in rec: continue
        band, rv = rec[k]; n += 1; flags = []
        if abs(rv) > 1e-4 and abs(sv) > 1e-4 and (rv > 0) != (sv > 0): flags.append('SIGN'); ns += 1
        if band:
            ri, si = band[0] <= rv <= band[1], band[0] <= sv <= band[1]
            if ri != si: flags.append('BAND ' + ('in->OUT' if ri else 'out->IN')); nb += 1; nout += ri; nin += (not ri)
        if abs(sv - rv) > 0.10 * max(abs(rv), 1e-3): flags.append('MOVE'); nm += 1
        if flags: rows.append('  %-14s %-28s record %+9.4f  screen %+9.4f  %s' % (k[0], k[1], rv, sv, ', '.join(flags)))
    print('R0 CRITICAL-RESPONSE PANEL (screen vs record, R0 only; a REPORT, not a wall):')
    print('\n'.join(rows) if rows else '  no R0 cell changed sign, band status or magnitude by more than 10 %')
    print('R0 SCREEN DIFF: %d sign, %d band (%d in / %d out), %d move | %d cells' % (ns, nb, nin, nout, nm, n))
    return 0


if __name__ == '__main__':
    sys.exit(main())
