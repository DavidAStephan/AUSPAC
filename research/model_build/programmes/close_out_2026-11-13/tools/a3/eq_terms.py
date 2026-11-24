#!/usr/bin/env python3
"""eq_terms.py -- evaluate one equation of the joint model TERM BY TERM on a dumped path (tools/a3/rest_dump_probe.m).
    python3 eq_terms.py <dump dir> <joint .mod> <equation name> [quarter ...]
The equation is read from the .mod by its [name='...'] tag; its right-hand side is split into top-level additive terms; each term (and the
left-hand side) is evaluated at the quarters asked for (default 400). The last line is the identity check: LHS minus the sum of the terms.
Handles lags NAME(-k), diff(), log(), exp(). A read: it changes nothing."""
import csv, math, re, sys

def load(d):
    rows = list(csv.reader(open(d + '/path.csv')))
    hdr = rows[0][1:]; q = [int(r[0]) for r in rows[1:]]
    col = {n: [float(x) if x not in ('NaN', 'nan', '') else float('nan') for x in (r[i + 1] for r in rows[1:])] for i, n in enumerate(hdr)}
    par = {r[0]: float(r[1]) for r in csv.reader(open(d + '/params.csv'))}
    return q, col, par

def equation(mod, name):
    t = open(mod, encoding='utf-8').read()
    m = re.search(r"\[[^\]\n]*name='%s'[^\]\n]*\]\s*\n\s*(.*?);" % re.escape(name), t, re.S)
    assert m, 'no equation tagged %s' % name
    lhs, rhs = m.group(1).split('=', 1)
    return lhs.strip(), rhs.strip()

def split_terms(s):
    out, depth, cur = [], 0, ''
    for i, ch in enumerate(s):
        if ch == '(': depth += 1
        elif ch == ')': depth -= 1
        if ch in '+-' and depth == 0 and cur.strip() and cur.rstrip()[-1] not in '*/^(eE':
            out.append(cur.strip()); cur = ch
        else: cur += ch
    if cur.strip(): out.append(cur.strip())
    return out

def to_py(s, col, par):
    """rewrite a Dynare expression as a Python expression in the free variable t"""
    out, i = '', 0
    while i < len(s):
        m = re.match(r'[A-Za-z_][A-Za-z_0-9]*', s[i:])
        if not m: out += '**' if s[i] == '^' else s[i]; i += 1; continue
        w = m.group(0); j = i + len(w)
        if w == 'diff':
            assert s[j] == '('; k, depth = j, 0
            while True:
                if s[k] == '(': depth += 1
                elif s[k] == ')':
                    depth -= 1
                    if depth == 0: break
                k += 1
            out += '_d(lambda t: (%s))(t)' % to_py(s[j + 1:k], col, par); i = k + 1; continue
        if w in ('log', 'exp'): out += 'math.' + w; i = j; continue
        if w in col:
            lg = re.match(r'\((-?\d+)\)', s[j:])
            if lg: out += '_v("%s", t%+d)' % (w, int(lg.group(1))); i = j + len(lg.group(0))
            else:  out += '_v("%s", t)' % w; i = j
            continue
        if w in par: out += repr(par[w]); i = j; continue
        raise SystemExit('unknown name %s' % w)
    return out

def main():
    d, mod, name = sys.argv[1:4]; qs = [int(x) for x in sys.argv[4:]] or [400]
    q, col, par = load(d); ix = {v: i for i, v in enumerate(q)}
    _v = lambda n, t: col[n][ix[t]]
    _d = lambda f: (lambda t: f(t) - f(t - 1))
    lhs, rhs = equation(mod, name); env = {'_v': _v, '_d': _d, 'math': math}
    terms = split_terms(rhs)
    print('%s  [%s]' % (name, lhs)); print('%-90s' % 'term' + ''.join('%16s' % ('Q%d' % t) for t in qs))
    tot = [0.0] * len(qs)
    for tm in terms:
        f = eval('lambda t: ' + to_py(tm, col, par), env); vals = [f(t) for t in qs]
        tot = [a + b for a, b in zip(tot, vals)]
        print('%-90s' % (tm[:88]) + ''.join('%+16.8f' % v for v in vals))
    f = eval('lambda t: ' + to_py(lhs, col, par), env); lv = [f(t) for t in qs]
    print('%-90s' % 'LEFT-HAND SIDE' + ''.join('%+16.8f' % v for v in lv))
    print('%-90s' % 'LHS - sum of terms (identity check)' + ''.join('%+16.2e' % (a - b) for a, b in zip(lv, tot)))

main()
