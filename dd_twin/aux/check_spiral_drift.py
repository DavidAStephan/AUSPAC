#!/usr/bin/env python3
"""check_spiral_drift.py -- CHECK SD: R51's spiral-state pin carries a HOST, and nothing tested it.

⚖ RULING R65 (2026-09-16, register §1.-449). This guard is what the principal's filed question
(§1.-446 -- "should R51 carry a dead band for real hosts at the band edge?") was ANSWERED WITH.
The answer to the dead band is NO, and this file is the hardening that pays for the refusal.

⛔⭐⭐⭐ WHY THE DEAD BAND WAS REFUSED, FROM THE INSTRUMENT'S OWN INVENTORY, NOT FROM PRINCIPLE.
The proposal was: a REAL host within 0.01 of a band edge has its state change reported rather
than STOPPED, since two batteries in two days flipped on the same host over a 0.79 % move. Two
measurements killed it:

  1. THE CLASSIFICATION IT WOULD KEY ON NO LONGER EXISTS. The dead band was to apply to REAL
     hosts only, leaving the nominal signature a hard stop. But ladder row 4b-M5 (§1.-293)
     replaced pf_termpe's typed real/nominal rates with each host's OWN trend-half drift, so the
     live p-table prints `cls = OWN` for every host. There is no real/nominal field left to key
     on, and reconstructing one to soften a ratchet is the worst reason to reconstruct anything.

  2. THE MARGIN IS SMALL BECAUSE THE HOST IS GENUINELY NEAR THE EDGE. At L96B the five
     quantity hosts read p = 0.00000, 0.00000, 0.00772, 0.05405 and 0.14793, and the price host
     AU_PQ_NM reads 1.00017. Every host is converged to an appropriate rate -- but AU_IB_NM, at
     0.14793, is 2.7x the next-largest and its pinned history is 0.1166 -> 0.1558 -> 0.1479. That
     is a host creeping along the boundary, which is exactly what pf_phase2_probe's own line
     ("⚠ WATCH THIS MARGIN ... a shrinking one is the early warning that a re-read is due")
     exists to keep visible. A dead band would have suppressed the signal the instrument was
     built to emit. ⭑ The cost the question was filed over -- a battery per flip -- is real, but
     it is the price of the early warning, not evidence against it.

⭐ WHAT THIS GUARD ADDS INSTEAD, and it is a genuine blind spot, not a restatement. R51's
comparator tests the STATE word (PRESENT/ABSENT) and nothing else. The pin's format is
`STATE | host | p | margin`, so the HOST is recorded but never compared. If the most deeply
parked host changed identity -- AU_IB_NM handing the position to AU_PQ_NM, say -- while the
STATE stayed ABSENT, R51 prints "STATE ABSENT MATCHES the pin" and the substitution passes in
silence. A different host at the boundary is a different economics question with the same word
attached to it. THAT is what Check SD tests.

S1  the pin parses, and its live STATE row is well formed.
S2  the most-parked HOST matches the host pinned beside the state (a change is a STOP).
S3  the p TRAJECTORY across the pin's retained superseded rows is printed, so a creep toward
    the band is legible as a TREND rather than as a series of binary flips. Disclosure only.
S4  the knife-edge condition |margin| < KNIFE is DISCLOSED with its trajectory attached.
    ⛔ Disclosure, never a failure: being near the edge is the pathology's early warning, and a
    guard that failed on it would be the dead band by another route.

⛔ WHAT IT CANNOT SEE, stated because a guard that does not name its blind spot is not evidence:
it reads the PIN, not the model. If a battery never runs, the pin never moves and this guard is
silent about a drift that has already happened. It is the companion to R51's live comparator,
never a replacement for it.

  python3 dd_twin/aux/check_spiral_drift.py            # the guard
  python3 dd_twin/aux/check_spiral_drift.py --selftest # the controls, which must FAIL on cue
"""
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PIN = os.path.join(REPO, 'dd_twin', 'aux', 'spiral_state_pin.txt')
REPORT = os.path.join(REPO, 'dd_twin', 'probes', 'pf_phase2_report.txt')

KNIFE = 0.01            # |margin| below this is a knife-edge reading -- DISCLOSED, never failed

LIVE_RE = re.compile(r'^STATE \| (\w+) \| (\S+) \| ([-0-9.eE+]+) \| ([-0-9.eE+]+)\s*$', re.M)
SUP_RE = re.compile(r'^# \[superseded ([^\],]+)[^\]]*\] STATE \| (\w+) \| (\S+) \| '
                    r'([-0-9.eE+]+) \| ([-0-9.eE+]+)\s*$', re.M)
# the probe's live p-table row: host, cls, p, margin, dist, verdict
PARKED_RE = re.compile(r'^\s+⇒ most deeply parked: (\S+) at p = ([-0-9.]+), margin ([-+0-9.]+)', re.M)


def read(path):
    try:
        with open(path, encoding='utf-8') as fh:
            return fh.read()
    except OSError:
        return None


def check(pin_text, report_text):
    """Returns (lines, failures). Pure, so the self-test can drive it with synthetic inputs."""
    out, fail = [], []

    live = LIVE_RE.search(pin_text or '')
    if not live:
        fail.append('S1 the pin carries no well-formed live STATE row')
        return out, fail
    state, host, p, margin = live.group(1), live.group(2), float(live.group(3)), float(live.group(4))
    out.append('  S1 live pin: STATE %s | host %s | p %.5f | margin %+.5f' % (state, host, p, margin))

    hist = [(m.group(1), m.group(2), m.group(3), float(m.group(4)), float(m.group(5)))
            for m in SUP_RE.finditer(pin_text or '')]

    # S2 -- the HOST comparator. R51 compares the state word only; this compares the host.
    parked = PARKED_RE.search(report_text or '')
    if parked is None:
        out.append('  S2 SKIPPED: the phase-2 report carries no "most deeply parked" line '
                   '(no battery has written one yet)')
    else:
        rhost, rp = parked.group(1), float(parked.group(2))
        if rhost != host:
            fail.append('S2 the most-parked HOST changed: pin says %s, the live report says %s '
                        '(p %.5f). R51 compares the STATE word only, so this passes it in '
                        'silence -- adjudicate and re-pin.' % (host, rhost, rp))
        else:
            out.append('  S2 host matches the pin (%s) -- R51 tests the STATE word; this tests '
                       'the HOST, which it does not' % host)
            if abs(rp - p) > 1e-9:
                out.append('     ⚠ same host, p moved %.5f -> %.5f (%+.5f) since the pin'
                           % (p, rp, rp - p))

    # S3 -- the trajectory, printed so a creep is a trend and not a sequence of flips.
    if hist:
        out.append('  S3 pinned trajectory of the most-parked host (oldest first):')
        for when, st, hh, pp, mm in hist:
            out.append('       %-12s %-8s %-10s p %.5f  margin %+.5f' % (when, st, hh, pp, mm))
        out.append('       %-12s %-8s %-10s p %.5f  margin %+.5f   <- live' %
                   ('(live)', state, host, p, margin))
        ps = [h[3] for h in hist] + [p]
        same = [h for h in hist if h[2] == host]
        if len(same) >= 2 and len(set(h[2] for h in hist)) == 1:
            steps = [b - a for a, b in zip(ps, ps[1:])]
            mono = all(s > 0 for s in steps) or all(s < 0 for s in steps)
            out.append('       span %.5f -> %.5f over %d re-pin(s); %s'
                       % (ps[0], ps[-1], len(steps),
                          'MONOTONE -- a creep, not jitter' if mono else
                          'NOT monotone (up then down) -- jitter about the edge'))
    else:
        out.append('  S3 no superseded rows retained yet -- no trajectory to show')

    # S4 -- the knife-edge disclosure. Never a failure; see the header.
    if abs(margin) < KNIFE:
        out.append('  S4 ⚖ KNIFE-EDGE DISCLOSURE: |margin| %.5f < %.3f. The state is decided within'
                   % (abs(margin), KNIFE))
        out.append('     a band of numerical detail. ⛔ NOT a failure and NOT a dead band (R65,'
                   ' §1.-449): this is the early warning R51 exists to emit, and the trajectory')
        out.append('     above is how it is read. A flip here still costs a battery, and that is')
        out.append('     the accepted price.')
    else:
        out.append('  S4 margin %+.5f is clear of the %.3f knife-edge band' % (margin, KNIFE))
    return out, fail


def main(argv):
    if '--selftest' in argv:
        return selftest()
    pin_text = read(PIN)
    if pin_text is None:
        print('CHECK SD (spiral drift): FAIL -- %s is missing' % os.path.relpath(PIN, REPO))
        return 1
    out, fail = check(pin_text, read(REPORT))
    print('CHECK SD (spiral drift) -- R51\'s pinned HOST and its trajectory (R65, §1.-449)')
    for l in out:
        print(l)
    for f in fail:
        print('  ⛔ %s' % f)
    print('CHECK SD (spiral drift): %s' % ('PASS' if not fail else 'FAIL (%d)' % len(fail)))
    return 1 if fail else 0


# =================================================================================== SELFTEST
_PIN_OK = """# header
# [superseded 2026-09-15, register §1.-444] STATE | ABSENT | AU_IB_NM | 0.116591 | -0.033409
# [superseded 2026-09-16, register §1.-446] STATE | PRESENT | AU_IB_NM | 0.155760 | 0.005760
STATE | ABSENT | AU_IB_NM | 0.147930 | -0.002070
"""
_REP_OK = '    ⇒ most deeply parked: AU_IB_NM at p = 0.14793, margin -0.0021 to the nearest band edge.\n'
_REP_HOSTCHANGE = '    ⇒ most deeply parked: AU_PQ_NM at p = 0.20000, margin +0.0500 to the nearest band edge.\n'


def selftest():
    cases = []

    def run(label, pin_text, report_text, expect_fail, needle=None):
        out, fail = check(pin_text, report_text)
        ok = bool(fail) == expect_fail
        note = ''
        if ok and needle:
            if not any(needle in l for l in out + fail):
                ok, note = False, 'missing %r' % needle
        elif not ok:
            note = 'expected fail=%s, got %s' % (expect_fail, bool(fail))
        cases.append((label, ok, note))

    run('C1 the live pin + a matching report PASSES', _PIN_OK, _REP_OK, False, 'host matches the pin')
    # ⭐ THE CONTROL THE WHOLE FILE EXISTS FOR: a host substitution under an UNCHANGED state word.
    # R51 would print "STATE ABSENT MATCHES the pin" here and pass.
    run('C2 a HOST change under an UNCHANGED state IS a failure (the blind spot)',
        _PIN_OK, _REP_HOSTCHANGE, True, 'most-parked HOST changed')
    run('C3 a missing report SKIPS S2 rather than failing', _PIN_OK, None, False, 'S2 SKIPPED')
    run('C4 a malformed pin FAILS S1', '# no state row here\n', _REP_OK, True,
        'no well-formed live STATE row')
    # the knife-edge is a DISCLOSURE: it must NOT fail, or the guard becomes the dead band.
    run('C5 a knife-edge margin DISCLOSES and does NOT fail', _PIN_OK, _REP_OK, False,
        'KNIFE-EDGE DISCLOSURE')
    run('C6 a wide margin reports clear of the knife-edge band',
        _PIN_OK.replace('| -0.002070', '| -0.050000'), _REP_OK, False, 'clear of the')
    # the trajectory leg, both readings
    run('C7 a NON-monotone trajectory is called jitter', _PIN_OK, _REP_OK, False, 'jitter about the edge')
    run('C8 a MONOTONE trajectory is called a creep',
        _PIN_OK.replace('| 0.155760 | 0.005760', '| 0.130000 | -0.020000'), _REP_OK, False,
        'MONOTONE -- a creep')

    print('=' * 94)
    print('check_spiral_drift SELF-TEST -- can each leg be SEEN to fire, and only on its own cause?')
    print('=' * 94)
    bad = 0
    for label, ok, note in cases:
        print('  %s %s%s' % ('PASS' if ok else 'FAIL', label, ('   [' + note + ']') if note else ''))
        bad += 0 if ok else 1
    print('')
    print('SELF-TEST: %s (%d of %d)' % ('PASS' if not bad else 'FAIL', len(cases) - bad, len(cases)))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
