#!/usr/bin/env python3
"""ir_paths.py -- MATLAB-free reader of the comparator auspac CSV (IR0.3 tool 1, WORKFLOW_IRF_ISSUES.md §2).

One path = arm (CSV `source_ref`) x regime (CSV `variant`: R0/HY/MCE) x variable x unit, indexed by h = 0..99
(CSV column `h`; `horizon_q` = h + 1). Every number is a deviation from that regime's own no-shock path (R9-P).

  ir_paths.py get   ARM REGIME VAR [--unit U] [--h 0,4,8]     one path (all h, or the listed h)
  ir_paths.py lobes ARM REGIME [VAR ...] [--unit U] [--tol T]  lead lobe, trough, peak, sign changes, h=40/99
  ir_paths.py list  [ARM]                                      arms, or the variables/units of one arm
  common: --csv PATH (default: research/comparators/comparator_overlays_2026-09-29/auspac_ddform.csv)

⚠ REFUSES an ambiguous lookup. `inflation_cpi`, `inflation_gdp_deflator` and `other_wage_inflation` carry TWO units per
horizon (`pct_yoy_pp`, `pp_ann`); a lookup without --unit on such a variable exits 2 rather than pick one (FINDINGS "Units").
It also refuses if one (arm, regime, var, unit, h) key carries two different values in the file.

The parsed index is cached in tools/_cache/ keyed on the CSV's path, size and mtime, so a regenerated CSV is re-read.
"""
import argparse, csv, hashlib, math, os, pickle, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..'))
DEFAULT_CSV = os.path.join(ROOT, 'research', 'comparators/comparator_overlays_2026-09-29', 'auspac_ddform.csv')
CACHE = os.path.join(HERE, '_cache')
H_SHOW = (0, 1, 2, 4, 8, 12, 16, 20, 30, 40, 99)


class Refuse(Exception):
    pass


def load(path):
    st = os.stat(path)
    key = hashlib.sha1(f"{os.path.abspath(path)}|{st.st_size}|{st.st_mtime_ns}".encode()).hexdigest()[:16]
    cp = os.path.join(CACHE, f'idx_{key}.pkl')
    if os.path.exists(cp):
        with open(cp, 'rb') as f:
            return pickle.load(f)
    idx, units, dup = {}, {}, []
    with open(path, newline='') as f:
        for r in csv.DictReader(f):
            k = (r['source_ref'], r['variant'], r['variable'], r['unit'])
            h = int(r['h'])
            if int(r['horizon_q']) != h + 1:
                raise Refuse(f"row with h={h} but horizon_q={r['horizon_q']}: the h convention is not what this tool assumes")
            v = float(r['value'])
            p = idx.setdefault(k, {})
            if h in p and p[h] != v:
                dup.append((k, h, p[h], v))
            p[h] = v
            units.setdefault((r['source_ref'], r['variable']), set()).add(r['unit'])
    out = {'idx': idx, 'units': units, 'dup': dup, 'csv': os.path.abspath(path), 'mtime': st.st_mtime}
    os.makedirs(CACHE, exist_ok=True)
    with open(cp, 'wb') as f:
        pickle.dump(out, f)
    return out


def path_of(D, arm, reg, var, unit=None):
    us = D['units'].get((arm, var))
    if not us:
        raise Refuse(f"no variable '{var}' on arm '{arm}'")
    if unit is None:
        if len(us) > 1:
            raise Refuse(f"'{var}' carries {len(us)} units {sorted(us)} on '{arm}': pass --unit (refusing an ambiguous lookup)")
        unit = next(iter(us))
    k = (arm, reg, var, unit)
    if k not in D['idx']:
        raise Refuse(f"no path for {k}")
    bad = [d for d in D['dup'] if d[0] == k]
    if bad:
        raise Refuse(f"{k} carries conflicting duplicate values at h={[b[1] for b in bad][:5]}")
    p = D['idx'][k]
    H = max(p) + 1
    if sorted(p) != list(range(H)):
        raise Refuse(f"{k} has gaps in h")
    return unit, [p[h] for h in range(H)]


def lobes(x, tol):
    """Lead lobe = the first contiguous same-sign run with |x| > tol, and its extremum.
    Sign changes are counted on the sequence with |x| <= tol dropped (a near-zero wiggle is not a lobe)."""
    s = [(h, v) for h, v in enumerate(x) if abs(v) > tol]
    if not s:
        return None
    sg = lambda v: 1 if v > 0 else -1
    lead_sign = sg(s[0][1])
    run = []
    for h, v in enumerate(x):
        if h < s[0][0]:
            continue
        if abs(v) <= tol or sg(v) == lead_sign:
            run.append((h, v))
        else:
            break
    lh, lv = max(run, key=lambda t: abs(t[1]))
    flips = [s[i][0] for i in range(1, len(s)) if sg(s[i][1]) != sg(s[i - 1][1])]
    return dict(lead=(lh, lv), flips=flips)


def fmt(v):
    return f"{v:+.4f}" if abs(v) >= 1e-4 or v == 0 else f"{v:+.2e}"


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('cmd', choices=['get', 'lobes', 'list'])
    ap.add_argument('args', nargs='*')
    ap.add_argument('--unit')
    ap.add_argument('--h', help='comma list of h (0-based)')
    ap.add_argument('--tol', type=float, default=1e-3, help='lobe/sign tolerance, in the variable unit (default 1e-3)')
    ap.add_argument('--csv', default=DEFAULT_CSV)
    a = ap.parse_args(argv)
    try:
        D = load(a.csv)
        print(f"# csv {D['csv']} (mtime {D['mtime']:.0f})")
        if a.cmd == 'list':
            if a.args:
                for (arm, var), us in sorted(D['units'].items()):
                    if arm == a.args[0]:
                        print(f"{var:24s} {sorted(us)}")
            else:
                for arm in sorted({k[0] for k in D['idx']}):
                    print(arm)
            return 0
        if a.cmd == 'get':
            if len(a.args) != 3:
                raise Refuse('get needs ARM REGIME VAR')
            arm, reg, var = a.args
            unit, x = path_of(D, arm, reg, var, a.unit)
            hs = [int(t) for t in a.h.split(',')] if a.h else range(len(x))
            print(f"# {arm} | {reg} | {var} | {unit}")
            for h in hs:
                print(f"h={h:3d}  {fmt(x[h])}")
            return 0
        if a.cmd == 'lobes':
            if len(a.args) < 2:
                raise Refuse('lobes needs ARM REGIME [VAR ...]')
            arm, reg, *vs = a.args
            if not vs:
                vs = sorted({k[2] for k in D['idx'] if k[0] == arm and k[1] == reg})
            print(f"# {arm} | {reg} | tol {a.tol:g} | h shown {list(H_SHOW)}")
            for var in vs:
                us = sorted(D['units'].get((arm, var), []))
                for u in ([a.unit] if a.unit in us else us):
                    _, x = path_of(D, arm, reg, var, u)
                    L = lobes(x, a.tol)
                    mn = min(range(len(x)), key=lambda h: x[h]); mx = max(range(len(x)), key=lambda h: x[h])
                    lead = f"lead {fmt(L['lead'][1])}@{L['lead'][0]}" if L else "lead none"
                    fl = (f"flips@{L['flips'][:6]}{'…' if len(L['flips']) > 6 else ''}" if L and L['flips'] else "flips none")
                    pts = ' '.join(f"{h}:{fmt(x[h])}" for h in H_SHOW if h < len(x))
                    print(f"{var:22s} {u:13s} {lead:18s} min {fmt(x[mn])}@{mn:<3d} max {fmt(x[mx])}@{mx:<3d} {fl}\n"
                          f"{'':36s}{pts}")
            return 0
    except Refuse as e:
        print(f"REFUSED: {e}", file=sys.stderr)
        return 2


if __name__ == '__main__':
    sys.exit(main())
