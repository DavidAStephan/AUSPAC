#!/usr/bin/env python3
"""check_identity_histories.py -- CHECK H: a RESIDUAL-FREE IDENTITY whose hand-built HISTORY
does not satisfy its own COMPILED EQUATION.

⭑⭑⭑ WHY THIS EXISTS, and it cost a whole session not to have it.
An equation with a `res_*` term can absorb any history: the residual IS the gap. An equation
WITHOUT one cannot. Its history is a second encoding of the same algebra, hand-built in a `.m`
file -- and NOTHING in the battery asserted that the two encodings agree.

⛔ MEASURED, 2026-08-30 (M6 STAGE 8 D3). One term was added to `AU_DLN_C`. Six equations read it
and EVERY ONE is a residual-free identity, with histories hand-built in THREE files -- one of them
`data/build_dbase.m`, which runs BEFORE every block and so cannot read `dbase.AU_DLN_C` at all.
`pilot_gate.m`'s WALL 1 caught it only INDIRECTLY: 46 of 58 walled series degraded from ~1e-10 to
~1e-4 AT ONCE, with NO ATTRIBUTION. Naming the cause took THREE PILOT RUNS (~60 min) plus a
hand-written evaluator. This check prints the same answer in one line, in under two seconds, with
the offending equation named.

⭑ IT IS THE ACCEPTANCE TEST FOR THE `.m`/`.mod` REPLICATION RULE (run-rule 8). The rule says a
`.mod` fix without its `.m` replication costs a battery. This is the cheap test for it.

⚠⚠ STATED LIMIT -- IT READS THE **JOINT** MODEL, NOT THE BLOCKS. A target whose history is built
by `equation.evaluate` against its BLOCK's `.mod` legitimately satisfies the BLOCK law and not the
joint one -- the Zimic split. Those rows are adjudicated ONCE in the pin, against a measurement,
and thereafter ratcheted on MAGNITUDE. This check does not re-derive a block law.

⚠ SECOND STATED LIMIT: a residual below the wall says the history satisfies THIS equation. It says
nothing about whether the equation is the RIGHT one -- that is Check C's question, not this one.

RATCHET, NOT THRESHOLD. `identity_history_pin.txt` carries a verdict per non-clean row, in the
idiom of `zero_loaded_verdicts.txt` / `target_convention_pin.txt`: detection is deliberately
over-inclusive and a legitimately-approximate identity is adjudicated once rather than filtered
heuristically. The guard fires on the NEXT one.

    python3 auspac/aux/check_identity_histories.py
    python3 auspac/aux/check_identity_histories.py --list        # every evaluated row
    python3 auspac/aux/check_identity_histories.py --negative    # must FAIL (see below)

⭐ THE NEGATIVE CONTROL IS A REAL HISTORICAL CASE, NOT A SYNTHETIC ONE. `--negative` perturbs
`AU_DLN_C` in memory by production's rent leg -- `+= au_chi_csup*au_s_crent*diff(AU_YHAT_DW_GAP)`,
no file touched -- and requires the check to FAIL. Verified 2026-08-30 BEFORE item B landed, when
it was literally D3's edit: **7** rows breach (the six consumers AND `AU_DLN_C`'s own definition,
so the check names the ROOT CAUSE above its consumers), `AU_XDD` reproducing the recorded 3.31e-06
at ratio 1.000 and `AU_YHAT_DOM` the recorded 2.68e-04 at ratio 1.002.

⭑ AND IT STILL FIRES AFTER ITEM B LANDED THE LEG -- CHECKED, NOT ASSUMED. Post-B the histories
carry the rent once and the perturbation makes `AU_DLN_C` carry it twice, so the SAME seven rows
break by the SAME one-rent-leg discrepancy (`AU_B_H` 2.724e-04, `AU_XDD` 3.358e-06). The control
was expected to go inert on landing and does not; the mechanism it tests -- a residual-free
identity's history disagreeing with `AU_DLN_C` -- is unchanged. **Do not "fix" it.**
"""
import argparse, os, re, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
AUSPAC = os.path.dirname(HERE)
MOD  = os.path.join(AUSPAC, 'model', 'consumption_joint.mod')
DB   = os.path.join(AUSPAC, 'data',  'dbase_updated.mat')
PIN  = os.path.join(HERE, 'identity_history_pin.txt')

ABS_FLOOR = 1e-10     # worst CLEAN row measured 2.27e-13; D3's smallest breach was 3.31e-06
REL_FLOOR = 1e-11     # bites only on equations whose terms are O(10) or larger
CEIL_SLACK = 2.0      # a pinned magnitude may not more than double before the row re-opens
MOD_AHEAD_S = 600     # build_joint runs seconds AFTER the blocks, so only a REAL gap is a signal

FUNCS = {'log': 'np.log', 'exp': 'np.exp', 'diff': '_diff', 'sqrt': 'np.sqrt'}
TOK = re.compile(r"\s*(\d+\.?\d*(?:[eE][+-]?\d+)?|[A-Za-z_]\w*|\*\*|[-+*/(),])")


# ---------------------------------------------------------------- the .mod
def parse_mod(path):
    lines = open(path).read().split('\n')

    def decl(kw):
        i = lines.index(kw); j = i + 1; out = []
        while lines[j].strip() != ';':
            s = lines[j].strip()
            if s:
                out.extend(s.split())
            j += 1
        return out, j

    endo, _ = decl('var')
    params, pj = decl('parameters')
    exo, _ = decl('varexo')

    pv = {}
    for l in lines[pj + 1:]:
        # ROW DW1 (register §1.-784): a trailing // comment on an assignment line is allowed -- the parser read such a parameter as
        # UNKNOWN, so an identity reading it dropped out of evaluation (the first one was au_dwei_on in AU_UC_H_GAP)
        m = re.match(r'^\s*([A-Za-z_]\w*)\s*=\s*(-?[\d.eE+-]+)\s*;\s*(//.*)?$', l)
        if m:
            pv[m.group(1)] = float(m.group(2))
    # ROW TR (register §1.-1179): a parameter assigned as arithmetic on other parameters (au_tg_res = au_chi_cit_gos + au_chi_roy_vn) was
    # read as UNKNOWN, so the first residual-free identity reading one (AU_TGAIN) dropped out of evaluation. Resolved here, to a fixed point,
    # only where every name on the right is already a known parameter and the expression is plain arithmetic.
    pend = {}
    for l in lines[pj + 1:]:
        if l.strip() == 'model;':
            break
        m = re.match(r'^\s*([A-Za-z_]\w*)\s*=\s*([^;]+);\s*(//.*)?$', l)
        if m and m.group(1) in params and m.group(1) not in pv and re.match(r'^[\w\s.+\-*/()]+$', m.group(2)):
            pend[m.group(1)] = m.group(2)
    moved = True
    while moved and pend:
        moved = False
        for n, e in list(pend.items()):
            names = set(re.findall(r'[A-Za-z_]\w*', re.sub(r'\d+\.?\d*[eE][+-]?\d+', '0', e)))
            if names <= set(pv):
                pv[n] = float(eval(e, {'__builtins__': {}}, {k: pv[k] for k in names})); del pend[n]; moved = True

    mi = lines.index('model;')
    eqs = []; nm = None
    for k, l in enumerate(lines[mi + 1:], start=mi + 2):
        s = l.strip()
        if s == 'end;':
            break
        if not s:
            continue
        if s.startswith('['):
            # ⛔ the lookbehind is load-bearing: `blockname='...'` CONTAINS `name='...'`.
            # Without it every equation is keyed to the empty string (short-inside-long).
            m = re.search(r"(?<![A-Za-z_])name='([^']*)'", s)
            nm = m.group(1) if m else None
            continue
        eqs.append((nm, s.rstrip(';'), k)); nm = None
    return endo, exo, params, pv, eqs


# ---------------------------------------------------------------- the expression
def translate(expr, pv):
    t, i, out, used = [], 0, [], set()
    while i < len(expr):
        m = TOK.match(expr, i)
        if not m:
            raise ValueError('tokenise failed at %r' % expr[i:i + 30])
        t.append(m.group(1)); i = m.end()
    i = 0
    while i < len(t):
        x = t[i]
        if re.match(r'^[A-Za-z_]\w*$', x):
            if x in FUNCS:
                out.append(FUNCS[x]); i += 1; continue
            lag, adv = 0, 1
            if i + 1 < len(t) and t[i + 1] == '(':
                j = i + 2; sign = ''
                if j < len(t) and t[j] in '+-':
                    sign = t[j]; j += 1
                if j < len(t) and re.match(r'^\d+\.?\d*$', t[j]) and j + 1 < len(t) and t[j + 1] == ')':
                    lag = int(sign + t[j].split('.')[0]); adv = j + 2 - i
            if x in pv and lag == 0:
                out.append(repr(pv[x]))
            else:
                out.append('V("%s",%d)' % (x, lag)); used.add(x)
            i += adv; continue
        out.append(x); i += 1
    return ''.join(out), used


def make_env(db, T):
    def V(name, lag):
        a = db[name]
        if lag == 0:
            return a
        out = np.full(T, np.nan)
        if lag < 0:
            out[-lag:] = a[:T + lag]
        else:
            out[:T - lag] = a[lag:]
        return out

    def _diff(x):
        out = np.full(T, np.nan); out[1:] = x[1:] - x[:-1]; return out

    return {'V': V, '_diff': _diff, 'np': np}


# ---------------------------------------------------------------- the dbase
def load_dbase(path):
    import scipy.io as sio
    d = sio.loadmat(path, squeeze_me=True, struct_as_record=False)
    names = [str(x).strip() for x in d['NAMES__']]
    DATA = d['DATA__']
    return {n: DATA[:, i].astype(float) for i, n in enumerate(names)}, DATA.shape[0], str(d['INIT__'])


# ---------------------------------------------------------------- the pin
def read_pin():
    rows = {}
    if not os.path.exists(PIN):
        return rows
    for l in open(PIN):
        l = l.split('#')[0].strip()
        if not l:
            continue
        p = [x.strip() for x in l.split('|')]
        if len(p) < 3:
            continue
        rows[p[1]] = {'verdict': p[0], 'value': p[2], 'reason': p[3] if len(p) > 3 else ''}
    return rows


def evaluate(db, T, eqs, pv):
    """residual stats for every residual-free equation."""
    env = make_env(db, T)
    ev, noeval = [], []
    for nm, eq, ln in eqs:
        if re.search(r'(?<![A-Za-z0-9_])res_', eq):
            continue
        lhs, rhs = eq.split('=', 1)
        cl, ul = translate('(' + lhs + ')', pv)
        cr, ur = translate('(' + rhs + ')', pv)
        absent = sorted(u for u in (ul | ur) if u not in db)
        if absent:
            noeval.append((nm, ln, absent)); continue
        L = eval(cl, env); R = eval(cr, env)
        r = L - R
        fin = np.isfinite(r)
        if not fin.any():
            noeval.append((nm, ln, ['<no finite observation>'])); continue
        idx = np.where(fin)[0]
        scale = max(np.nanmax(np.abs(L)), np.nanmax(np.abs(R)), 1e-300)
        mx = float(np.max(np.abs(r[fin])))
        tail = idx[1:]
        mx_tail = float(np.max(np.abs(r[tail]))) if len(tail) else 0.0
        ev.append({'name': nm, 'line': ln, 'max': mx, 'max_tail': mx_tail,
                   'scale': float(scale), 'n': int(fin.sum()), 'first': int(idx[0])})
    return ev, noeval


def wall_of(scale):
    return max(ABS_FLOOR, REL_FLOOR * scale)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--negative', action='store_true')
    ap.add_argument('--list', action='store_true')
    a = ap.parse_args()

    endo, exo, params, pv, eqs = parse_mod(MOD)
    db, T, init = load_dbase(DB)

    if a.negative:
        dw = db['AU_YHAT_DW_GAP']
        d = np.full(T, np.nan); d[1:] = dw[1:] - dw[:-1]
        db = dict(db)
        db['AU_DLN_C'] = db['AU_DLN_C'] + pv['au_chi_csup'] * pv['au_s_crent'] * d

    ev, noeval = evaluate(db, T, eqs, pv)
    pin = read_pin()
    ok = True

    print("CHECK H -- residual-free identities vs their hand-built histories")
    print("  model %s" % os.path.relpath(MOD, AUSPAC))
    print("  dbase %s   %d obs from %s" % (os.path.relpath(DB, AUSPAC), T, init))
    mm, md = os.path.getmtime(MOD), os.path.getmtime(DB)
    print("  mtimes: .mod %s | dbase %s%s" % (
        __import__('time').strftime('%Y-%m-%d %H:%M', __import__('time').localtime(mm)),
        __import__('time').strftime('%Y-%m-%d %H:%M', __import__('time').localtime(md)),
        "   ⚠ the .mod is %.0f min NEWER than the dbase -- a breach below may be an\n"
        "          UNREPLICATED EDIT (run-rule 8) rather than a defect in the history" % ((mm - md) / 60)
        if mm - md > MOD_AHEAD_S else ""))
    if a.negative:
        print("  ⚠ NEGATIVE CONTROL ACTIVE: D3 replayed in memory on AU_DLN_C")
    print("  %d equations, %d residual-free, %d evaluated, %d not evaluable" %
          (len(eqs), len(ev) + len(noeval), len(ev), len(noeval)))

    # ---------------- H1: clean, or pinned
    print("\n  H1  every evaluated identity is satisfied by its history")
    breach = [e for e in ev if e['max'] > wall_of(e['scale'])]
    new = [e for e in breach if e['name'] not in pin]
    for e in sorted(breach, key=lambda x: -x['max']):
        p = pin.get(e['name'])
        tag = p['verdict'] if p else 'UNPINNED'
        print("      %-9s %-18s max %9.3e  rel %8.2e  (line %d, n=%d)"
              % (tag, e['name'], e['max'], e['max'] / e['scale'], e['line'], e['n']))
    if not breach:
        print("      all %d clean, worst %9.3e" % (len(ev), max((e['max'] for e in ev), default=0.0)))
    if new:
        ok = False
        print("    ✗ %d IDENTITY HISTORY/EQUATION DISAGREEMENT(S) WITH NO VERDICT." % len(new))
        print("      A residual-free identity has nothing to absorb a history that disagrees with it.")
        print("      Adjudicate each in aux/identity_history_pin.txt -- or fix the history.")

    # ---------------- H2: the pinned rows have not degraded
    print("\n  H2  no pinned row has degraded")
    by = {e['name']: e for e in ev}
    h2 = True
    for nm, p in sorted(pin.items()):
        if p['verdict'] == 'NOEVAL':
            continue
        e = by.get(nm)
        if e is None:
            print("      ⚠ %-18s pinned %-10s but no longer evaluated -- stale pin row" % (nm, p['verdict']))
            continue
        if p['verdict'] == 'HEAD':
            w = wall_of(e['scale'])
            good = e['max_tail'] <= w
            h2 &= good
            print("      %-18s HEAD       first obs %9.3e, tail %9.3e vs wall %8.2e  %s"
                  % (nm, e['max'], e['max_tail'], w, 'ok' if good else '✗ DEGRADED BEYOND ITS FIRST OBSERVATION'))
        else:
            try:
                ceil = float(p['value'])
            except ValueError:
                ceil = float('inf')
            good = e['max'] <= ceil * CEIL_SLACK
            h2 &= good
            print("      %-18s %-10s %9.3e vs pinned ceiling %9.3e  %s"
                  % (nm, p['verdict'], e['max'], ceil, 'ok' if good else '✗ WEDGE HAS GROWN'))
    if not pin:
        print("      (pin file empty)")
    ok &= h2

    # ---------------- H3: the not-evaluable set is ratcheted
    print("\n  H3  the not-evaluable set is unchanged")
    pinned_ne = {n for n, p in pin.items() if p['verdict'] == 'NOEVAL'}
    got_ne = {n for n, _, _ in noeval}
    added, gone = sorted(got_ne - pinned_ne), sorted(pinned_ne - got_ne)
    print("      %d not evaluable, %d pinned NOEVAL" % (len(got_ne), len(pinned_ne)))
    for n in added:
        miss = next(m for nm, _, m in noeval if nm == n)
        print("      ✗ NEW  %-24s references %s" % (n, ', '.join(miss[:3])))
    for n in gone:
        print("      ⚠ GONE %-24s pinned NOEVAL but is now evaluated or absent" % n)
    if added:
        ok = False
        print("    ✗ an equation dropped out of evaluation. Either a series left the dbase,")
        print("      or a new equation reads an object no history carries. Both need a verdict.")

    if a.list:
        print("\n  ALL EVALUATED ROWS (worst first)")
        for e in sorted(ev, key=lambda x: -x['max']):
            print("      %-24s %9.3e  rel %8.2e  n=%3d  line %d"
                  % (e['name'], e['max'], e['max'] / e['scale'], e['n'], e['line']))

    print()
    if a.negative:
        print("CHECK H NEGATIVE CONTROL: " +
              ("⛔ DID NOT FAIL -- the guard is worthless" if ok else "✅ FAILED as required"))
        return 0 if not ok else 1
    print("CHECK H: " + ("PASS" if ok else "FAIL"))
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
