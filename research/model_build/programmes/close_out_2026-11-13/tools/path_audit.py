#!/usr/bin/env python3
"""path_audit.py -- audit 2 (2026-11-15, programme CO): a mechanical search for drivers that reach a behavioural equation by more
than one route (the class of the income-tax gap, which reached the consumption target four ways before row TX1).

Reads the dynamic Jacobian tools/jac_dump.m wrote (the R0 joint on the no-shock path at one quarter) and Dynare's modfile.json for
each equation's left-hand side. For every equation it forms LONG-RUN coefficients: the owner variable's own lags are moved to the
left, every other variable's lags and leads are summed. Equations are classed
  DEF  a definition (no own lag or lead; it may carry a residual): expanded;
  INT  an accumulation (the own coefficients sum to zero): a leaf;
  BEH  everything else (own dynamics): a leaf when met on the right, a ROOT of the search.
For each ROOT it expands the right-hand side through DEF equations to the leaves and reports every leaf reached by two or more
routes, with each route's chain and coefficient. A CANDIDATE list for reading, not a verdict: two routes are often right (a real rate
is a nominal rate less inflation). Coefficients are raw derivatives (owner units per driver unit), comparable across the routes of
one driver into one root, which is all the search needs.

usage: path_audit.py <audit folder with jac.csv, endo.csv, exo.csv> <modfile.json> [--root NAME] [--min 1e-9] [--same-sign]
"""
import csv, json, re, sys, collections
A = sys.argv[1]; MJ = sys.argv[2]
only = sys.argv[sys.argv.index('--root')+1] if '--root' in sys.argv else None
MIN = float(sys.argv[sys.argv.index('--min')+1]) if '--min' in sys.argv else 1e-9
SAME = '--same-sign' in sys.argv
FRAC = float(sys.argv[sys.argv.index('--frac')+1]) if '--frac' in sys.argv else 0.02
SUMM = '--summary' in sys.argv
endo = [r['name'] for r in csv.DictReader(open(f'{A}/endo.csv'))]
exo = [r['name'] for r in csv.DictReader(open(f'{A}/exo.csv'))]
n = len(endo); idx = {v: i for i, v in enumerate(endo)}
m = json.load(open(MJ)); eqs = m['model']; assert len(eqs) == n, (len(eqs), n)
J = collections.defaultdict(dict)          # J[eq][(kind, var)] = sum over lags
own_lagged = collections.defaultdict(float)
raw = collections.defaultdict(dict)
for r in csv.DictReader(open(f'{A}/jac.csv')):
    e, c, v = int(r['eq'])-1, int(r['col'])-1, float(r['val'])
    if c < 3*n: raw[e][(c % n, c // n)] = v          # (var, 0 lag / 1 current / 2 lead)
    else: J[e][('x', c-3*n)] = v
# owner of each equation: the first endogenous name on the left-hand side with a current-period derivative; then a matching for the rest
tok = re.compile(r'[A-Za-z_][A-Za-z0-9_]*')
owner = {}; taken = set()
for e, q in enumerate(eqs):
    for t in tok.findall(q['lhs']):
        if t in idx and (idx[t], 1) in raw[e] and idx[t] not in taken:
            owner[e] = idx[t]; taken.add(idx[t]); break
free = [e for e in range(n) if e not in owner]
for e in free:                                        # greedy on the largest current-period derivative among untaken variables
    cand = sorted(((abs(v), j) for (j, k), v in raw[e].items() if k == 1 and j not in taken), reverse=True)
    if cand: owner[e] = cand[0][1]; taken.add(cand[0][1])
unowned = [e for e in range(n) if e not in owner]
eq_of = {v: e for e, v in owner.items()}
cls = {}; lr = {}
for e in range(n):
    if e not in owner: continue
    o = owner[e]; s = collections.defaultdict(float)
    for (j, k), v in raw[e].items(): s[j] += v
    own = s.pop(o, 0.0); own_cur = raw[e].get((o, 1), 0.0)
    has_dyn = any((o, k) in raw[e] for k in (0, 2)); has_x = any(k[0] == 'x' for k in J[e])
    if abs(own) < 0.05 * abs(own_cur): cls[o] = 'INT'; lr[o] = {}; continue      # a level that grows on the path leaves a small own sum: 5 %
    lr[o] = {j: -v/own for j, v in s.items() if abs(v) > 0}
    cls[o] = 'BEH' if has_dyn else 'DEF'      # a residual (add factor) does not stop a definition from being expanded
# auxiliary variables (lags, leads, differences of one variable) are transparent: class DEF by construction above
def expand(root):
    """leaves[leaf] = list of (coef, chain)"""
    leaves = collections.defaultdict(list)
    def walk(v, coef, chain, depth):
        for j, c in lr.get(v, {}).items():
            cc = coef*c
            if abs(cc) < MIN: continue
            if j in chain or depth > 12: continue
            if cls.get(j) == 'DEF': walk(j, cc, chain+(j,), depth+1)
            else: leaves[j].append((cc, chain))
    walk(root, 1.0, (root,), 0)
    return leaves
roots = [v for v in range(n) if cls.get(v) in ('BEH', 'INT') or (only and endo[v] == only)]
if only: roots = [idx[only]]
print(f'# path_audit | {n} equations | classes: ' + ', '.join(f'{k} {sum(1 for c in cls.values() if c == k)}' for k in ('DEF', 'BEH', 'INT')) + f' | unowned {len(unowned)}')
nflag = 0
for v in roots:
    if cls.get(v) == 'INT' and not only:
        # an accumulation: expand its flow terms from the raw current-period row instead
        e = eq_of[v]; s = collections.defaultdict(float)
        for (j, k), val in raw[e].items(): s[j] += val
        oc = raw[e].get((v, 1), 1.0); s.pop(v, None); lr[v] = {j: -val/oc for j, val in s.items()}
    L = expand(v)
    out = []
    for leaf, routes0 in L.items():
        merged = collections.defaultdict(float)          # routes that differ only by auxiliary lags are one route
        for c, ch in routes0: merged[tuple(x for x in ch if not endo[x].startswith('AUX_ENDO_L'))] += c
        routes = [(c, ch) for ch, c in merged.items() if abs(c) > MIN]
        if not routes: continue
        big = [r for r in routes if abs(r[0]) >= FRAC*max(abs(x[0]) for x in routes)]
        if len(big) < 2: continue
        signs = {r[0] > 0 for r in big}
        if SAME and max(sum(1 for r in big if r[0] > 0), sum(1 for r in big if r[0] < 0)) < 2: continue   # want two routes of ONE sign
        out.append((leaf, big))
    if not out: continue
    print(f'\n== {endo[v]} [{cls[v]}] (line {eqs[eq_of[v]].get("line", "aux")})')
    for leaf, big in sorted(out, key=lambda t: -len(t[1])):
        nflag += 1
        tot = sum(r[0] for r in big)
        print(f'   {endo[leaf]:28s} [{cls.get(leaf, "?")}] {len(big)} routes, total {tot:+.5g}')
        if SUMM: continue
        for c, ch in sorted(big, key=lambda r: -abs(r[0])):
            print(f'       {c:+.5g}  via ' + ' <- '.join(endo[x] for x in ch[1:]) if len(ch) > 1 else f'       {c:+.5g}  direct')
print(f'\n# {nflag} (root, driver) pairs with two or more routes')
