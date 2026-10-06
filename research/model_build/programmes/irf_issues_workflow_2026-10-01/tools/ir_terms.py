#!/usr/bin/env python3
"""ir_terms.py -- IR0.3 tool 3 (WORKFLOW_IRF_ISSUES.md §2): the EQUATION-TERM DECOMPOSITION, MATLAB-free.

Reads one ir_probe.m dump (levels of every series on the shocked path s1 and the no-shock path s0, same switches, plus the parameter
vector) and, for a named equation of the compiled model (the [name='...'] tag), splits its right-hand side into its TOP-LEVEL additive
terms, evaluates each term on s1 and on s0 (lags/leads by shifting, diff() as x - x(-1)), and prints each term's DEVIATION
contribution by quarter. The LHS deviation, the sum of the terms and the identity residual are printed beside them; the residual is
LHS - sum(terms) on each path separately and must be ~0 (to the solver's tolerance) or the decomposition is not the model's.

  ir_terms.py eq  DUMPDIR ARM REG EQNAME [--h 0,1,2,4,8] [--depth N] [--scale K]
  ir_terms.py dev DUMPDIR ARM REG VAR[,VAR...] [--h ...] [--log]     deviation paths (raw, or 100*dlog with --log)
  ir_terms.py find DUMPDIR ARM REG PATTERN                           equation names / lhs matching a regex

  DUMPDIR = evidence/probe/<tag>/dump; ARM = the dump's arm id; REG = R0 | MCE | HY.
  --depth N   also split a term of the form  param*(a + b - c)  into  param*a, param*b, -param*c, N levels down (default 1)
  --scale K   multiply every printed contribution by K (e.g. 4 for annualised %/q terms; 100 for fraction -> pp)

The equations are read from dd_twin/model/<model>/model/json/modfile-original.json, <model> being the name the dump's _params.csv
records (M_.fname), so a forward-regime dump is decomposed against ITS OWN model's equations.
"""
import argparse, ast, csv, json, math, os, re, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..'))
FUNCS = {'log': np.log, 'exp': np.exp, 'sqrt': np.sqrt, 'abs': np.abs}
H_DEF = '0,1,2,3,4,6,8,12,16,20,30,40'


def load_dump(d, arm, reg, which):
    f = os.path.join(d, f'{arm}_{reg}_{which}.csv')
    with open(f) as fh:
        r = csv.reader(fh); hd = next(r); rows = [list(map(float, x)) for x in r]
    A = np.array(rows)
    h = A[:, 0].astype(int)
    return h, {n: A[:, i] for i, n in enumerate(hd) if i > 0}


def load_params(d, arm, reg):
    P, model = {}, None
    with open(os.path.join(d, f'{arm}_{reg}_params.csv')) as fh:
        for row in csv.DictReader(fh):
            if row['name'] == '__model__':
                model = row['value']
            else:
                P[row['name']] = float(row['value'])
    return model, P


def load_eqs(model):
    f = os.path.join(ROOT, 'dd_twin', 'model', model, 'model', 'json', 'modfile-original.json')
    with open(f) as fh:
        return json.load(fh)['model'], f


def shift(x, k):
    """x(-k) for k > 0 (a lag), x(+k) for k < 0 (a lead); NaN where the dump has no data."""
    y = np.full_like(x, np.nan)
    if k > 0:
        y[k:] = x[:-k]
    elif k < 0:
        y[:k] = x[-k:]
    else:
        y[:] = x
    return y


class Ev:
    def __init__(self, data, P):
        self.D, self.P = data, P

    def __call__(self, node):
        m = getattr(self, 'n_' + type(node).__name__, None)
        if m is None:
            raise ValueError(f'unsupported syntax {ast.dump(node)[:120]}')
        return m(node)

    def n_Expression(self, n): return self(n.body)
    def n_Constant(self, n): return float(n.value)

    def n_Name(self, n):
        if n.id in self.D: return self.D[n.id]
        if n.id in self.P: return self.P[n.id]
        raise KeyError(f"'{n.id}' is neither a series in the dump nor a parameter")

    def n_UnaryOp(self, n):
        v = self(n.operand)
        if isinstance(n.op, ast.USub): return -v
        if isinstance(n.op, ast.UAdd): return v
        raise ValueError('unary op')

    def n_BinOp(self, n):
        a, b = self(n.left), self(n.right)
        o = n.op
        if isinstance(o, ast.Add): return a + b
        if isinstance(o, ast.Sub): return a - b
        if isinstance(o, ast.Mult): return a * b
        if isinstance(o, ast.Div): return a / b
        if isinstance(o, ast.Pow): return a ** b
        raise ValueError('binop')

    def n_Call(self, n):
        f = n.func.id
        if f in FUNCS:
            return FUNCS[f](self(n.args[0]))
        if f == 'diff':
            x = self(n.args[0]); return x - shift(x, 1)
        if f in ('max', 'min'):
            a, b = self(n.args[0]), self(n.args[1]); return np.maximum(a, b) if f == 'max' else np.minimum(a, b)
        # a variable with a lag/lead:  X(-1)  X(1)
        k = ast.literal_eval(n.args[0])
        base = self.D.get(f)
        if base is None:
            raise KeyError(f"lagged '{f}' is not a series in the dump")
        return shift(base, -int(k))


def to_ast(expr):
    return ast.parse(expr.replace('^', '**'), mode='eval').body


def terms(node, sign=1.0, depth=1, P=None):
    """Top-level additive terms as (sign, node). With depth > 1, a product  param * (sum)  is distributed one level further."""
    if isinstance(node, ast.BinOp) and isinstance(node.op, (ast.Add, ast.Sub)):
        s2 = sign if isinstance(node.op, ast.Add) else -sign
        return terms(node.left, sign, depth, P) + terms(node.right, s2, depth, P)
    if isinstance(node, ast.UnaryOp) and isinstance(node.op, ast.USub):
        return terms(node.operand, -sign, depth, P)
    if depth > 1 and isinstance(node, ast.BinOp) and isinstance(node.op, ast.Mult):
        for fac, oth in ((node.left, node.right), (node.right, node.left)):
            if isinstance(fac, (ast.Name, ast.Constant)) and isinstance(oth, ast.BinOp) and isinstance(oth.op, (ast.Add, ast.Sub)):
                inner = terms(oth, 1.0, depth - 1, P)
                return [(sign * s, ast.BinOp(left=fac, op=ast.Mult(), right=t)) for s, t in inner]
    return [(sign, node)]


def label(node, sign):
    t = ast.unparse(node)
    return ('-' if sign < 0 else '+') + ' ' + (t if len(t) <= 70 else t[:67] + '...')


def fmt(v):
    if v is None or (isinstance(v, float) and math.isnan(v)): return '       nan'
    return f'{v:+10.5f}' if abs(v) >= 1e-5 or v == 0 else f'{v:+10.2e}'


def cmd_eq(a):
    h1, D1 = load_dump(a.dump, a.arm, a.reg, 's1')
    h0, D0 = load_dump(a.dump, a.arm, a.reg, 's0')
    assert (h1 == h0).all(), 'shocked and no-shock dumps have different h grids'
    model, P = load_params(a.dump, a.arm, a.reg)
    eqs, jf = load_eqs(model)
    hit = [e for e in eqs if e.get('tags', {}).get('name') == a.name]
    if len(hit) != 1:
        print(f'REFUSED: equation name {a.name!r} matched {len(hit)} equations in {jf}', file=sys.stderr); return 2
    e = hit[0]
    lhs, rhs = to_ast(e['lhs']), to_ast(e['rhs'])
    T = terms(rhs, 1.0, a.depth)
    E1, E0 = Ev(D1, P), Ev(D0, P)
    hs = [int(x) for x in a.h.split(',')]
    ix = {int(v): i for i, v in enumerate(h1)}
    hs = [x for x in hs if x in ix]
    K = a.scale
    print(f'# {a.arm} | {a.reg} | model {model} (line {e.get("line")}) | eq {a.name}\n#   {e["lhs"]} = {e["rhs"]}')
    print(f'# deviation (s1 - s0) of each top-level term{"" if K == 1 else f", x{K:g}"}; h = quarters after impact (0 = impact)')
    print(f'{"term":74s}' + ''.join(f'{"h="+str(x):>11s}' for x in hs))
    L1, L0 = E1(lhs), E0(lhs)
    tot1, tot0 = np.zeros_like(L1), np.zeros_like(L0)
    for s, nd in T:
        v1, v0 = s * E1(nd), s * E0(nd)
        v1 = v1 * np.ones_like(L1); v0 = v0 * np.ones_like(L0)
        tot1 = tot1 + v1; tot0 = tot0 + v0
        dv = (v1 - v0) * K
        print(f'{label(nd, s):74s}' + ''.join(f' {fmt(dv[ix[x]])}' for x in hs))
    dl = (L1 - L0) * K; ds = (tot1 - tot0) * K
    print(f'{"= sum of terms":74s}' + ''.join(f' {fmt(ds[ix[x]])}' for x in hs))
    print(f'{"LHS " + e["lhs"][:66]:74s}' + ''.join(f' {fmt(dl[ix[x]])}' for x in hs))
    g = np.array([v >= 0 for v in h1])
    r1 = np.nanmax(np.abs((L1 - tot1)[g])); r0 = np.nanmax(np.abs((L0 - tot0)[g]))
    nn = int(np.isnan((L1 - tot1)[g]).sum())
    print(f'# identity residual max|LHS - sum| over h >= 0: shocked {r1:.3e}, no-shock {r0:.3e}'
          + (f'  ({nn} h with NaN: a lag/lead beyond the dump)' if nn else ''))
    return 0


def cmd_dev(a):
    h1, D1 = load_dump(a.dump, a.arm, a.reg, 's1')
    _, D0 = load_dump(a.dump, a.arm, a.reg, 's0')
    ix = {int(v): i for i, v in enumerate(h1)}
    hs = [int(x) for x in a.h.split(',') if int(x) in ix]
    print(f'# {a.arm} | {a.reg} | {"100*dlog" if a.log else "raw difference"} (s1 - s0)')
    print(f'{"series":28s}' + ''.join(f'{"h="+str(x):>11s}' for x in hs))
    for v in a.name.split(','):
        if v not in D1:
            print(f'{v:28s} (not in dump)'); continue
        d = 100 * (np.log(D1[v]) - np.log(D0[v])) if a.log else D1[v] - D0[v]
        print(f'{v:28s}' + ''.join(f' {fmt(d[ix[x]])}' for x in hs))
    return 0


def cmd_find(a):
    model, _ = load_params(a.dump, a.arm, a.reg)
    eqs, _ = load_eqs(model)
    rx = re.compile(a.name)
    for e in eqs:
        nm = e.get('tags', {}).get('name', '')
        if rx.search(nm) or rx.search(e['lhs']):
            print(f'{nm:28s} line {e.get("line")}: {e["lhs"]} = {e["rhs"][:140]}')
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('cmd', choices=['eq', 'dev', 'find'])
    ap.add_argument('dump'); ap.add_argument('arm'); ap.add_argument('reg'); ap.add_argument('name')
    ap.add_argument('--h', default=H_DEF)
    ap.add_argument('--depth', type=int, default=1)
    ap.add_argument('--scale', type=float, default=1.0)
    ap.add_argument('--log', action='store_true')
    a = ap.parse_args(argv)
    return {'eq': cmd_eq, 'dev': cmd_dev, 'find': cmd_find}[a.cmd](a)


if __name__ == '__main__':
    sys.exit(main())
