#!/usr/bin/env python3
"""clause3_knife_edge_control.py -- controls for clause 3's knife-edge rule (row KE2) and, since row
T2.1, for the SCORER'S CLASSIFICATION PATH.

⛔⛔ ROW T2.1 (2026-09-11): THIS FILE PASSED 7/7 WHILE THE RULE IT CONTROLS WAS DEAD CODE. R1 below
drove `clause3_scan._both_negligible` -- the HELPER -- and it returned NOT A KILL on row 3.1's numbers.
The SCORER never asked it: `main()` tested `'INVERTED' in lab => KILL` first, and row 3.1's leg IS
labelled INVERTED. A control that drives a helper certifies the helper (§H trap 1: a control that tests
the easy case is not a control). The PATH cases below drive the classifier with real LABELLED rows, and
a NEGATIVE control shows the pre-T2.1 scorer failing on them -- the defect must be visible, not argued.

  HELPER  R1..R6   the helper on historical numbers (kept: the helper is still the test)
  PATH    P1..P8   classify_t1b + classify_argmax on labelled rows, real where a csv survives
  ARGMAX  A1..A8   the argmax whitelist's boundaries; an unknown label must fail closed
  NEG     N1       the pre-T2.1 scorer (git blob, via revert_replay.old_scorer) must KILL P1
  R7              the floor and KNIFE are read from their single sources, not typed here
  DR1     P7,P9-P12 R14(ii) implemented (R26, §1.-385): the ruled case NOT A KILL, each boundary still KILLS
          N2       the T2.1 scorer (commit a678a4a3) must KILL P7 and P9
          H1       every attempt in revert_replay.ATTEMPTS: kill sets differ ONLY by R14(ii) legs

Run:  python3 auspac/aux/clause3_knife_edge_control.py
"""
import importlib.util, os, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))


def _load(name, fn):
    spec = importlib.util.spec_from_file_location(name, os.path.join(HERE, fn))
    m = importlib.util.module_from_spec(spec)
    argv, sys.argv = sys.argv, [sys.argv[0]]
    spec.loader.exec_module(m)
    sys.argv = argv
    return m


c3 = _load('c3', 'clause3_scan.py')
rr = _load('rr', 'revert_replay.py')
E = 'research/model_build/dd_twin_port/ecb_ladder_2026-09-02/'


def verdict(before, after):
    """HELPER: NOT-A-KILL iff the real helper exempts this 1 -> 0 transition."""
    return 'NOT A KILL' if c3._both_negligible({'auspac_at_cert_peak': str(before)},
                                                {'auspac_at_cert_peak': str(after)}) else 'KILL'


def path(o, n, mod=None):
    """PATH: the scorer's own two classifiers on one leg; (verdict, printed text)."""
    mod = mod or c3
    k = ('eps_x', 'leg_y')
    t = mod.classify_t1b(k, o, n, [])
    a = mod.classify_argmax(k, o, n, [])
    kill = bool((t and t[1]) or (a and a[1]))
    return ('KILL' if kill else 'NOT A KILL'), ' | '.join(x[0] for x in (t, a) if x)


def leg(t1b, lab, auspac, rep, cert, ratio='NaN'):
    return {'t1b_sign_ok': t1b, 't1_label': lab, 'auspac_at_cert_peak': str(auspac), 'reported': str(rep),
            'cert': str(cert), 'auspac_lobe_ratio': str(ratio)}


def real(pre, post, shock, lg):
    O, N = c3.rows(rr.text_of(pre)), c3.rows(rr.text_of(post))
    return O[(shock, lg)], N[(shock, lg)]


ok = True
print('\n=== CLAUSE-3 KNIFE-EDGE AND PATH CONTROLS ===')
print('  floor NEGL = %.6e (negl_floor.m) ; KNIFE = %.2f (equivalence_battery.m) -- never typed here' % (c3.NEGL, c3.KNIFE))
print('  -- HELPER (the test itself, on historical numbers)')
for tag, desc, b, a, want in [
        ('R1', 'row 3.1  eps_g/RER        cert -0.1276', -0.000752, +0.00504448, 'NOT A KILL'),
        ('R2', 'ss1.-324 eps_pop_bar/RER  cert +0.0329', +0.0269, -0.5079, 'KILL'),
        ('R3', 'ss1.-324 eps_ustar/x_pct  cert +0.3032', +0.2649, -0.2961, 'KILL'),
        ('R4', 'row 1.4  eps_s/ih_pct     cert -1.168 ', -0.237, +0.226, 'KILL'),
        ('R5', 'LOOPHOLE material->negl               ', +0.5, -0.001, 'KILL'),
        ('R6', 'LOOPHOLE negl->material               ', -0.001, +0.5, 'KILL')]:
    got = verdict(b, a); good = got == want; ok = ok and good
    print('  %-4s %-38s %+11.6f -> %+11.6f  %-11s (want %-11s) : %s' % (tag, desc, b, a, got, want, good))

print('  -- PATH (the scorer\'s classifiers on LABELLED rows; real rows where a csv survives)')
P1 = real('git:70f08062^', E + 'L54A_evidence/parity/biphasic_legs.csv', 'eps_g', 'real_exchange_rate_pct')
PATHS = [
    ('P1', 'row 3.1 L54A, REAL rows, INVERTED', P1, 'NOT A KILL', None),
    ('P1b', 'row 3.1 L31C, REAL rows, INVERTED',
     real(E + 'biphasic_legs_BEFORE_3_1.csv', E + 'biphasic_legs_AFTER_3_1_L31C.csv', 'eps_g', 'real_exchange_rate_pct'), 'NOT A KILL', None),
    ('P2', 'ss1.-324 eps_pop_bar/RER, REAL L35B',
     real(E + 'biphasic_legs_BEFORE_3_1_3_2_3_3.csv', E + 'L35B_reports/biphasic_legs_L35B.csv', 'eps_pop_bar', 'real_exchange_rate_pct'), 'KILL', None),
    ('P3', 'ss1.-324 eps_ustar/exports, REAL L35B',
     real(E + 'biphasic_legs_BEFORE_3_1_3_2_3_3.csv', E + 'L35B_reports/biphasic_legs_L35B.csv', 'eps_ustar', 'exports_pct'), 'KILL', None),
    ('P4', 'row 1.4 recorded, INVERTED label', (leg('1', '', -0.237, -0.237, -1.168), leg('0', 'INVERTED', 0.226, 0.226, -1.168)), 'KILL', None),
    ('P5', 'LOOPHOLE material->negl, INVERTED', (leg('1', '', 0.5, 0.5, 1), leg('0', 'INVERTED', -0.001, -0.4, 1)), 'KILL', None),
    ('P6', 'LOOPHOLE negl->material, INVERTED', (leg('1', '', 0.001, 0.3, 1), leg('0', 'INVERTED', -0.5, -0.5, 1)), 'KILL', None),
    # ⚖ row DR1 (§1.-385, R26): R14(ii) implemented, so P7 -- KILL through row T2.1 -- is NOT A KILL.
    ('P7', 'R14(ii) case, REAL L34A eps_g/RER',
     real(E + 'biphasic_legs_BEFORE_3_1_3_2.csv', E + 'L34A_reports/biphasic_legs_L34A.csv', 'eps_g', 'real_exchange_rate_pct'), 'NOT A KILL', True),
    ('P8', 'NOT R14(ii): REAL L55A eps_ustar/exports',
     real('git:da0719e0^', E + 'L55A_evidence/biphasic_legs.csv', 'eps_ustar', 'exports_pct'), 'KILL', False),
    # R14(ii)'s BOUNDARIES -- each one step outside the ruled case must still KILL (trap 3: enumerate what is ACCEPTED)
    ('P9', 'R14(ii) exact, synthetic', (leg('1', '', 0.05, -0.05, 0.1), leg('0', '', -0.05, 0.08, 0.1)), 'NOT A KILL', True),
    ('P10', 'P9 but label INVERTED after', (leg('1', '', 0.05, -0.05, 0.1), leg('0', 'INVERTED', -0.05, 0.08, 0.1)), 'KILL', False),
    ('P11', 'P9 but argmax right-signed BEFORE', (leg('1', '', 0.05, 0.05, 0.1), leg('0', '', -0.05, 0.08, 0.1)), 'KILL', False),
    ('P12', 'P9 but argmax flips AWAY', (leg('1', '', 0.05, 0.05, 0.1), leg('0', '', -0.05, -0.08, 0.1)), 'KILL', False),
]
for tag, desc, (o, n), want, flag in PATHS:
    got, text = path(o, n)
    good = got == want and (flag is None or (('R14(ii) MATCH' in text) == flag))
    ok = ok and good
    print('  %-4s %-40s %-11s (want %-11s%s) : %s' % (tag, desc, got, want,
          '' if flag is None else ', R14(ii) flag %s' % ('SHOWN' if flag else 'ABSENT'), good))

print('  -- ARGMAX WHITELIST (enumerate what is ACCEPTED; anything else AWAY kills)')
A6 = real(E + 'biphasic_legs_BEFORE_3_1_3_2.csv', E + 'L34A_reports/biphasic_legs_L34A.csv', 'eps_g', 'exports_pct')
ARG = [
    ('A1', '0->0 INVERTED ratio 0.949', (leg('0', 'INVERTED', -0.01, 0.1, 1), leg('0', 'INVERTED', -0.02, -0.1, 1, 0.949)), 'KILL'),
    ('A2', '0->0 INVERTED ratio 0.950 (FRAGILE)', (leg('0', 'INVERTED', -0.01, 0.1, 1), leg('0', 'INVERTED', -0.02, -0.1, 1, 0.95)), 'NOT A KILL'),
    ('A3', 'UNKNOWN label T1b-ZZ fails closed', (leg('0', '', -0.01, 0.1, 1), leg('0', 'T1b-ZZ', -0.02, -0.1, 1, 0.99)), 'KILL'),
    ('A4', 'T1b-NEGL (row KE1)', (leg('0', '', 0.001, 0.1, 0.004), leg('0', 'T1b-NEGL', -0.001, -0.1, 0.004, 0.99)), 'NOT A KILL'),
    ('A5', 'LOBE-ORDER, t1b 1->1 (3(b))', (leg('1', '', 0.2, 0.1, 1), leg('1', 'LOBE-ORDER', 0.2, -0.3, 1, 0.5)), 'NOT A KILL'),
    ('A6', 'L34A eps_g/exports, REAL (s1.-321)', A6, 'KILL'),
    ('A7', '0->0 INVERTED single-lobe (ratio NaN)', (leg('0', 'INVERTED', -0.01, 0.1, 1), leg('0', 'INVERTED', -0.2, -0.2, 1)), 'KILL'),
    ('A8', 'TOWARD flip is an improvement', (leg('0', 'INVERTED', -0.2, -0.1, 1), leg('0', 'INVERTED', -0.1, 0.1, 1)), 'NOT A KILL'),
]
for tag, desc, (o, n), want in ARG:
    got, _ = path(o, n)
    good = got == want; ok = ok and good
    print('  %-4s %-40s %-11s (want %-11s) : %s' % (tag, desc, got, want, good))

# ---- N1 NEGATIVE: the pre-T2.1 scorer must be SEEN to kill P1 -- else these PATH cases could not see
# the defect T2.1 repairs, and passing them would prove nothing.
old = rr.old_scorer()
hdr = 'shock,leg,t1b_sign_ok,t1_label,auspac_lobe_ratio,auspac_at_cert_peak,cert,reported\n'
def one(r):
    return hdr + 'eps_g,real_exchange_rate_pct,%s,%s,%s,%s,%s,%s\n' % (
        r['t1b_sign_ok'], r['t1_label'], r['auspac_lobe_ratio'], r['auspac_at_cert_peak'], r['cert'], r['reported'])
okills, _ = rr.run_old(old, one(P1[0]), one(P1[1]))
n1 = ('eps_g', 'real_exchange_rate_pct') in okills
ok = ok and n1
print('  %-4s %-40s %-11s (want KILL       ) : %s' % ('N1', 'NEGATIVE: pre-T2.1 scorer on P1', 'KILL' if n1 else 'NOT A KILL', n1))

# ---- N2 NEGATIVE (row DR1): the T2.1 scorer -- the version committed at a678a4a3, before R26 -- must be
# SEEN to kill P7 and P9, else the R14(ii) cases above could not see the change they certify.
T21_REF = 'a678a4a3'
def scorer_at(ref):
    src = subprocess.run(['git', 'show', '%s:auspac/aux/clause3_scan.py' % ref], cwd=REPO, capture_output=True, text=True)
    assert src.returncode == 0, 'cannot read clause3_scan.py at %s' % ref
    body = src.stdout.replace("HERE = os.path.dirname(os.path.abspath(__file__))", "HERE = %r" % HERE)
    assert body != src.stdout, 'could not re-root the scorer at %s' % ref
    tmp = os.path.join(tempfile.mkdtemp(), 'clause3_scan_%s.py' % ref)
    open(tmp, 'w').write(body)
    return rr.load(tmp, 'c3_' + ref)
t21 = scorer_at(T21_REF)
n2 = all(path(o, n, t21)[0] == 'KILL' for tag, _, (o, n), _, _ in PATHS if tag in ('P7', 'P9'))
ok = ok and n2
print('  %-4s %-40s %-11s (want KILL       ) : %s' % ('N2', 'NEGATIVE: T2.1 scorer on P7 and P9', 'KILL' if n2 else 'NOT A KILL', n2))

# ---- H1 HISTORY (row DR1): every historical pair, T2.1 scorer vs this one. The ONLY permitted
# difference is a leg the new scorer classes R14(ii); anything else is silent drift and FAILS.
print('  -- HISTORY: kill sets, T2.1 scorer (%s) vs this scorer, on every attempt in revert_replay.ATTEMPTS' % T21_REF)
h1 = True
for att in rr.ATTEMPTS:
    tag, pre, post = att[0], att[2], att[3]
    if not pre:
        continue
    O, N = c3.rows(rr.text_of(pre)), c3.rows(rr.text_of(post))
    kold = set(t21.scan_pair(O, N, [])['kills']); res = c3.scan_pair(O, N, [])
    knew = set(res['kills'])
    r14 = {k for k, text, _ in res['t1b'] if 'R14(ii) MATCH' in text}
    drift = (kold ^ knew) - r14
    good = not drift and knew <= kold
    h1 = h1 and good
    print('     %-5s kills %d -> %d ; dropped as R14(ii): %s ; still killing: %s ; drift outside R14(ii): %s : %s'
          % (tag, len(kold), len(knew), sorted('%s/%s' % k for k in (kold - knew)) or '-',
             sorted('%s/%s' % k for k in knew) or '-', sorted(drift) or 'none', good))
ok = ok and h1

r7 = abs(c3.NEGL - 1e-2) < 1e-15 and abs(c3.KNIFE - 0.95) < 1e-15 and verdict(+0.5, -0.001) == 'KILL'
ok = ok and r7
print('  %-4s %-40s %s' % ('R7', 'floor 1e-2 & KNIFE 0.95 as parsed; R5 still KILL', r7))
print('\nCLAUSE-3 KNIFE-EDGE AND PATH CONTROLS: %s\n' % ok)
sys.exit(0 if ok else 1)
