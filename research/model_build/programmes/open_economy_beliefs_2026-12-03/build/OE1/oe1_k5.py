#!/usr/bin/env python3
"""oe1_k5.py -- programme OB, row OE1: K5, R127's test (specs/OE1_SPEC.md section 7 K5; run N1). MATLAB-free.

  python3 oe1_k5.py <record no-shock file> <candidate no-shock file>      (both written by oe1_noshock.m; token 'OE1 NOSHOCK: DONE')

K5: the no-shock R0 path of GDP must not differ from the record's by more than 0.5 % at any quarter to Q40, after recalibration. Over 0.5 %: FOR THE
PRINCIPAL. Reported either way with imports and the trade gap. The difference is 100*(log GDP_candidate - log GDP_record), in % of the level.
Last line: OE1 K5: <PASS|FOR_THE_PRINCIPAL> max_gdp_pct=<..> at Q<..> | or OE1 K5: VOID <why>.
"""
import sys
def read(f):
    t = open(f, encoding='utf-8').read().splitlines()
    if not t or t[-1].strip() != 'OE1 NOSHOCK: DONE': return None, None
    hdr = t[0]; rows = {}
    for ln in t[2:-1]:
        p = ln.split(); rows[int(p[0])] = [float(x) for x in p[1:]]
    return hdr, rows
h0, r0 = read(sys.argv[1]); h1, r1 = read(sys.argv[2])
if r0 is None or r1 is None:
    print('OE1 K5: VOID -- a no-shock file has no DONE token (%s)' % (sys.argv[1] if r0 is None else sys.argv[2])); sys.exit(1)
print('record   : ' + h0); print('candidate: ' + h1)
if h0.split('model_md5')[-1] == h1.split('model_md5')[-1]:
    print('  NOTE: both files carry the same calibration model_md5 -- was the candidate read after run_unconditional.sh?')
qs = sorted(set(r0) & set(r1)); assert qs == list(range(1, 41)), 'the two files do not both carry Q1..Q40'
print('  %4s %12s %12s %12s %12s %12s' % ('q', 'd GDP %', 'd imports %', 'd TB gap pp', 'gap rec %', 'gap cand %'))
dg = {q: r1[q][0] - r0[q][0] for q in qs}
for q in qs:
    if q in (1, 2, 3, 4, 5, 6, 8, 12, 16, 20, 24, 32, 40):
        print('  Q%-3d %+12.4f %+12.4f %+12.4f %+12.4f %+12.4f' % (q, dg[q], r1[q][1] - r0[q][1], r1[q][2] - r0[q][2], r0[q][3], r1[q][3]))
qm = max(qs, key=lambda q: abs(dg[q])); di = max(qs, key=lambda q: abs(r1[q][1] - r0[q][1]))
print('  largest |d imports| %+.4f %% at Q%d; largest |d GDP| %+.4f %% at Q%d (bar 0.5)' % (r1[di][1] - r0[di][1], di, dg[qm], qm))
print('OE1 K5: %s max_gdp_pct=%+.4f at Q%d' % ('PASS' if abs(dg[qm]) <= 0.5 else 'FOR_THE_PRINCIPAL', dg[qm], qm))
