#!/usr/bin/env python3
"""check_paper_scoreboard.py -- CHECK SB (ROW SP.M5, register §1.-951): the RDP Section 11 scoreboard table (S11_properties.tex,
tab:properties_dd_scoreboard) was TYPED from auspac/ledger/DB5L2.done and nothing re-read it: at SP.M5 it was twelve landings stale (D2 23/24/20 against a
live 26/24/24; "D2' flags no cell" while D2' had been NOT MET since Amendment 35). Now:
  S1  the .done file the paper's footnote cites must be the NEWEST landing record in auspac/ledger (a <TAG>L<n>.done whose THREE-REGIME SCOREBOARD line says NO KILL; a killed battery is not a landing, BCUL1 §1.-1100);
  S2  the table's D0 (LR1-LR4), D1, D2, D2', D3 and D5 cells regenerate from that file (D4's cells are fixed text: R0 and HY carry no D4 measurement).
  default : FAIL if the .tex differs from a regeneration;  --write : rewrite the rows and the footnote's file name from the newest landing record."""
import os, re, sys, glob
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..'))
TEX = os.path.join(REPO, 'documentation', 'rdp', 'sections', 'S11_properties.tex')
REG = ('R0', 'MCE', 'HY')
def newest_landing():
    best = None
    for f in glob.glob(os.path.join(REPO, 'auspac', 'ledger', '*L[0-9].done')):
        t = open(f, encoding='utf-8', errors='replace').read()
        # R417 session (register §1.-1144): a landing reads NO KILL *or* EXIT CONDITION MET (D0-D5 PASS, the stronger verdict); the first form alone
        # skipped ISDL1 and cited ISCL1 as the newest record. [superseded 2026-11-07] 'THREE-REGIME SCOREBOARD: NO KILL' only.
        if re.search(r'THREE-REGIME SCOREBOARD: (NO KILL|EXIT CONDITION MET)', t) and (best is None or os.path.getmtime(f) > os.path.getmtime(best)): best = f
    return best
def word(n): return ['none', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine'][n] if n < 10 else str(n)
def rows(done):
    t = open(done, encoding='utf-8', errors='replace').read()
    lr = {k: dict(re.findall(r'(R0|MCE|HY) (PASS|\d+ FAIL)', re.search(r'^\s+%s\s+(.*)$' % k, t, re.M).group(1))) for k in ('LR1', 'LR2', 'LR3', 'LR4')}
    nf = lambda v: 0 if v == 'PASS' else int(v.split()[0])
    lr12 = ['pass' if nf(lr['LR1'][r]) + nf(lr['LR2'][r]) == 0 else '%d rows open' % (nf(lr['LR1'][r]) + nf(lr['LR2'][r])) for r in REG]
    lr4 = ['pass' if nf(lr['LR4'][r]) == 0 else '%s slow row%s, disclosed' % (word(nf(lr['LR4'][r])), '' if nf(lr['LR4'][r]) == 1 else 's') for r in REG]
    lr3 = ['%d slow-mode row%s' % (nf(lr['LR3'][r]), '' if nf(lr['LR3'][r]) == 1 else 's') if nf(lr['LR3'][r]) else 'pass' for r in REG]
    d1 = 'pass' if re.search(r'^\s+D1: PASS', t, re.M) else 'FAIL'
    d2 = {r: re.search(r'^\s+%s\s+INSIDE\s+(\d+) /\s+(\d+)' % r, t, re.M).groups() for r in REG}
    d2p = {r: len(re.findall(r'⛔ %s\s+eps_' % r, t[t.index("D2' ECONOMIC"):t.index('D3 CLASS SIGN')])) for r in REG}
    d3s = t[t.index('D3 CLASS SIGN'):t.index('D4 REGIME')]
    agree = re.search(r'(\d+) \(cell, regime\) sign tests with a class consensus: (\d+) agree', d3s).groups()
    d3 = {r: len(re.findall(r'^\s+o %s\s+eps_' % r, d3s, re.M)) for r in REG}
    d5 = 'pass' if re.search(r'^\s+D5: PASS', t, re.M) else 'FAIL'
    f = lambda xs: ' & '.join(xs)
    return [
        'D0 exact: population, participation, hours, NAIRU and efficiency (LR1, LR2) & %s \\\\[0.2em]' % f(lr12),
        'D0 exact: permanent inflation-target shift (LR4) & %s \\\\[0.2em]' % f(lr4),
        'D0 exact: temporary shocks (LR3) & %s \\\\[0.2em]' % f(lr3),
        'D1 the standard shock set solves & %s \\\\[0.2em]' % f([d1] * 3),
        'D2 banded cells inside the class band (a disclosure) & %s \\\\[0.2em]' % f(['%s of %s' % d2[r] for r in REG]),
        "D2$'$ no implausible magnitude & %s \\\\[0.2em]" % f(['none' if d2p[r] == 0 else '%s flag%s, disclosed' % (word(d2p[r]), '' if d2p[r] == 1 else 's') for r in REG]),
        'D3 class-consensus signs (%s of %s tests agree) & %s \\\\[0.2em]' % (agree[1], agree[0], f(['%d standing' % d3[r] for r in REG])),
    ], 'D5 correctness walls (solver, identities, exchange-rate sign and phase, balanced growth) & %s \\\\' % f([d5] * 3)
def build(tex, done):
    head, d5 = rows(done)
    i0 = tex.index('\\label{tab:properties_dd_scoreboard}'); i1 = tex.index('\\end{table}', i0); body = tex[i0:i1].split('\n'); out = []; k = 0
    for line in body:
        if ' & ' in line and (re.match(r"^D[0-3]\$?'?\$? ", line) or line.startswith("D2$'$")):
            out.append(head[k]); k += 1
        elif line.startswith('D5 correctness walls') and ' & ' in line:
            out.append(d5)
        else:
            out.append(line)
    assert k == len(head), 'CHECK SB: the table carries %d D0-D3 rows, expected %d' % (k, len(head))
    new = tex[:i0] + '\n'.join(out) + tex[i1:]
    return re.sub(r'\\texttt\{auspac/ledger/[A-Z0-9]+\.done\}', '\\\\texttt{auspac/ledger/%s}' % os.path.basename(done), new)
tex = open(TEX, encoding='utf-8').read(); done = newest_landing()
cited = re.search(r'\\texttt\{auspac/ledger/([A-Z0-9]+\.done)\}', tex).group(1)
new = build(tex, done)
if '--write' in sys.argv:
    open(TEX, 'w', encoding='utf-8').write(new); print('CHECK SB: WROTE the scoreboard rows from %s' % os.path.basename(done))
elif new == tex:
    print('CHECK SB (paper scoreboard): PASS -- the S11 scoreboard regenerates from %s, the newest landing record' % cited)
else:
    print('CHECK SB (paper scoreboard): FAIL -- the paper cites %s; the newest landing record is %s, or its rows differ; run with --write' % (cited, os.path.basename(done))); sys.exit(1)
