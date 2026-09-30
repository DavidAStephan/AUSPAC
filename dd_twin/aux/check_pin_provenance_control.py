#!/usr/bin/env python3
"""check_pin_provenance_control.py -- the controls for CHECK PP, every one of which can be SEEN TO FAIL.

⭐ WHY THESE ARE SHAPED THIS WAY. The guard PP replaces (check_stage S4) took NINE designs and EIGHT
had an accepting path, and the lesson recorded at §1.-375 was that each fix was correct for the
object it was written against and failed on the ADJACENT one, because no inventory was run and the
controls tested the easy case. So these controls drive the REAL check against a REAL scratch git
repo, and each asserts on OBSERVED behaviour — including the two that must FAIL CLOSED.

  P1  a MEASURED row changed with NO battery token in the commit      -> DETECTED
  P2  the same change WITH a battery token in the same commit         -> ACCEPTED
  P3  a pin file with NO `# PIN-CLASS:` line                          -> FAILS CLOSED
  P4  an ADJUDICATED file's row changed with no token                 -> exempt (a run cannot write a verdict)
  P5  a MIXED file: a VERDICT row moves (no wholly-numeric field)     -> not flagged
  P6  a MIXED file: a MEASURED row moves                              -> DETECTED
  P7  a FIRST WRITE (the pin file is Added in that commit)            -> not flagged, mechanically
  P9  an ADJUDICATED file carrying a value-position row     -> FAILS CLOSED (the real class error)
  P8  NEGATIVE CONTROL ON THE CONTROLS: a case that must be clean IS clean, so a reader can see
      these assertions are capable of both outcomes and are not all-true by shape.

Run:  python3 dd_twin/aux/check_pin_provenance_control.py
"""
import os, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
CHECK = os.path.join(HERE, 'check_pin_provenance.py')

HDR = "# fixture\n# PIN-CLASS: %s\n# PIN-CLASS-WHY: fixture\n"


def sh(repo, *a):
    return subprocess.run(['git', '-C', repo] + list(a), capture_output=True, text=True)


def commit(repo, msg):
    sh(repo, 'add', '-A')
    sh(repo, '-c', 'user.email=c@x', '-c', 'user.name=c', 'commit', '-q', '-m', msg)


def run(repo):
    """Run the REAL check inside the scratch repo and return its stdout."""
    aux = os.path.join(repo, 'dd_twin', 'aux')
    shutil.copy(CHECK, os.path.join(aux, 'check_pin_provenance.py'))
    r = subprocess.run([sys.executable, os.path.join(aux, 'check_pin_provenance.py')],
                       capture_output=True, text=True, cwd=repo)
    return r.stdout


def fixture():
    repo = tempfile.mkdtemp()
    aux = os.path.join(repo, 'dd_twin', 'aux')
    os.makedirs(aux)
    sh(repo, 'init', '-q')
    for name, cls, rows in [('alpha_pin.txt', 'MEASURED', 'R0 | 1.000000e+00 | 2.0e-02\n'),
                            ('beta_pin.txt', 'ADJUDICATED', 'k | EXPECTED | a verdict\n'),
                            ('gamma_pin.txt', 'MIXED', 'V | EXPECTED | a verdict about 3 things\nM | 7\n')]:
        open(os.path.join(aux, name), 'w').write(HDR % cls + rows)
    commit(repo, 'baseline')          # every pin file ADDED here, so P7 is exercised by construction
    return repo, aux


def main():
    ok = True
    results = []

    # ---- P7 first: the baseline commit ADDS all three pin files. If "added" were flagged, the
    # very first run would fail with three findings.
    repo, aux = fixture()
    out = run(repo)
    p7 = 'alpha_pin.txt' not in out and 'CHECK PP: PASS' in out
    results.append(('P7', p7, 'FIRST WRITE (pin file Added in the commit) is not flagged'))

    # ---- P1 a MEASURED row changes, no token
    open(os.path.join(aux, 'alpha_pin.txt'), 'w').write(HDR % 'MEASURED' + 'R0 | 9.000000e+00 | 2.0e-02\n')
    commit(repo, 'move a measured row, no battery')
    out = run(repo)
    p1 = 'alpha_pin.txt [MEASURED]' in out and 'CHECK PP: FAIL' in out
    results.append(('P1', p1, 'MEASURED row changed with NO battery token -> DETECTED'))

    # ---- P2 the same kind of change, WITH a token in the same commit
    open(os.path.join(aux, 'alpha_pin.txt'), 'w').write(HDR % 'MEASURED' + 'R0 | 5.000000e+00 | 2.0e-02\n')
    open(os.path.join(repo, 'dd_twin', 'ledger', 'L99A.done'), 'w').write('== L99A TOKENS ==\n')
    commit(repo, 'move a measured row, WITH the battery token')
    out = run(repo)
    p2 = out.count('alpha_pin.txt [MEASURED]') == 1     # only P1's commit, not this one
    results.append(('P2', p2, 'the same change WITH a battery token -> ACCEPTED'))

    # ---- P4 an ADJUDICATED row changes, no token
    open(os.path.join(aux, 'beta_pin.txt'), 'w').write(HDR % 'ADJUDICATED' + 'k | OPEN | a different verdict\n')
    commit(repo, 'move a verdict row, no battery')
    out = run(repo)
    p4 = 'beta_pin.txt' not in out
    results.append(('P4', p4, 'ADJUDICATED row changed with no token -> exempt, and printed'))

    # ---- P5 a MIXED file: only the VERDICT row moves
    open(os.path.join(aux, 'gamma_pin.txt'), 'w').write(
        HDR % 'MIXED' + 'V | OPEN | a verdict about 4 things\nM | 7\n')
    commit(repo, 'move only the verdict row of a MIXED file')
    out = run(repo)
    p5 = 'gamma_pin.txt' not in out
    results.append(('P5', p5, 'MIXED file, VERDICT row moves -> not flagged'))

    # ---- P6 a MIXED file: the MEASURED row moves
    open(os.path.join(aux, 'gamma_pin.txt'), 'w').write(
        HDR % 'MIXED' + 'V | OPEN | a verdict about 4 things\nM | 9\n')
    commit(repo, 'move the measured row of a MIXED file')
    out = run(repo)
    p6 = 'gamma_pin.txt [MIXED]' in out
    results.append(('P6', p6, 'MIXED file, MEASURED row moves -> DETECTED'))

    # ---- P3 strip the PIN-CLASS line
    open(os.path.join(aux, 'alpha_pin.txt'), 'w').write('# fixture\nR0 | 5.000000e+00 | 2.0e-02\n')
    commit(repo, 'strip the class declaration')
    out = run(repo)
    p3 = 'NO `# PIN-CLASS:` line' in out and 'CHECK PP: FAIL' in out
    results.append(('P3', p3, 'a pin file with NO PIN-CLASS line -> FAILS CLOSED'))

    # ---- P9 an ADJUDICATED file carrying a value-position row -> FAILS CLOSED
    # ⭐ THE CONTROL FOR THE CLASS ERROR I ACTUALLY MADE. frozen_states_pin.txt was first declared
    # ADJUDICATED from its header prose while carrying six COMPUTED, monotone-ratcheted SHARE rows;
    # ADJUDICATED exempts the whole file, so that was a SILENT exemption. This asserts the guard now
    # catches it, and it is the one control here that reproduces a real defect rather than a synthetic.
    open(os.path.join(aux, 'beta_pin.txt'), 'w').write(
        HDR % 'ADJUDICATED' + 'k | EXPECTED | a verdict\nSHARE | c | 4.60\n')
    commit(repo, 'an ADJUDICATED file gains a measured row')
    out = run(repo)
    p9 = 'declared ADJUDICATED but carries' in out and 'CHECK PP: FAIL' in out
    results.append(('P9', p9, 'ADJUDICATED file with a value-position row -> FAILS CLOSED'))

    # ---- P8 negative control on the controls
    repo2, aux2 = fixture()
    out2 = run(repo2)
    p8 = 'CHECK PP: PASS' in out2
    results.append(('P8', p8, 'NEGATIVE: an untouched fixture is CLEAN (asserts can pass)'))

    print('\n=== CHECK PP CONTROLS ===')
    for tag, val, msg in sorted(results):
        print('  %-4s %-62s : %s' % (tag, msg, val))
        ok = ok and val
    print('\nCHECK PP CONTROLS: %s\n' % ok)
    shutil.rmtree(repo, ignore_errors=True)
    shutil.rmtree(repo2, ignore_errors=True)
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
