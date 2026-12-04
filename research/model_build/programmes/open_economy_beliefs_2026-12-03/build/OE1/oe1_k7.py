#!/usr/bin/env python3
"""oe1_k7.py -- programme OB, row OE1: K7 (a sign change on a path) and the planted RVT6 control (specs/OE1_SPEC.md section 7 K7, section 6).
MATLAB-free; reads DEV_PATHS files (auspac/probes/dev_panel.m:89-93 format) and dev_panel CSVs. A READ: it prints, it decides nothing beyond K7's
pre-registered arithmetic.

  python3 oe1_k7.py --null T0_paths.txt --cand T1a=T1a_paths.txt [--cand ...] [--control T1d=T1d_paths.txt]
                    [--panel-null T0_panel.csv --panel-control T1d_panel.csv] [--out OE1_K7.txt]

K7, as fixed before the run. Cells: shocks eps_i, eps_s, eps_wdr x legs gdp_pct, imports_pct, unemployment_rate_pp, cpi_inflation_yy_pp,
cpi_inflation_qtr_pp x regimes R0, MCE (30). On the grid both files carry (Q1 2 3 4 6 8 12 16 20 24 32 40 60 80): q* = the grid quarter of the
NULL's largest |x|; C8 = the mean of Q1, Q2, Q3, Q4, Q6, Q8. KILL if (i) y(q*) has the opposite sign to x(q*) and |y(q*)| >= 0.02, or (ii) C8(y) has
the opposite sign to C8(x) and |C8(y)| >= 0.02 (the leg's own unit). A missing or duplicated-and-different cell VOIDS the candidate's read (never
scored as a pass). The control (the planted RVT6 pair) is printed with the same table and is not a candidate.
Positive control (section 6): R0 eps_s imports_pct peak x 1.4 to 1.7 and gdp_pct x 1.25 to 1.5 against the null, from the panel CSVs.
"""
import argparse, csv, sys
CELLS = [(r, s, l) for r in ('R0', 'MCE') for s in ('eps_i', 'eps_s', 'eps_wdr')
         for l in ('gdp_pct', 'imports_pct', 'unemployment_rate_pp', 'cpi_inflation_yy_pp', 'cpi_inflation_qtr_pp')]
C8Q = (1, 2, 3, 4, 6, 8); FLOOR = 0.02
ap = argparse.ArgumentParser()
ap.add_argument('--null', required=True); ap.add_argument('--cand', action='append', default=[]); ap.add_argument('--control', action='append', default=[])
ap.add_argument('--panel-null'); ap.add_argument('--panel-control'); ap.add_argument('--out')
a = ap.parse_args()
lines = []
def P(s=''): lines.append(s); print(s)

def read_paths(f):
    d, dup, bad = {}, 0, []
    for ln in open(f, encoding='utf-8'):
        t = ln.split()
        if len(t) < 5 or not t[3].startswith('Q'): continue
        key = (t[0], t[1], t[2]); vals = {int(t[i][1:]): float(t[i + 1]) for i in range(3, len(t) - 1, 2)}
        if key in d:
            dup += 1
            if d[key] != vals: bad.append(key)
        else: d[key] = vals
    return d, dup, bad

def sgn_opp(x, y): return x * y < 0

N, ndup, nbad = read_paths(a.null)
# a (regime, shock, leg) key repeats inside ONE panel for a shock with several arms (the paths line carries no arm); only the 30 K7 cells matter.
# Whether a file holds one panel is oe1_asserts.py's line-count test (section 9), not this script's.
nbad = [k for k in nbad if k in CELLS]
P('K7 READ (specs/OE1_SPEC.md section 7): null %s | %d keyed paths, %d repeated keys, %d of them K7 cells with different values' % (a.null, len(N), ndup, len(nbad)))
if nbad: P('  the null file repeats K7 cells with different values (%s): every read below is VOID' % ', '.join(' '.join(k) for k in nbad))
null_void = bool(nbad)
def table(label, f, scored):
    C, cdup, cbad = read_paths(f); cbad = [k for k in cbad if k in CELLS]; kills = 0; void = null_void or bool(cbad)
    P('\n%s %s (%s): %d keyed paths, %d repeated keys, %d K7 cells repeated with different values%s' % ('CANDIDATE' if scored else 'CONTROL', label, f, len(C), cdup, len(cbad), ' -> VOID' if cbad else ''))
    P('  %-4s %-8s %-22s %4s %10s %10s %10s %10s  %s' % ('reg', 'shock', 'leg', 'q*', 'x(q*)', 'y(q*)', 'C8(x)', 'C8(y)', 'verdict'))
    for k in CELLS:
        x, y = N.get(k), C.get(k)
        if x is None or y is None:
            void = True; P('  %-4s %-8s %-22s  MISSING in the %s file -> VOID' % (k[0], k[1], k[2], 'null' if x is None else 'candidate')); continue
        g = sorted(set(x) & set(y)); qs = max(g, key=lambda q: abs(x[q]))
        if not all(q in g for q in C8Q): void = True; P('  %-4s %-8s %-22s  the Q1-Q8 grid is incomplete -> VOID' % k); continue
        c8x = sum(x[q] for q in C8Q) / len(C8Q); c8y = sum(y[q] for q in C8Q) / len(C8Q)
        k1 = sgn_opp(x[qs], y[qs]) and abs(y[qs]) >= FLOOR; k2 = sgn_opp(c8x, c8y) and abs(c8y) >= FLOOR
        v = 'KILL (i)' if k1 else ''; v = (v + ' ' if v else '') + ('KILL (ii)' if k2 else '')
        if not v:
            v = 'ok'
            if sgn_opp(x[qs], y[qs]) or sgn_opp(c8x, c8y): v = 'ok (opposite sign under the 0.02 floor)'
        kills += (k1 or k2)
        P('  %-4s %-8s %-22s Q%-3d %+10.4f %+10.4f %+10.4f %+10.4f  %s' % (k[0], k[1], k[2], qs, x[qs], y[qs], c8x, c8y, v))
    verdict = 'VOID' if void else ('KILL' if kills else 'PASS')
    P('K7 %s: %s kills=%d cells=%d%s' % (label, verdict, kills, len(CELLS), '' if scored else ' (CONTROL: not scored)'))
    return verdict
for c in a.cand:
    lb, f = c.split('=', 1); table(lb, f, True)
for c in a.control:
    lb, f = c.split('=', 1); table(lb, f, False)

if a.panel_null and a.panel_control:
    def peaks(f):
        d = {}
        for r in csv.DictReader(open(f, encoding='utf-8')):
            if r['status'] == 'ok' and r['regime'] == 'R0' and r['cert'] == 'eps_s' and r['arm'] == '': d[r['leg']] = float(r['val'])
        return d
    pn, pc = peaks(a.panel_null), peaks(a.panel_control)
    try:
        ri = pc['imports_pct'] / pn['imports_pct']; rg = pc['gdp_pct'] / pn['gdp_pct']
        ok = 1.4 <= ri <= 1.7 and 1.25 <= rg <= 1.5
        P('\nCONTROL RVT6 (section 6, planted positive): R0 eps_s imports peak %+.4f -> %+.4f (x %.3f, band 1.4..1.7); GDP peak %+.4f -> %+.4f (x %.3f, band 1.25..1.5) -> %s'
          % (pn['imports_pct'], pc['imports_pct'], ri, pn['gdp_pct'], pc['gdp_pct'], rg, 'PASS' if ok else 'FAIL: the bands of section 5 are VOID'))
    except KeyError as e:
        P('\nCONTROL RVT6: VOID -- %s missing from a panel CSV' % e)
if a.out: open(a.out, 'w', encoding='utf-8').write('\n'.join(lines) + '\n')
