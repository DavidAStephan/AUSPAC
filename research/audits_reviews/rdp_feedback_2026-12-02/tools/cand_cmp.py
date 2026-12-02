#!/usr/bin/env python3
"""cand_cmp.py -- reads only. Compare a Tier D variant panel with the record's panel, or a variant's path dump with the record's.
  cells: cand_cmp.py cells <record.csv> <variant.csv> [--certs a,b] [--legs x,y] [--regime R0|MCE] [--min 0.0]
  paths: cand_cmp.py paths <record_paths.txt> <variant_paths.txt> <regime> <cert> <leg> [--block N --vblock M]
A path dump may hold several blocks (one per panel run, record first when the record was computed in that run); a block is the run of
lines up to a repeated (regime, cert, leg) key. --block / --vblock pick the block (0-based; default 0 for the record file, last for the variant).
"""
import csv, sys, re

def cells(rec, var, certs=None, legs=None, regime=None, mn=0.0):
    def load(p):
        d = {}
        for r in csv.DictReader(open(p)):
            if r.get('status', 'ok') not in ('ok', ''):
                d[(r['regime'], r['cert'], r['arm'], r['leg'])] = (None, None, r['status']); continue
            try: d[(r['regime'], r['cert'], r['arm'], r['leg'])] = (float(r['val']), int(float(r['q'])), 'ok')
            except ValueError: d[(r['regime'], r['cert'], r['arm'], r['leg'])] = (None, None, r.get('status'))
        return d
    R, V = load(rec), load(var)
    for k in sorted(R):
        if certs and k[1] not in certs: continue
        if legs and k[3] not in legs: continue
        if regime and k[0] != regime: continue
        rv, rq, _ = R[k]; vv, vq, vs = V.get(k, (None, None, 'absent'))
        if rv is None or vv is None:
            print(f'{k[0]:4s} {k[1]:13s} {k[3]:28s} record {rv} variant {vv} ({vs})'); continue
        ch = (vv - rv) / abs(rv) * 100 if abs(rv) > 1e-12 else float('nan')
        if abs(vv - rv) < mn: continue
        flag = ' SIGN' if rv * vv < 0 else ''
        print(f'{k[0]:4s} {k[1]+("/"+k[2] if k[2] else ""):15s} {k[3]:28s} record {rv:+9.4f} @Q{rq:<4d} variant {vv:+9.4f} @Q{vq:<4d} change {vv-rv:+8.4f} ({ch:+6.1f} %){flag}')

def blocks(p):
    # a block starts again at the file's first key (a panel run writes its certs in a fixed order); a key repeated INSIDE a block
    # (eps_ustar's two arms carry no arm column) is stored with a suffix '#2'
    out, cur, first, prev = [], {}, None, None
    for line in open(p):
        m = re.match(r'^(\S+)\s+(\S+)\s+(\S+)\s+(Q1 .*)$', line.rstrip())
        if not m: continue
        key = (m.group(1), m.group(2), m.group(3))
        if first is None: first = key
        elif key == first and prev != key[:2]:
            out.append(cur); cur = {}
        prev = key[:2]
        k = key
        while k in cur: k = (k[0], k[1] + '#2', k[2])
        cur[k] = dict((int(a), float(b)) for a, b in re.findall(r'Q(\d+) ([+-]?\d+\.\d+)', m.group(4)))
    if cur: out.append(cur)
    return out

def paths(rp, vp, reg, cert, leg, rb=0, vb=-1):
    R = blocks(rp)[rb]; V = blocks(vp)[vb]
    r, v = R[(reg, cert, leg)], V[(reg, cert, leg)]
    qs = sorted(set(r) & set(v))
    print(f'{reg} {cert} {leg}')
    print('  Q      ' + ' '.join(f'{q:>8d}' for q in qs))
    print('  record ' + ' '.join(f'{r[q]:+8.4f}' for q in qs))
    print('  variant' + ' '.join(f'{v[q]:+8.4f}' for q in qs))
    print('  change ' + ' '.join(f'{v[q]-r[q]:+8.4f}' for q in qs))

def lr(nullp, varp, thr=0.002):
    """every LRROW of the variant's R0 report against the null's: a verdict change, or |dQ(T)| above thr (in the row's own unit)"""
    def load(p):
        d = {}
        for line in open(p):
            if not line.strip().startswith('LRROW'): continue
            f = [x.strip() for x in line.strip().split('|')]
            # LRROW | wall | arm | regime | object | unit | required | tol | dev@T/2 | dev@T-40 | dev@T | verdict
            d[(f[2], f[3], f[4])] = (f[5], f[8], f[9], f[10], f[11])
        return d
    N, V = load(nullp), load(varp)
    arms = sorted(set(k[0] for k in V))
    print(f'arms in the variant report: {",".join(arms)}')
    for k in sorted(V):
        if k not in N: print(f'{k} not in the null report'); continue
        u, _, _, nT, nv = N[k]; _, h2, h40, vT, vv = V[k]
        try: d = float(vT) - float(nT)
        except ValueError: d = float('nan')
        if nv.split()[0:1] != vv.split()[0:1] or abs(d) > thr:
            print(f'{k[0]:14s} {k[1]:3s} {k[2]:16s} {u:6s} null Q(T) {nT:>11s} {nv:22s} variant Q(T/2) {h2:>11s} Q(T-40) {h40:>11s} Q(T) {vT:>11s} {vv:22s} dQ(T) {d:+.6f}')

if __name__ == '__main__':
    a = sys.argv[1:]
    def opt(n, d=None):
        return a[a.index(n) + 1] if n in a else d
    if a[0] == 'lr':
        lr(a[1], a[2], float(opt('--thr', 0.002)))
    elif a[0] == 'cells':
        cells(a[1], a[2], (opt('--certs') or '').split(',') if opt('--certs') else None,
              (opt('--legs') or '').split(',') if opt('--legs') else None, opt('--regime'), float(opt('--min', 0)))
    else:
        paths(a[1], a[2], a[3], a[4], a[5], int(opt('--block', 0)), int(opt('--vblock', -1)))
