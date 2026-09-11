"""b1_null.py -- the NULL control for a row that must move no scored leg (ROW B1 C3; reused by B1b).

Compares dd_twin/parity/equivalence_legs.csv and biphasic_legs.csv in the working tree against git HEAD (or
against the two files under a directory given as argv[1]), EVERY numeric field of EVERY leg, plus every
verdict/label field. Two bands, both pre-registered in the row:
    PREDICTED  |d| <= 1e-9
    FLOOR      |d| <= 2.0e-05 * max(1, |value|)   -- the dynatol.f jitter, §1.-305's RETRACTION (I-C)
Beyond the floor, or any changed verdict/label, is NOT a null.
"""
import csv, io, os, subprocess, sys

FILES = ['dd_twin/parity/equivalence_legs.csv', 'dd_twin/parity/biphasic_legs.csv']
PRED, FLOOR = 1e-9, 2.0e-05


def load(path, ref):
    if ref is None:
        txt = subprocess.check_output(['git', 'show', 'HEAD:' + path], text=True)
    else:
        txt = open(os.path.join(ref, os.path.basename(path))).read()
    rows = list(csv.DictReader(io.StringIO(txt)))
    return rows


def fnum(x):
    try:
        return float(x)
    except (TypeError, ValueError):
        return None


def main():
    ref = sys.argv[1] if len(sys.argv) > 1 else None
    worst = 0.0; worst_at = ''; over_pred = 0; over_floor = 0; txtch = 0; n = 0
    for f in FILES:
        old = load(f, ref); new = list(csv.DictReader(open(f)))
        assert len(old) == len(new), f'{f}: row count {len(old)} -> {len(new)}'
        keys = [k for k in old[0].keys()]
        for o, w in zip(old, new):
            ident = '/'.join(str(o.get(k, '')) for k in ('shock', 'leg') if k in o)
            assert ident == '/'.join(str(w.get(k, '')) for k in ('shock', 'leg') if k in w), f'{f}: row order moved at {ident}'
            for k in keys:
                a, b = fnum(o[k]), fnum(w[k])
                if a is None or b is None:
                    if o[k] != w[k]:
                        txtch += 1; print(f'  TEXT CHANGED {f} {ident} {k}: {o[k]!r} -> {w[k]!r}')
                    continue
                n += 1
                d = abs(a - b)
                if d > worst:
                    worst, worst_at = d, f'{os.path.basename(f)} {ident} {k} ({a!r} -> {b!r})'
                if d > PRED:
                    over_pred += 1
                if d > FLOOR * max(1.0, abs(a)):
                    over_floor += 1; print(f'  ⛔ BEYOND FLOOR {f} {ident} {k}: {a!r} -> {b!r}')
    print(f'NULL CONTROL vs {"HEAD" if ref is None else ref}: {n} numeric fields; worst |d| = {worst:.3e} at {worst_at}')
    print(f'  above the predicted 1e-9: {over_pred} ; beyond the 2.0e-05 floor: {over_floor} ; text/verdict changes: {txtch}')
    ok = over_floor == 0 and txtch == 0
    print('NULL: ' + ('HOLDS' + (' (P3 as predicted)' if over_pred == 0 else ' (inside the floor, P3 FALSIFIED)') if ok else 'BROKEN'))
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
