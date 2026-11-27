#!/usr/bin/env python3
"""nu_table.py <report.txt> [<report.txt> ...] -- PROGRAMME SW, stage S8: one compact table per arm from nu_solve.m reports (the nominal UIP
against the model of record). For each arm and report: the real exchange rate at Q1, Q4, Q8, Q20 and its window mean (the settled window,
T-40..T-10), the nominal rate at the window, the spread / inflation / u gap at the window (internal balance), the price level at the window and
the cumulated u gap at the last printed quarter (repayment), NFA at the window and its move over it (external balance). A read."""
import re, sys

COLS = ['RER (S_GAP+S_BAR)', 'nominal rate AU_E_L', 'spread i - i*', 'inflation gap', 'u gap', 'price level (CPI)', 'NFA', 'GDP']


def parse(path):
    txt = open(path, encoding='utf-8').read(); head = txt.splitlines()[0]
    arms = {}
    for blk in re.split(r'\n== ', txt)[1:]:
        lines = blk.splitlines(); name, status = lines[0].split(' | ')[0], lines[0].split(' | ')[1]
        rows = {}; qs = []
        for ln in lines[1:]:
            if ln.startswith('variable'):
                qs = [int(q[1:]) for q in ln.split('|')[0].split()[1:]]
                continue
            m = re.match(r'^(.{22})(.*)$', ln)
            if not m or not qs or ln.startswith(('UIP check', 'NU SOLVE')): continue
            lab = m.group(1).strip(); parts = m.group(2).split('|')
            vals = [float(v) for v in parts[0].split()]
            win = [float(v) for v in parts[1].split()] if len(parts) > 1 else [float('nan')] * 2
            rows[lab] = (dict(zip(qs, vals)), win)
        arms[name] = (status, rows, qs)
    return head, arms


reps = [parse(p) for p in sys.argv[1:]]
tags = ['%s %s T%s' % re.search(r'mode (\w+(?: \w+)?) \| (\w+) \| T (\d+)', h).groups() for h, _ in reps]
# two reports with the same mode/regime/T (e.g. S8's x1 run and S10's wealth x3 run) are told apart by file name
labs = [t + (' [%s]' % re.sub(r'\.txt$', '', p.split('/')[-1]) if tags.count(t) > 1 else '') for t, p in zip(tags, sys.argv[1:])]
names = []
for _, arms in reps:
    for a in arms:
        if a not in names: names.append(a)
for a in names:
    print('\n### %s' % a)
    print('| run | RER Q1 | Q4 | Q8 | Q20 | RER window | nominal window | spread | inflation | u gap | price level | SUM u gap (last Q) | NFA window (move) | GDP window |')
    print('|---|---|---|---|---|---|---|---|---|---|---|---|---|---|')
    for (head, arms), lab in zip(reps, labs):
        if a not in arms: continue
        status, rows, qs = arms[a]
        if status != 'SOLVED': print('| %s | %s |' % (lab, status)); continue
        r = rows['RER (S_GAP+S_BAR)'][0]; g = lambda k: rows[k][1][0]
        su = rows.get('SUM u gap', ({qs[-1]: float('nan')}, None))[0]
        print('| %s | %+.2f | %+.2f | %+.2f | %+.2f | %+.2f | %+.2f | %+.3f | %+.3f | %+.3f | %+.2f | %+.2f | %+.1f (%+.1f) | %+.2f |' % (
            lab, r.get(1, float('nan')), r.get(4, float('nan')), r.get(8, float('nan')), r.get(20, float('nan')), g('RER (S_GAP+S_BAR)'),
            g('nominal rate AU_E_L'), g('spread i - i*'), g('inflation gap'), g('u gap'), g('price level (CPI)'), su[max(su)],
            g('NFA'), rows['NFA'][1][1], g('GDP')))
