#!/usr/bin/env python3
"""check_lr_neutrality.py -- D0, LONG-RUN NEUTRALITY (dd-form production programme, Phase N0).

Source: research/dd_form_production_2026-09-16/prompt.md §4 ("How the walls are wired") and §10.

WHAT IT IS. The scoreboard line for the EXACT tier -- the only exact requirement the principal states: permanent supply shocks
move output one-for-one with supply (LR1, LR2), temporary shocks leave every real level and stock ratio at baseline (LR3), and a
permanent inflation-target shift leaves every real level unchanged (LR4). It READS `dd_twin/probes/lr_neutrality_report.txt`
(written by `run_lr_probe.m`) and RUNS NOTHING.

⚖ HOW IT BLOCKS (charter §4): D0 PASS only when every LR wall row passes in every regime and every arm solves in every regime.
  A NEW failure (a wall row, or an arm-regime that no longer solves, not carried in `lr_pin.txt`) is a KILL. A STANDING failure
  is OPEN with its owning row/phase. A shrinking row set is a KILL: a wall cannot pass by leaving the table.

⛔ IT DOES NOT TRUST THE PROBE'S VERDICT WORD. Every wall row's verdict is RECOMPUTED from its printed numbers
  (|dev@T - required| <= tol). A row whose printed word disagrees is scored on the recomputation and disclosed as a
  VERDICT MISMATCH -- the probe and this file are two implementations, and a disagreement is a finding about one of them.

⚠ STATED LIMITS.
  (1) It sees only the terminal and half-horizon values the probe printed; a wall passing at T with a large T/2 deviation is
      flagged HDEP (horizon-dependent) and DISCLOSED, never failed -- the charter walls the terminal.
  (2) The probe's stock objects for NFA and government debt are PROXIES (cumulated flow balances, AU_NFA_BAR, the revenue
      residual stock); the twin carries no NFA or debt STOCK (ledger row 8.1). A pass on a proxy is a pass on the proxy.
  (3) A truncated report (no completion token) is NOT MEASURED -- never a pass, never a kill.

USAGE:  python3 dd_twin/aux/check_lr_neutrality.py [--repin] [--selftest] [--report PATH] [--pin PATH]
EXIT:   0 no kill, 1 a D0 kill, 2 cannot read.
"""
import os
import re
import sys
import datetime

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DD = os.path.join(REPO, 'dd_twin')
REPORT = os.path.join(DD, 'probes', 'lr_neutrality_report.txt')
PIN = os.path.join(DD, 'aux', 'lr_pin.txt')
TOKEN = 'LR NEUTRALITY PROBE:'
OWNER = {'LR1': 'Phase N1', 'LR2': 'Phase N1', 'LR3': 'Phase N2', 'LR4': 'Phase N3'}
SLACK = 1e-6   # the probe prints 6 decimals; a recomputation on rounded numbers needs that much slack


def _num(s):
    try:
        return float(s)
    except ValueError:
        return float('nan')


def parse_report(text):
    """-> dict(rows={key: row}, arms={(arm, regime): 'SOLVED'|'ABSENT'}, token=bool, why={...})"""
    rows, arms, why = {}, {}, {}
    for ln in text.splitlines():
        s = ln.strip()
        if s.startswith('LRROW |'):
            f = [x.strip() for x in s.split('|')]
            if len(f) < 11:
                continue
            _, wall, arm, reg, obj, unit, req, tol, dH, dT, verd = f[:11]
            rows[(wall, arm, reg, obj)] = dict(unit=unit, req=_num(req), tol=_num(tol), devH=_num(dH), devT=_num(dT),
                                               word=verd.split()[0] if verd else '', hdep='HDEP' in verd)
        elif s.startswith('LRARM |'):
            f = [x.strip() for x in s.split('|')]
            if len(f) >= 4:
                arms[(f[1], f[2])] = f[3]
                why[(f[1], f[2])] = f[4] if len(f) > 4 else ''
    return dict(rows=rows, arms=arms, why=why, token=(TOKEN in text))


def parse_pin(path):
    pin = dict(exists=False, open={}, rows=None, val={})
    if not os.path.exists(path):
        return pin
    pin['exists'] = True
    for ln in open(path, encoding='utf-8'):
        s = ln.strip()
        if not s or s.startswith('#'):
            continue
        f = [x.strip() for x in s.split('|')]
        if f[0] == 'ROWS' and len(f) >= 2:
            pin['rows'] = int(f[1])
        elif f[0] == 'LR_OPEN' and len(f) >= 6:
            pin['open'][tuple(f[1:5])] = f[5]
        elif f[0] == 'LR_VAL' and len(f) >= 6:
            pin['val'][tuple(f[1:5])] = _num(f[5])
    return pin


def evaluate(report_path=None, pin_path=None):
    """-> (status, lines, kill, failures_now, nrows). status in PASS | OPEN | FAIL | BASELINE | NOT MEASURED."""
    report_path = report_path or REPORT
    pin_path = pin_path or PIN
    L = []
    try:
        text = open(report_path, encoding='utf-8', errors='replace').read()
        mt = datetime.datetime.fromtimestamp(os.path.getmtime(report_path)).strftime('%m-%d %H:%M')
    except OSError:
        return 'NOT MEASURED', ['  ⛔ lr_neutrality_report.txt is MISSING -- run_lr_probe did not run'], False, {}, 0
    R = parse_report(text)
    pin = parse_pin(pin_path)
    L.append('  report [%s] %s; pin %s' % (mt, os.path.relpath(report_path, REPO) if report_path.startswith(REPO) else report_path,
                                           'present' if pin['exists'] else 'ABSENT (baseline run)'))
    if not R['token']:
        L.append('  ⛔ NO COMPLETION TOKEN ("%s") -- the probe did not finish; %d row(s) parsed. NOT MEASURED.' % (TOKEN, len(R['rows'])))
        return 'NOT MEASURED', L, False, {}, len(R['rows'])

    fails, mism, hdep = {}, [], []
    walls = 0
    for key, r in sorted(R['rows'].items()):
        if r['word'] in ('REPORT', 'ABSENT'):
            if r['word'] == 'ABSENT':
                fails[key] = 'object ABSENT in this regime'
            continue
        walls += 1
        ok = abs(r['devT'] - r['req']) <= r['tol'] + SLACK if all(x == x for x in (r['devT'], r['req'], r['tol'])) else False
        if (r['word'] == 'PASS') != ok:
            mism.append('%s: printed %s, recomputed %s (dev@T %+.4f, req %+.4f, tol %.4f)'
                        % ('/'.join(key), r['word'], 'PASS' if ok else 'FAIL', r['devT'], r['req'], r['tol']))
        if not ok:
            fails[key] = 'dev@T %+.4f vs required %+.4f (tol %.4f)%s' % (r['devT'], r['req'], r['tol'], ' HDEP' if r['hdep'] else '')
        elif r['hdep']:
            hdep.append('/'.join(key))
    for (arm, reg), st in sorted(R['arms'].items()):
        if st != 'SOLVED':
            wall = next((k[0] for k in R['rows'] if k[1] == arm), '?')
            fails[(wall, arm, reg, '*SOLVE*')] = 'arm did not solve: %s' % R['why'].get((arm, reg), '')

    # per wall x regime summary
    regs = ('R0', 'MCE', 'HY')
    for wl in ('LR1', 'LR2', 'LR3', 'LR4'):
        cells = []
        for rg in regs:
            n = sum(1 for k in R['rows'] if k[0] == wl and k[2] == rg and R['rows'][k]['word'] not in ('REPORT',))
            nf = sum(1 for k in fails if k[0] == wl and k[2] == rg)
            cells.append('%s %s' % (rg, 'PASS' if nf == 0 and n > 0 else ('NOT RUN' if n == 0 and nf == 0 else '%d FAIL' % nf)))
        L.append('  %s  %s' % (wl, ' | '.join(cells)))
    L.append('  %d wall row(s) scored; %d failing (incl. unsolved arms / absent objects); %d HDEP pass(es) disclosed'
             % (walls, len(fails), len(hdep)))
    for m in mism:
        L.append('  ⚠ VERDICT MISMATCH (scored on the recomputation): %s' % m)

    kill = False
    if not pin['exists']:
        status = 'BASELINE'
        L.append('  D0: BASELINE -- no lr_pin.txt yet; %d failing row(s) would be pinned OPEN by --repin' % len(fails))
        return status, L, False, fails, walls
    new = sorted(k for k in fails if k not in pin['open'])
    healed = sorted(k for k in pin['open'] if k not in fails)
    if pin['rows'] is not None and walls < pin['rows']:
        kill = True
        L.append('  ⛔ ROW SET SHRANK: %d wall rows scored against %d pinned -- a wall cannot pass by leaving the table' % (walls, pin['rows']))
    for k in new:
        L.append('  ⛔ NEW FAILURE %s: %s' % ('/'.join(k), fails[k]))
    for k in sorted(fails):
        if k in pin['open']:
            pv = pin['val'].get(k)
            mv = R['rows'].get(k, {}).get('devT')
            mvs = '' if pv is None or mv is None else ' (dev@T %+.4f, pinned %+.4f)' % (mv, pv)
            L.append('  o OPEN-KNOWN %s -> %s%s' % ('/'.join(k), pin['open'][k], mvs))
    for k in healed:
        L.append('  + HEALED (pinned OPEN, now passing): %s' % '/'.join(k))
    if new:
        kill = True
    if kill:
        status = 'FAIL'
        L.append('  D0: FAIL (KILL) -- %d new failure(s)%s' % (len(new), '; row set shrank' if pin['rows'] is not None and walls < pin['rows'] else ''))
    elif fails:
        status = 'OPEN'
        L.append('  D0: OPEN -- %d standing failure(s), each with its owner; no new failure' % len(fails))
    else:
        status = 'PASS'
        L.append('  D0: PASS -- every LR wall passes in every regime')
    return status, L, kill, fails, walls


def write_pin(path, fails, walls, report_rows, old):
    out = ['# lr_pin.txt -- D0 LONG-RUN NEUTRALITY ratchet (check_lr_neutrality.py).',
           '# PIN-CLASS: MIXED   (ROWS / LR_VAL are run-written numbers; LR_OPEN owners are adjudicated; Check PP governs row by row)',
           '# Written by --repin (a HAND action; the battery never re-pins). Charter: research/dd_form_production_2026-09-16/prompt.md §4.',
           '# ROWS    | n                                   wall rows scored; fewer on a later run is a KILL',
           '# LR_OPEN | wall | arm | regime | object | owner    a failure standing TODAY, with its owning row/phase; a NEW one is a KILL',
           '# LR_VAL  | wall | arm | regime | object | dev@T   the pinned terminal deviation of an OPEN row (disclosure only)',
           '# repinned %s' % datetime.datetime.now().strftime('%Y-%m-%d %H:%M'),
           'ROWS | %d' % walls]
    for k in sorted(fails):
        out.append('LR_OPEN | %s | %s' % (' | '.join(k), old.get(k, OWNER.get(k[0], 'unowned'))))
    for k in sorted(fails):
        if k in report_rows:
            out.append('LR_VAL | %s | %.6f' % (' | '.join(k), report_rows[k]['devT']))
    open(path, 'w', encoding='utf-8').write('\n'.join(out) + '\n')


def main(argv):
    rp = REPORT
    pp = PIN
    if '--report' in argv:
        rp = argv[argv.index('--report') + 1]
    if '--pin' in argv:
        pp = argv[argv.index('--pin') + 1]
    status, L, kill, fails, walls = evaluate(rp, pp)
    print('D0 LONG-RUN NEUTRALITY (check_lr_neutrality.py; charter §4) -- KILL on a NEW failure only')
    print('\n'.join(L))
    if '--repin' in argv and status != 'NOT MEASURED':
        R = parse_report(open(rp, encoding='utf-8', errors='replace').read())
        write_pin(pp, fails, walls, R['rows'], parse_pin(pp)['open'])
        print('RE-PINNED %s (%d open, %d rows)' % (pp, len(fails), walls))
    return 1 if kill else 0


# ================================================================================ SELF-TEST
def _syn(rows, arms=None, token=True):
    t = ['synthetic lr report']
    for (wall, arm, reg, obj, req, tol, dH, dT, word) in rows:
        t.append('  LRROW | %s | %s | %s | %-22s | %% | %+8.4f | %.4f | %+9.4f | %+9.4f | %s' % (wall, arm, reg, obj, req, tol, dH, dT, word))
    for (arm, reg, st) in (arms or []):
        t.append('  LRARM | %s | %s | %s | synthetic' % (arm, reg, st))
    if token:
        t.append('LR NEUTRALITY PROBE: synthetic')
    return '\n'.join(t) + '\n'


def selftest():
    import tempfile
    import shutil
    d = tempfile.mkdtemp(prefix='lrn_selftest_')
    rp, pp = os.path.join(d, 'r.txt'), os.path.join(d, 'p.txt')
    good = [('LR1', 'pop', 'R0', 'AU_YER', 1.0, 0.02, 0.99, 1.005, 'PASS'),
            ('LR3', 'eps_c', 'HY', 'AU_K', 0.0, 0.01, 0.0, 0.004, 'PASS'),
            ('LR1', 'pop', 'R0', 'RER', float('nan'), float('nan'), -0.3, -0.5, 'REPORT')]
    bad = good[:1] + [('LR3', 'eps_c', 'HY', 'AU_K', 0.0, 0.01, 0.2, 0.15, 'FAIL')] + good[2:]
    res = []

    def case(label, report, pin, want_status, want_kill, needle=None):
        open(rp, 'w').write(report)
        if pin is None:
            if os.path.exists(pp):
                os.remove(pp)
        else:
            open(pp, 'w').write(pin)
        st, L, k, _, _ = evaluate(rp, pp)
        txt = '\n'.join(L)
        ok = (st == want_status) and (k == want_kill) and (needle is None or needle in txt)
        res.append((label, ok, '' if ok else 'got status=%s kill=%s' % (st, k)))

    case('S1 all pass, no pin -> BASELINE, no kill', _syn(good), None, 'BASELINE', False)
    case('S2 all pass, pin present -> PASS', _syn(good), 'ROWS | 2\n', 'PASS', False)
    case('S3 a NEW failure -> KILL', _syn(bad), 'ROWS | 2\n', 'FAIL', True, 'NEW FAILURE LR3/eps_c/HY/AU_K')
    case('S4 the same failure PINNED -> OPEN, no kill', _syn(bad), 'ROWS | 2\nLR_OPEN | LR3 | eps_c | HY | AU_K | Phase N2\n',
         'OPEN', False, 'OPEN-KNOWN')
    case('S5 a truncated report -> NOT MEASURED, no kill', _syn(good, token=False), 'ROWS | 2\n', 'NOT MEASURED', False)
    case('S6 a shrinking row set -> KILL', _syn(good[:1] + good[2:]), 'ROWS | 2\n', 'FAIL', True, 'ROW SET SHRANK')
    case('S7 a NEW unsolved arm -> KILL', _syn(good, arms=[('eps_c', 'MCE', 'ABSENT')]), 'ROWS | 2\n', 'FAIL', True, '*SOLVE*')
    lie = [('LR1', 'pop', 'R0', 'AU_YER', 1.0, 0.02, 0.5, 0.5, 'PASS')] + good[1:]
    case('S8 a printed PASS whose numbers fail -> recomputed FAIL + MISMATCH', _syn(lie), 'ROWS | 2\n', 'FAIL', True, 'VERDICT MISMATCH')
    hd = [('LR1', 'pop', 'R0', 'AU_YER', 1.0, 0.02, 0.5, 1.0, 'PASS HDEP')] + good[1:]
    case('S9 an HDEP pass is disclosed, not failed', _syn(hd), 'ROWS | 2\n', 'PASS', False, '1 HDEP')
    case('S10 a HEALED pinned row is disclosed, no kill', _syn(good), 'ROWS | 2\nLR_OPEN | LR3 | eps_c | HY | AU_K | Phase N2\n',
         'PASS', False, 'HEALED')
    shutil.rmtree(d, ignore_errors=True)
    print('check_lr_neutrality SELF-TEST -- can D0 be SEEN to fire, and only on its own cause?')
    nb = 0
    for label, ok, note in res:
        print('  %s %s%s' % ('PASS' if ok else 'FAIL', label, ('   [' + note + ']') if note else ''))
        nb += 0 if ok else 1
    print('SELF-TEST: %s (%d of %d)' % ('PASS' if not nb else 'FAIL', len(res) - nb, len(res)))
    return 1 if nb else 0


if __name__ == '__main__':
    if '--selftest' in sys.argv[1:]:
        sys.exit(selftest())
    sys.exit(main(sys.argv[1:]))
