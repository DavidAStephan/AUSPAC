#!/usr/bin/env python3
"""screen_w3e_read.py -- the row screen's S6 reads PF wall W3e the way the landing battery's D5 does (ruling R417, register §1.-1145): a W3e that
is OPEN on the record (auspac/aux/three_regime_pin.txt WALL_OPEN | PF wall W3e) is OPEN-KNOWN, not a stop -- but ONLY if the miss is the record's
miss. S6 is stricter than D5 (which ratchets the wall as a whole):
  (1) every other wall line in the report is true (W2, W3a-c, NC1-NC3, the step-5 A-vs-B check ...);
  (2) the W3E-R machinery is healthy: the witness INVARIANT, the planted wedges FIRE, K5a/K5 PASS and their negatives FIRE, NC4 and NC-R FIRE;
  (3) every host scored FAIL also FAILS in the record's report (a NEW failing host stops). Since ruling R462 (register §1.-1198) a host over R109's
      bar and under 0.999 is scored WARN by the gate: it is printed with the record's rate and does not stop;
  (4) the pin lists the wall open.
The failing hosts' rho1 is printed against the record's, so a widening reads as a trend, never as silence (six provisional readings in a row,
FS3 .. M9a, preceded this rule). Usage: screen_w3e_read.py <screen report> <record report> [<three_regime_pin>]; prints one line
'S6 W3e: PASS | OPEN-KNOWN ... | STOP ...' and exits 0 unless STOP. --selftest runs the controls on doctored copies of a report."""
import re, sys

BAR = 0.99288
HOST = re.compile(r'^\s{4}(AU_[A-Z0-9_]+)\s+ec\s+\S+\s+rho1\s+([0-9.]+)\s+rho2\s+([0-9.]+).*\s(PASS|FAIL|WARN|SMALL)\s*$', re.M)
HEALTH = [(r'W3E-R WITNESS-NEG .*: FIRES\s*$', 'the planted terminal wedges FIRE'),
          (r'W3E-R WITNESS \(v2.*-- INVARIANT\s*$', 'the witness is INVARIANT'),
          (r'W3E-R K5a target = reconstruction .* -- PASS \| K5a-neg .* FIRES \| K5a-idx .* FIRES\s*$', 'K5a and its negatives'),
          (r'W3E-R K5 known root .* -- PASS \| level-fed .* -- FIRES\s*$', 'K5 and its negative'),
          (r'W3E-R NC4 .* -- FIRES\s*$', 'NC4 FIRES'),
          (r'W3E-R NC-R .* -- FIRES;', 'NC-R FIRES')]


def hosts(t):
    return {m.group(1): (float(m.group(2)), m.group(4)) for m in HOST.finditer(t)}


def warns(scr, rec):
    """R462: the hosts the gate scores WARN, with the slower rate here and on the record."""
    mx = lambda t: {m.group(1): max(float(m.group(2)), float(m.group(3))) for m in HOST.finditer(t)}
    hs, a, b = hosts(scr), mx(scr), mx(rec)
    w = ['%s %.5f (record %s)' % (h, a[h], '%.5f' % b[h] if h in b else 'absent') for h in sorted(hs) if hs[h][1] == 'WARN']
    s = ['%s %.5f' % (h, a[h]) for h in sorted(hs) if hs[h][1] == 'SMALL']   # R492: at or over 0.999 with a late envelope under the materiality floor
    return (' | WARN (R462, over the bar %.5f, does not stop): %s' % (BAR, '; '.join(w)) if w else '') + (' | SMALL (R492, under the materiality floor, does not stop): %s' % '; '.join(s) if s else '')


def read(scr, rec, pin):
    if 'PF GATES: ABORTED' in scr or not re.search(r'^PF GATES \(auspac', scr, re.M):
        return 'STOP', 'the PF gates report is absent or ABORTED'
    if re.search(r'^PF GATES \(auspac, §6.5 PF half\): ALL WALLS PASS', scr, re.M):
        return 'PASS', 'ALL WALLS PASS' + warns(scr, rec)
    w3e = re.findall(r'^\s*WALL W3e : (true|false)\s*$', scr, re.M)
    if len(w3e) != 1:
        return 'STOP', 'expected exactly one WALL W3e line, found %d' % len(w3e)
    bad = [l.strip()[:90] for l in scr.splitlines() if re.search(r':\s*false\s*$', l) and 'WALL W3e' not in l]
    if bad:
        return 'STOP', 'another wall is false: ' + ' | '.join(bad)
    miss = [why for rx, why in HEALTH if not re.search(rx, scr, re.M)]
    if miss:
        return 'STOP', 'the W3E-R machinery is not healthy: ' + '; '.join(miss)
    if not re.search(r'^WALL_OPEN \| PF wall W3e\s*$', pin, re.M):
        return 'STOP', 'W3e is not pinned open on the record (three_regime_pin.txt WALL_OPEN)'
    hs, hr = hosts(scr), hosts(rec)
    fail = sorted(h for h, (r, v) in hs.items() if v == 'FAIL')
    new = [h for h in fail if hr.get(h, (None, 'PASS'))[1] != 'FAIL']
    if not fail:
        return 'STOP', 'WALL W3e is false but no host is scored FAIL (a control or the witness failed the wall)'
    trend = '; '.join('%s rho1 %.5f (record %.5f, %+.5f; bar %.5f)' % (h, hs[h][0], hr[h][0], hs[h][0] - hr[h][0], BAR) for h in fail if h in hr)
    if new:
        return 'STOP', 'NEW failing host(s) %s, not failing on the record; %s' % (', '.join(new), trend)
    return 'OPEN-KNOWN', 'the record\'s own miss (ratcheted, as D5 reads it): ' + trend + warns(scr, rec)


def main(a):
    if a[:1] == ['--selftest']:
        return selftest(a[1])
    scr, rec = open(a[0]).read(), open(a[1]).read()
    pin = open(a[2] if len(a) > 2 else 'auspac/aux/three_regime_pin.txt').read()
    v, why = read(scr, rec, pin)
    print('S6 W3e: %s -- %s' % (v, why))
    return 1 if v == 'STOP' else 0


def selftest(path):
    t = open(path).read(); pin = 'WALL_OPEN | PF wall W3e\n'; ok = True
    def case(name, scr, rec, pin_, want):
        nonlocal ok
        v, why = read(scr, rec, pin_); hit = v == want; ok &= hit
        print('  %-58s %-10s %s' % (name, v, 'ok' if hit else 'WRONG (wanted %s): %s' % (want, why)))
    case('the report against itself', t, t, pin, 'OPEN-KNOWN')
    case('NEG unpinned wall', t, t, '', 'STOP')
    fh = sorted(h for h, (r, v) in hosts(t).items() if v == 'FAIL'); assert fh, 'selftest needs a report with a failing host'
    rec_pass = re.sub(r'(%s\s+ec.*)FAIL' % fh[0], r'\1PASS', t); assert rec_pass != t
    case('NEG a host failing here but PASS on the record', t, rec_pass, pin, 'STOP')
    case('NEG the witness not INVARIANT', t.replace('-- INVARIANT', '-- MOVES'), t, pin, 'STOP')
    nf = re.sub(r'(W3E-R WITNESS-NEG .*): FIRES', r'\1: DOES NOT FIRE', t); assert nf != t
    case('NEG a planted wedge DOES NOT FIRE', nf, t, pin, 'STOP')
    ph = sorted(h for h, (r, v) in hosts(t).items() if v == 'PASS'); assert ph, 'selftest needs a report with a passing host'
    wn = re.sub(r'(%s\s+ec.*)PASS' % ph[0], r'\1WARN', t); assert wn != t
    case('R462 a host WARN here, PASS on the record: not a stop', wn, t, pin, 'OPEN-KNOWN')
    case('NEG W2 false', t.replace('WALL W2 : true', 'WALL W2 : false'), t, pin, 'STOP')
    case('NEG ABORTED', 'PF GATES: ABORTED\n', t, pin, 'STOP')
    case('ALL WALLS PASS reads PASS', t.replace('WALLS MISS — MEASURED, ATTRIBUTED', 'ALL WALLS PASS'), t, pin, 'PASS')
    print('SELFTEST %s' % ('PASS' if ok else 'FAIL'))
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
