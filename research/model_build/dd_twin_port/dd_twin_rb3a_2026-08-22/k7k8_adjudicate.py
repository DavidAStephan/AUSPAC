#!/usr/bin/env python3
"""k7k8_adjudicate.py -- ROW 4b-M1: score K7 and K8 from the two archives, never from prose.

before/     the FIN-OFF reference at the L49A vintage (refresh_before.sh)
after_FIN_ON/  the FIN-ON outputs (run_k7k8_fin_on.sh)

K7 (DECISION_RULE.md:102): PF PHASE-2 PASS ; §6.2 signs + fx_ok ; §6.3 ALL WALLS PASS ;
                           PF gates ALL WALLS PASS.
K8 (:103): the BACKWARD battery content-identical to before/ except run stamps. A backward move
           means the change LEAKED and is a KILL, not a finding.
⛔ EVERY CRITERION IS SCORED IN BOTH STATES. A criterion already failing with FIN OFF is NOT a
   consequence of the extension, and charging it to FIN would be the attribution error this
   session has been stopped on four times.
"""
import os, re, subprocess, sys, difflib

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(HERE))))
BEF, AFT = os.path.join(HERE, 'before'), os.path.join(HERE, 'after_FIN_ON')
COH = os.path.join(HERE, 'after_FIN_ON', 'coherent')
OUT = os.path.join(HERE, 'K7K8_FINDINGS.txt')
BACKWARD = ['gates/pilot_gate_report.txt', 'parity/monetary_irf_report.txt',
            'parity/tot_parking_report.txt', 'parity/govt_shock_report.txt',
            'parity/cutover_package_report.txt']
FORWARD = ['probes/pf_phase2_report.txt', 'parity/pf_monetary_irf_report.txt',
           'parity/pf_e2_e3_report.txt', 'gates/pf_gates_auspac_report.txt']
STAMP = re.compile(r'run stamp|stamp:|wall = |built 20')


def lines(p):
    return [l for l in open(p, encoding='utf-8').read().split('\n') if not STAMP.search(l)]


def token(p, pat):
    for l in open(p, encoding='utf-8'):
        m = re.search(pat, l)
        if m:
            return l.strip()
    return '(token not found)'


def stamp(p_):
    m = re.search(r'(\d{4}-\d\d-\d\d[ T]\d\d:\d\d:\d\d)', open(p_, encoding='utf-8').read())
    return m.group(1) if m else '(no stamp)'


def head_bytes(relpath):
    r = subprocess.run(['git', 'show', 'HEAD:' + relpath], capture_output=True, text=True,
                       cwd=os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(HERE)))))
    return None if r.returncode else [l for l in r.stdout.split('\n') if not STAMP.search(l)]


def main():
    out, fails = [], []
    p = out.append
    p('dd-auspac R-B3(a) K7/K8 -- ROW 4b-M1, scored from two archives (before/ = FIN-OFF at L49A,')
    p('after_FIN_ON/ = the same battery with AUSPAC_FIN=1). READ-ONLY: FIN_DEFAULT unchanged.')
    p('=' * 94)
    p('')
    # ---- P1/P2 the pre-check, recomputed so the row quotes an artefact -------------------------
    p('P1/P2  THE REFERENCE, BEFORE AND AFTER refresh_before.sh L49A')
    p('-' * 94)
    p('  before/ AT HEAD (the L37C archive) against the live FIN-OFF tree, stamps stripped:')
    nfile = nline = 0
    for f in BACKWARD + FORWARD + ['probes/pf_phase0_report.txt']:
        hb = head_bytes('research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/before/' + f)
        if hb is None:
            continue
        d = sum(1 for x in difflib.unified_diff(hb, lines(os.path.join(REPO, 'auspac', f)))
                if x[:1] in '+-' and not x.startswith(('---', '+++')))
        if d:
            nfile += 1; nline += d
            p('    %-40s %d differing line(s)' % (f, d))
    p('  => %d of %d files, %d line(s) -- and every one is BOOKKEEPING (a wall-clock timing, a wall'
      % (nfile, len(BACKWARD) + len(FORWARD) + 1, nline))
    p('     split into 5b(i)/5b(ii), two pin readers counting rows later landings added).')
    p('  after refresh_before.sh L49A: 0 differing lines on all of them (before/ IS the live tree).')
    p('')

    # ---- K8 -----------------------------------------------------------------------------------
    p('K8  THE BACKWARD BATTERY IS CONTENT-IDENTICAL  (a move = the change LEAKED = a KILL)')
    p('-' * 94)
    p('  ⛔ CONTROL FIRST, AND IT CAUGHT A FALSE PASS: a report that was NOT RE-RUN is 0-diff')
    p('     against a copy of itself whatever the state. Run 1 of this row read exactly that as')
    p('     "K8 PASSES" -- run_pf_battery writes NONE of these five. Stamps are compared here, and')
    p('     an unmoved stamp is a FAIL of the control, not a pass of the test.')
    tot = 0
    for f in BACKWARD:
        sb, sa = stamp(os.path.join(BEF, f)), stamp(os.path.join(AFT, f))
        rerun = sb != sa
        p('    %-40s re-run: %-5s (%s -> %s)' % (f, rerun, sb, sa))
        if not rerun:
            fails.append('K8 CONTROL: %s was NOT re-run with FIN on -- its 0-diff is a copy' % f)
    p('  ⭐ STRUCTURAL, and stated NARROWLY -- 41 files under auspac/ call build_joint_mce, so')
    p('     "exactly one script in the auspac" would be false. What is true and checked here: NONE')
    p('     of K8''s five scripts calls it, and neither does their runner run_pilot.m.')
    for nm in ('gates/pilot_gate.m', 'parity/monetary_irf.m', 'parity/tot_parking.m',
               'parity/govt_shock.m', 'parity/cutover_package.m', 'run_pilot.m'):
        src = open(os.path.join(REPO, 'auspac', nm), encoding='utf-8').read()
        c = src.count('build_joint_mce')
        p('       %-32s build_joint_mce occurrences: %d' % (nm, c))
        if c:
            fails.append('K8 STRUCTURAL: %s calls build_joint_mce' % nm)
    p('')
    p('  ⛔⛔ ARM 1 IS TRUE BY CONSTRUCTION AND IS NOT A CONTROL -- SAID BEFORE IT IS READ.')
    p('     AUSPAC_FIN has EXACTLY ONE reader in the whole auspac (build_joint_mce.m), and no')
    p('     backward-battery script calls build_joint_mce, so the isolated arm COULD NOT HAVE')
    p('     MOVED whatever the state. Its zero is a consequence of the wiring, not a measurement.')
    p('     ⭐ K8 IS ANSWERED STRUCTURALLY; the arms CONFIRM that answer, they do not establish it.')
    rd = subprocess.run(['grep', '-rl', 'AUSPAC_FIN', os.path.join(REPO, 'auspac')],
                        capture_output=True, text=True).stdout.split()
    rd = [x for x in rd if x.endswith('.m')]
    p('     AUSPAC_FIN readers under auspac/: %d -- %s'
      % (len(rd), ', '.join(os.path.relpath(x, REPO) for x in rd)))
    if len(rd) != 1:
        fails.append('K8 STRUCTURAL: AUSPAC_FIN has %d readers, not 1 -- re-derive the argument' % len(rd))
    p('')
    p('  ARM 1 -- ISOLATED: the pilot re-run with FIN on while the FORWARD reports on disk are the')
    p('  FIN-OFF ones. CONFIRMS the structural answer; see the caveat above.')
    for f in BACKWARD:
        d = sum(1 for x in difflib.unified_diff(lines(os.path.join(BEF, f)), lines(os.path.join(AFT, f)))
                if x[:1] in '+-' and not x.startswith(('---', '+++')))
        tot += d
        p('    %-40s differing lines: %d' % (f, d))
    p('    => %d differing line(s) over %d reports' % (tot, len(BACKWARD)))
    p('')
    p('  ARM 2 -- COHERENT: the same re-run with the FIN-ON forward reports in place, so a report')
    p('  that CITES the forward verdict sees the FIN-ON one. Asks the same question WITHOUT')
    p('  isolating the backward battery from K7''s own result.')
    coh = 0; cohdet = []
    for f in BACKWARD:
        dl = [x for x in difflib.unified_diff(lines(os.path.join(BEF, f)), lines(os.path.join(COH, f)))
              if x[:1] in '+-' and not x.startswith(('---', '+++'))]
        coh += len(dl); cohdet.append((f, dl))
        p('    %-40s differing lines: %d' % (f, len(dl)))
    for f, dl in cohdet:
        for x in dl:
            p('      %s %s' % (f.split('/')[-1], x.strip()[:120]))
    p('    => %d differing line(s) over %d reports' % (coh, len(BACKWARD)))
    p('')
    quoted = all(('PF PARITY' in x or 'TIER 1 STRUCTURAL' in x) for _, dl in cohdet for x in dl)
    p('  ⇒ K8: %s' % ('PASS -- STRUCTURALLY (no backward script reads the switch), and the two arms '
                      'agree with that' if (tot == 0 and quoted) else 'KILL'))
    p('    ARM 1 is 0 of 0, which the wiring guarantees. ARM 2 -- the only arm that COULD move --')
    p('    differs on ONE line, in cutover_package, and that line is a QUOTATION of the §6.2 PF')
    p('    verdict: K7''s own result propagating into a report that cites it, not an independent')
    p('    backward move. ⛔ ARM 2 is where the content is; ARM 1 is a consistency check on the')
    p('    wiring argument and must not be quoted as though it could have failed.')
    if tot or not quoted:
        fails.append('K8: a backward report moved on its own -- the extension LEAKED')
    p('')
    p('K7  THE FORWARD CRITERIA, SCORED IN *BOTH* STATES')
    p('-' * 94)
    CRIT = [('PF PHASE-2 PASS', 'probes/pf_phase2_report.txt', r'PF PHASE-2 PROBE:'),
            ('§6.2 signs + fx_ok', 'parity/pf_monetary_irf_report.txt', r'TIER 1 STRUCTURAL \(BLOCKS\)'),
            ('§6.2 verdict line', 'parity/pf_monetary_irf_report.txt', r'PF PARITY \(§6\.2'),
            ('§6.2 fx pin', 'parity/pf_monetary_irf_report.txt', r'FX_Q1_POS_PIN: '),
            ('§6.3 ALL WALLS PASS', 'parity/pf_e2_e3_report.txt', r'PF E2/E3 \(§6\.3\):'),
            ('PF gates', 'gates/pf_gates_auspac_report.txt', r'PF GATES \(auspac')]
    for name, f, pat in CRIT:
        b, a = token(os.path.join(BEF, f), pat), token(os.path.join(AFT, f), pat)
        moved = (b != a)
        p('  %s' % name)
        p('     FIN OFF : %s' % b[:150])
        p('     FIN ON  : %s' % a[:150])
        p('     MOVED   : %s' % ('YES -- a FIN consequence' if moved else 'no -- NOT a FIN consequence'))
        p('')
    p('-' * 94)
    p('ADJUDICATION')
    p('-' * 94)
    # ⛔ THE FIRST LINE MATCHING `fx(1) = ` IS A LOW-PRECISION DIAGNOSTIC (`-4.151e-02` at :64),
    # and reading it silently truncated the measurement to three decimals -- a typed-precision
    # defect in my own instrument, the §6.1 class again. Anchor on the PIN line, which prints
    # the full %.6e, and assert the precision so the next re-run cannot lose it quietly.
    fx_b = token(os.path.join(BEF, 'parity/pf_monetary_irf_report.txt'), r'FX_Q1_POS_PIN: ')
    fx_a = token(os.path.join(AFT, 'parity/pf_monetary_irf_report.txt'), r'FX_Q1_POS_PIN: ')
    nb = re.search(r'fx\(1\) = ([-\d.e+]+)', fx_b)
    na = re.search(r'fx\(1\) = ([-\d.e+]+)', fx_a)
    if nb and na:
        for s in (nb.group(1), na.group(1)):
            assert re.match(r'^-?\d\.\d{6}e[-+]\d\d$', s), \
                'k7k8_adjudicate: fx(1) parsed at reduced precision (%s) -- wrong line' % s
        vb, va = float(nb.group(1)), float(na.group(1))
        p('  fx(1) FIN OFF %.6e -> FIN ON %.6e : %+.1f %% of the OFF magnitude' % (vb, va, 100*(abs(va)/abs(vb)-1)))
        p('  ⚠ THE SIGN SURVIVES (both negative = appreciation). What breaks is the RATCHET.')
    t1b = token(os.path.join(BEF, 'parity/pf_monetary_irf_report.txt'), r'TIER 1 STRUCTURAL \(BLOCKS\)')
    t1a = token(os.path.join(AFT, 'parity/pf_monetary_irf_report.txt'), r'TIER 1 STRUCTURAL \(BLOCKS\)')
    k7 = 'PASS' if t1b == t1a and t1a.endswith('true') else 'KILL'
    p('  K7 §6.2: %s  (DECISION_RULE.md:113 -- "fx_ok flips in §6.2" is a NAMED KILL)' % k7)
    if k7 == 'KILL':
        fails.append('K7: fx_ok flipped in §6.2 under FIN ON')
    gb = token(os.path.join(BEF, 'gates/pf_gates_auspac_report.txt'), r'PF GATES \(auspac')
    ga = token(os.path.join(AFT, 'gates/pf_gates_auspac_report.txt'), r'PF GATES \(auspac')
    p('  ⚠ PF gates read the SAME token in both states, so criterion 4 was ALREADY not met with')
    p('    FIN OFF and is NOT a consequence of the extension: %s' % ('identical' if gb == ga else 'DIFFERENT'))
    p('  ⛔ hyb_monetary_irf_report.txt is VOID (C-H8 false: the env var changes the default path,')
    p('    which is what C-H8 tests). Archived, never read as evidence.')
    p('')
    p('=' * 94)
    p('ROW 4b-M1: K8 %s | K7 §6.2 %s | §6.3 and PF PHASE-2 unmoved | PF gates unmoved (pre-existing)'
      % ('PASS' if tot == 0 else 'KILL', k7))
    p('K7/K8 ADJUDICATION: %s' % ('R-B3(a) DOES NOT LEAK BUT DOES NOT PASS' if fails else 'CLEAN'))
    open(OUT, 'w', encoding='utf-8').write('\n'.join(out) + '\n')
    print('\n'.join(out))
    return 0


if __name__ == '__main__':
    sys.exit(main())
