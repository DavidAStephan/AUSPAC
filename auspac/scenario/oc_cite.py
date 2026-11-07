#!/usr/bin/env python3
"""oc_cite.py -- the T3 trim for the optimal-control PHASE reports (ruling R417, register §1.-1145; auspac/BATTERY_TIERS.md §4; Check SCN S6).

WHY. The seven PHASE_OC_* reports are record-class (Check SCN S6): every phase close moved the record and forced all seven to be re-solved
(about 85 of the PHASE set's 140 min), whatever had changed. R417: re-solve them only when what they depend on moved; otherwise CITE them,
and say so in the report.

WHAT AN OPTIMAL-CONTROL RESULT DEPENDS ON, and so what a citation must show unchanged:
  (1) its inputs: the spec and the tool code (optcontrol_run.m, fwd_setup.m, condition_legs.m, condition_path.m, condition_path_fwd.m);
  (2) the model's transmission IN ITS REGIME: every class-table cell of that regime (auspac/probes/class_table_report.txt, check_three_regime's
      parser) within max(0.01, 2 % of the snapshot value) -- the plan is driven by the multipliers, and the whole table is checked, not only eps_i,
      because the SCN variants plan around a scenario of another family;
  (3) for an R0 report, the forecast of record it plans around: its baseline loss targets (AU_PI_AU, AU_U_GAP, AU_I_AU within 0.02; AU_Y_GAP,
      FRACTION, within 0.0002) over its first H quarters, against the LANDING example EXAMPLE_policy_rate's baseline.csv (the same baseline
      options, asserted; that report is re-run on the live model at every landing, Check SCN S3 live class). Forward reports publish deviations
      from their own no-shock path (R9-P), so (2) is their test.
A report that fails any test is RE-SOLVED. A cited report keeps its own 'model sha1' line (the model it was solved on) and gains a CITED line
naming the record it is cited on; its DISCLOSURES block is re-stamped from DISCLOSURES.txt (Check SCN S8 stays exact).

Usage (repo root):  oc_cite.py snapshot            after the PHASE_OC reports were re-solved on the record (writes out/<name>/citation_snapshot.json)
                    oc_cite.py check  [<name> ...] prints CITABLE / RESOLVE per report; exit 0
                    oc_cite.py cite <TAG> <rec12>  cites every CITABLE report on the record <rec12>; prints the RESOLVE list for the driver
                    oc_cite.py --selftest          the controls"""
import csv, glob, hashlib, importlib.util, json, os, re, sys

R = os.getcwd(); SC = os.path.join(R, 'auspac', 'scenario')
CODE = ['optcontrol_run.m', 'fwd_setup.m', 'condition_legs.m', 'condition_path.m', 'condition_path_fwd.m']
REG = {'R0': 'R0', 'MCE': 'PF', 'HY': 'HY'}
TARGETS = {'AU_PI_AU': 0.02, 'AU_U_GAP': 0.02, 'AU_I_AU': 0.02, 'AU_Y_GAP': 0.0002}
BASE_OPTS = ('regime', 'res_carry', 'trend', 'beliefs')
ABS_TOL, REL_TOL = 0.01, 0.02


def sha(path): return hashlib.sha1(open(path, 'rb').read()).hexdigest()


def live_blob():
    b = open(os.path.join(R, 'auspac', 'model', 'consumption_joint.mod'), 'rb').read()
    return hashlib.sha1(b'blob %d\x00' % len(b) + b).hexdigest()   # git hash-object, the 'model sha1' the reports print


def fingerprint(spec_path):
    return {os.path.basename(p): sha(p) for p in [spec_path] + [os.path.join(SC, c) for c in CODE]}


def class_cells(regime, text=None):
    spec = importlib.util.spec_from_file_location('ctr', os.path.join(R, 'auspac', 'aux', 'check_three_regime.py')); m = importlib.util.module_from_spec(spec)
    ax = os.path.join(R, 'auspac', 'aux')
    if ax not in sys.path: sys.path.insert(0, ax)   # check_three_regime imports its sibling guards
    argv = sys.argv; sys.argv = ['check_three_regime.py', '--parse-only']
    try: spec.loader.exec_module(m)
    except SystemExit: pass
    finally: sys.argv = argv
    t = m.parse_table(text if text is not None else open(os.path.join(R, 'auspac', 'probes', 'class_table_report.txt')).read())
    col = REG[regime]
    return {'%s|%s' % k: v[col][0] for k, v in t.items() if isinstance(v.get(col), tuple) and v[col][0] is not None}


def baseline_targets(path, H):
    rows = list(csv.DictReader(open(path)))[:H]
    return {v: [float(r[v]) for r in rows] for v in TARGETS if rows and v in rows[0]}


def specs():
    for p in sorted(glob.glob(os.path.join(SC, 'specs', 'PHASE_OC_*.json'))):
        yield p, json.load(open(p))


def snapshot():
    n = 0
    for p, s in specs():
        out = os.path.join(SC, 'out', s['name']); rp = os.path.join(out, 'report.txt')
        if not os.path.exists(rp): print('  %-32s no report -- not snapshotted' % s['name']); continue
        m = re.search(r'model sha1 ([0-9a-f]{40})', open(rp).read())
        if not (m and m.group(1) == live_blob()):   # the snapshot's class table and baseline are the LIVE model's: the report must be solved on it
            print('  %-32s NOT snapshotted: solved on %s, the live model is %s (re-solve first)' % (s['name'], m.group(1)[:12] if m else '?', live_blob()[:12])); continue
        snap = {'name': s['name'], 'model_sha1': m.group(1) if m else None, 'regime': s['regime'], 'fingerprint': fingerprint(p),
                'cells': class_cells(s['regime'])}
        if s['regime'] == 'R0':
            # the forecast of record as the LANDING example records it (model-variable columns, the same options), taken on the SAME model the
            # report was solved on -- the report's own baseline.csv uses published columns (cash_rate_ann, ...), not comparable unit for unit
            ls = json.load(open(os.path.join(SC, 'specs', 'EXAMPLE_policy_rate.json'))); le = os.path.join(SC, 'out', ls['name'])
            lm = re.search(r'model sha1 ([0-9a-f]{40})', open(os.path.join(le, 'report.txt')).read())
            if not (m and lm and lm.group(1) == m.group(1)):
                print('  %-32s NOT snapshotted: %s is not on the model this report was solved on' % (s['name'], ls['name'])); continue
            snap['H'] = int(s.get('H', 20)); snap['baseline'] = baseline_targets(os.path.join(le, 'baseline.csv'), snap['H'])
        json.dump(snap, open(os.path.join(out, 'citation_snapshot.json'), 'w'), indent=1, sort_keys=True); n += 1
        print('  %-32s snapshot on model %s, %d cells' % (s['name'], (snap['model_sha1'] or '?')[:12], len(snap['cells'])))
    print('OC CITE SNAPSHOT: %d report(s)' % n)


def check_one(p, s, cells=None, live_base=None, live_spec=None):
    sp = os.path.join(SC, 'out', s['name'], 'citation_snapshot.json')
    if not os.path.exists(sp): return False, 'no citation snapshot (re-solve, then snapshot)'
    snap = json.load(open(sp))
    if snap['fingerprint'] != fingerprint(p):
        return False, 'inputs changed: ' + ', '.join(k for k in snap['fingerprint'] if snap['fingerprint'][k] != fingerprint(p).get(k))
    cells = cells if cells is not None else class_cells(s['regime'])
    worst = (0.0, None)
    for k, v0 in snap['cells'].items():
        if k not in cells: return False, 'class cell %s absent now' % k
        tol = max(ABS_TOL, REL_TOL*abs(v0)); r = abs(cells[k] - v0)/tol
        if r > worst[0]: worst = (r, (k, v0, cells[k], tol))
    if worst[0] > 1: return False, 'transmission moved: %s %+.4f -> %+.4f (tol %.4f)' % worst[1]
    msg = 'class table within tolerance (worst |d|/tol %.2f)' % worst[0]
    if s['regime'] == 'R0':
        lp = live_spec or os.path.join(SC, 'specs', 'EXAMPLE_policy_rate.json'); ls = json.load(open(lp))
        bad = [o for o in BASE_OPTS if ls.get(o) != s.get(o)]
        if bad: return False, 'the live baseline example differs in %s' % bad
        lb = live_base if live_base is not None else baseline_targets(os.path.join(SC, 'out', ls['name'], 'baseline.csv'), snap['H'])
        for v, tol in TARGETS.items():
            a, b = snap['baseline'].get(v), lb.get(v)
            if a is None or b is None or len(b) < len(a): return False, 'baseline target %s unavailable' % v
            d = max(abs(x - y) for x, y in zip(a, b))
            if d > tol: return False, 'the forecast of record moved: %s max |d| %.4f > %.4f over %d q' % (v, d, tol, len(a))
        msg += '; baseline loss targets within tolerance'
    return True, msg


def check(names=None):
    res = {}
    for p, s in specs():
        if names and s['name'] not in names: continue
        ok, why = check_one(p, s); res[s['name']] = ok
        print('  %-32s %-8s %s' % (s['name'], 'CITABLE' if ok else 'RESOLVE', why))
    return res


def restamp(rp, tag, rec12):
    t = open(rp).read(); dl = [l.rstrip('\n') for l in open(os.path.join(SC, 'DISCLOSURES.txt')) if re.match(r'^\d+\. ', l)]
    i = t.find('DISCLOSURES (auspac/scenario/DISCLOSURES.txt')
    if i < 0: raise SystemExit('oc_cite: %s has no DISCLOSURES block' % rp)
    head = t[:i]; first = t[i:].split('\n', 1)[0]
    head = re.sub(r'(?m)^CITED .*\n', '', head)
    lines = head.split('\n', 2)
    cited = 'CITED at T3 %s on the record %s (oc_cite.py, R417): solved on the model in the line above; inputs unchanged and the transmission within tolerance; disclosures re-stamped' % (tag, rec12)
    open(rp, 'w').write(lines[0] + '\n' + lines[1] + '\n' + cited + '\n' + lines[2] + first + '\n' + '\n'.join(dl) + '\n')


def cite(tag, rec12):
    res = check(); n = 0
    for p, s in specs():
        if res.get(s['name']): restamp(os.path.join(SC, 'out', s['name'], 'report.txt'), tag, rec12); n += 1
    print('OC CITE %s: %d cited, RESOLVE %s' % (tag, n, ','.join(k for k, v in res.items() if not v) or 'none'))


def selftest():
    p, s = next((p, s) for p, s in specs() if s['regime'] == 'R0'); ok = True
    snap_path = os.path.join(SC, 'out', s['name'], 'citation_snapshot.json'); had = os.path.exists(snap_path); keep = open(snap_path).read() if had else None
    try:
        snap = {'name': s['name'], 'model_sha1': 'x', 'regime': 'R0', 'fingerprint': fingerprint(p), 'cells': class_cells('R0'), 'H': 20,
                'baseline': baseline_targets(os.path.join(SC, 'out', 'EXAMPLE_policy_rate', 'baseline.csv'), 20)}
        json.dump(snap, open(snap_path, 'w'))
        cells = dict(snap['cells']); base = {k: list(v) for k, v in snap['baseline'].items()}
        def case(name, want, **kw):
            nonlocal ok
            got, why = check_one(p, s, **kw); hit = got == want; ok &= hit
            print('  %-50s %-8s %s' % (name, 'CITABLE' if got else 'RESOLVE', 'ok' if hit else 'WRONG: ' + why))
        case('unchanged snapshot', True, cells=cells, live_base=base)
        c2 = dict(cells); k = next(iter(c2)); c2[k] += max(ABS_TOL, REL_TOL*abs(c2[k]))*1.5
        case('NEG one class cell moved 1.5 tol', False, cells=c2, live_base=base)
        b2 = {k: list(v) for k, v in base.items()}; b2['AU_PI_AU'][5] += 0.03
        case('NEG the forecast of record moved (inflation +0.03)', False, cells=cells, live_base=b2)
        snap['fingerprint']['optcontrol_run.m'] = '0'*40; json.dump(snap, open(snap_path, 'w'))
        case('NEG the tool code changed', False, cells=cells, live_base=base)
    finally:
        if had: open(snap_path, 'w').write(keep)
        elif os.path.exists(snap_path): os.remove(snap_path)
    print('SELFTEST %s' % ('PASS' if ok else 'FAIL')); return 0 if ok else 1


if __name__ == '__main__':
    a = sys.argv[1:]
    if a[:1] == ['snapshot']: snapshot()
    elif a[:1] == ['check']: check(a[1:] or None)
    elif a[:1] == ['cite']: cite(a[1], a[2])
    elif a[:1] == ['--selftest']: sys.exit(selftest())
    else: print(__doc__); sys.exit(2)
