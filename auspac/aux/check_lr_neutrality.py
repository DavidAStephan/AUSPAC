#!/usr/bin/env python3
"""check_lr_neutrality.py -- D0, LONG-RUN NEUTRALITY (dd-form production programme, Phase N0).

Source: research/model_build/programmes/dd_form_production_2026-09-16/prompt.md §4 ("How the walls are wired") and §10.

WHAT IT IS. The scoreboard line for the EXACT tier -- the only exact requirement the principal states: permanent supply shocks
move output one-for-one with supply (LR1, LR2), temporary shocks leave every real level and stock ratio at baseline (LR3), and a
permanent inflation-target shift leaves every real level unchanged (LR4). It READS `auspac/probes/lr_neutrality_report.txt`
(written by `run_lr_probe.m`) and RUNS NOTHING.

⚖ HOW IT BLOCKS (charter §4): D0 PASS only when every LR wall row passes in every regime and every arm solves in every regime.
  A NEW failure (a wall row, or an arm-regime that no longer solves, not carried in `lr_pin.txt`) is a KILL. A STANDING failure
  is OPEN with its owning row/phase. A shrinking row set is a KILL: a wall cannot pass by leaving the table.

⛔ IT DOES NOT TRUST THE PROBE'S VERDICT WORD. Every wall row's verdict is RECOMPUTED from its printed numbers
  (|dev@T - required| <= tol). A row whose printed word disagrees is scored on the recomputation and disclosed as a
  VERDICT MISMATCH -- the probe and this file are two implementations, and a disagreement is a finding about one of them.

⭐⭐ R70 -- THE HORIZON AND THE SETTLED CLAUSE (PRINCIPAL RULING, register §1.-468; STANDING_CLAUSES v9; ROW W0.1, 2026-09-19).
  "on the horizon, let's make it T=200; if it hasn't converged by then it never will." T = 200 is the ONLY scoreable horizon
  (the probe's own token downgrades on any other), and a wall row now passes only if it is BOTH inside its band at T AND
  SETTLED: |dev@T - dev@T-40| <= the same tol. A row inside the band but still TRAVELLING through it prints MOVING and is a
  FAIL, not a disclosure. Both legs are RECOMPUTED here from the printed numbers -- the probe's word is never trusted.
  ⚠ The settled clause is a PROVISIONAL implementing convention of R70's second sentence and a register entry reverses it.

⛔ IT REFUSES THE PRE-R70 FORMAT. An 11-field LRROW line carries no dev@T-40, so the settled leg CANNOT BE COMPUTED and the
  report CANNOT BE SCORED as D0: status NOT MEASURED, exit 2. It is not a pass and not a kill -- it is unreadable at this
  wall. (Staleness is this project's dominant failure mode; a superseded instrument that still returns a number is a hazard.)

⚠ STATED LIMITS.
  (1) It sees only the terminal, the half-horizon and the T-40 values the probe printed; a wall passing at T with a large T/2
      deviation is flagged HDEP (horizon-dependent) and DISCLOSED, never failed -- the charter walls the terminal.
  (2) The probe's stock objects for NFA and government debt are PROXIES (cumulated flow balances, AU_NFA_BAR, the revenue
      residual stock); AUSPAC carries no NFA or debt STOCK (ledger row 8.1). A pass on a proxy is a pass on the proxy.
  (3) A truncated report (no completion token) is NOT MEASURED -- never a pass, never a kill.
  (4) ⚠ THE SETTLED LEG IS TWO POINTS, NOT A PATH. It reads x(T) and x(T-40) only, so a path OSCILLATING with a period near
      40 quarters (or any multiple) can sit at the same value at both reads and score SETTLED while still moving. It catches
      a MONOTONE drift through the band, which is the case R70 is about (§1.-462's ~281-quarter half-life mode); it cannot
      certify convergence. Nor is a settled row a converged one -- it is a row that has stopped moving at THIS resolution.
  (5) It cannot see whether 40 quarters is the right window. That number is v9's literal text, not a measurement.

USAGE:  python3 auspac/aux/check_lr_neutrality.py [--repin] [--selftest] [--report PATH] [--pin PATH]
EXIT:   0 no kill, 1 a D0 kill, 2 cannot read (missing, truncated, or the pre-R70 11-field format).
        ⚠ Exit 2 was DOCUMENTED here from the start and never implemented -- every NOT MEASURED path returned 0. ROW W0.1
        implements it. Nothing in the battery calls this file's main(); check_three_regime.py calls evaluate() and reads the
        STATUS STRING, which is unchanged ('NOT MEASURED'), so no caller's contract moves.
"""
import os
import re
import sys
import datetime

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DD = os.path.join(REPO, 'auspac')
REPORT = os.path.join(DD, 'probes', 'lr_neutrality_report.txt')
PIN = os.path.join(DD, 'aux', 'lr_pin.txt')
TOKEN = 'LR NEUTRALITY PROBE:'
# ⭐ ROW W0.3 (R71, §1.-470): the probe's DIAGNOSTIC token. A run with LR_ARMS / LR_REGIMES / LR_T != 200 / a AUSPAC_* override
# finishes NORMALLY but writes "LR NEUTRALITY PROBE (DIAGNOSTIC -- NOT SCOREABLE):", which does not contain TOKEN. Both are
# NOT MEASURED and both exit 2 -- but they are DIFFERENT FACTS and saying "the probe did not finish" about a complete
# diagnostic run is false. Found by run_mini.sh, which prints this message on every single run.
DIAG_TOKEN = 'LR NEUTRALITY PROBE (DIAGNOSTIC'
OWNER = {'LR1': 'Phase N1', 'LR2': 'Phase N1', 'LR3': 'Phase N2', 'LR4': 'Phase N3'}
SLACK = 1e-6   # the probe prints 6 decimals; a recomputation on rounded numbers needs that much slack
# ⚖ R96 (THE PRINCIPAL, 2026-09-25, register §1.-591, STANDING_CLAUSES v22): THE SLOW-MODE FAMILY PIN. Row N2.2k (§1.-590) measured the
# standing LR3 failures as ONE slow forward-regime object (the business capital stock's return through potential, and the NFA/FX
# flows it feeds); R83 pinned it cell by cell, so a row that moves the forward regimes tipped unpinned SIBLINGS (F1 §1.-587, L1
# §1.-588). A NEW failure on an LR3 row of this family is DISCLOSED with its numbers and pinned OPEN by the next --repin (owner
# Phase N2), NOT a kill -- provided |dev@T - required| <= R96_CAP x tol, so the pin can absorb a tipped marginal row, never a blow-up.
# ⛔ It reaches ONLY these arms x objects; every other new failure still KILLS. The cap (3x) is the agent's implementing safeguard.
R96_ARMS = ('eps_pibar_au', 'eps_ustar_B', 'eps_i', 'eps_g')
# ⚖ R278 (THE PRINCIPAL, 2026-10-18, register §1.-912, on SP.W1 with its T = 300 test attached): AU_IB (total business investment, the
# flow of the family's AU_KB_NM / AU_K stocks) JOINS THE OBJECT LIST. Under SP.W1 HY eps_pibar_au AU_IB tipped -0.0117 -> -0.0126 at T = 200
# on a non-monotone path; at T = 300 it PASSES on both models (clone -0.0011, record -0.0009). It inherits the caps (3x tol, R99).
R96_OBJS = ('AU_G', 'AU_IG', 'AU_YER', 'AU_K', 'AU_KB_NM', 'AU_Q_NMK_L', 'AU_YSTAR_L', 'K_over_YSTAR', 'AU_HH_COR',
            'AU_NFA_GDP', 'AU_X', 'RER', 'AU_IB')
R96_CAP = 3.0
R96_OWNER = 'Phase N2 (R96 slow-mode family, register §1.-591)'
# ⚖ R99 (THE PRINCIPAL's ruling, 2026-09-26, register §1.-614, STANDING_CLAUSES v23): R96's cap RE-BASED ON THE RECORD. A new family
# failure is disclosed when |dev@T - req| <= max(R96_CAP x tol, |ref@T - req|), ref@T being the RECORD's own terminal deviation for that
# row (LR_REF, written by --repin for every family row, passing or not). So a family row that does NOT GET WORSE at T than the record
# is never a kill, and one that gets worse beyond 3x tol still is. E1-pol (§1.-599) was killed by the 3x cap on two rows that IMPROVED
# at T (their path turned non-monotone); R99 is the no-worse rule that case needed. Without LR_REF lines R99 is inert (R96 exactly).


# ⚖ R143 (THE PRINCIPAL, 2026-09-28, register §1.-687: "for DP1 ... implement what you recommend", the recommendation of §1.-680): the
# permanent inflation-target arm's HY business-capital rows are the SAME slow capital mode (DP1's T = 400 read: AU_K +0.0038, AU_KB_NM
# +0.0073 at Q400 on θ_h 0.323), so EXACTLY these two LR4 rows join the family and inherit its caps (3x tol, R99 no-worse-than-record).
# ⛔ Nothing else in LR4 changes: every other LR4 row -- other objects, other regimes, other arms -- still KILLS on a new failure.
# ⚖ R203 (THE PRINCIPAL, 2026-10-09, register §1.-775, on R-DB5.3 with its test attached): the MCE business-capital row of the same arm joins
# the family. Under DB5.3 it is SMALLER than the record's at every horizon (Q200 0.088 vs 0.099) but fails R75's ratio (0.57 > 0.5); at T = 300
# it PASSES on both models (0.0104 / 0.0121). It inherits the family's caps (3x tol; R99 no-worse-than-record via its LR_REF 0.099347).
# ⚖ R385 (THE PRINCIPAL, 2026-10-30, register §1.-1086, on RVXL2's D0 kill with its T = 300 test attached): the MCE TOTAL-capital row of the
# same arm (the aggregate of R203's AU_KB_NM) joins the family, as R143 took HY's AU_K and AU_KB_NM together. Under R384 (pi_r doubled) it is
# +0.0503 at T = 200 vs tol 0.05 (AU_KB_NM +0.0924); at T = 300 it PASSES (+0.0113; AU_KB_NM +0.0205). Caps as the family (3x tol; R99 via LR_REF 0.033553).
R143_ROWS = {('LR4', 'eps_pibar_perm', 'HY', 'AU_K'), ('LR4', 'eps_pibar_perm', 'HY', 'AU_KB_NM'), ('LR4', 'eps_pibar_perm', 'MCE', 'AU_KB_NM'),
             ('LR4', 'eps_pibar_perm', 'MCE', 'AU_K')}
R143_OWNER = 'Phase N3 (R143 slow capital mode, register §1.-687; R203 §1.-775; R385 §1.-1086)'


def r96_family(key):
    return (key[0] == 'LR3' and key[1] in R96_ARMS and key[3] in R96_OBJS) or tuple(key) in R143_ROWS


def _num(s):
    try:
        return float(s)
    except ValueError:
        return float('nan')


def parse_report(text):
    """-> dict(rows={key: row}, arms={(arm, regime): 'SOLVED'|'ABSENT'}, token=bool, why={...}, legacy=int, horizon=int|None)

    ⭐ ROW W0.1: the R70 row is TWELVE fields --
        LRROW | wall | arm | regime | object | unit | required | tol | dev@T/2 | dev@T-40 | dev@T | verdict
    An ELEVEN-field line is the pre-R70 format (no dev@T-40). It is COUNTED, never parsed: a report carrying one cannot be
    scored, because the settled leg has no numbers to recompute from. See the refusal in evaluate().
    """
    rows, arms, why = {}, {}, {}
    legacy = 0
    for ln in text.splitlines():
        s = ln.strip()
        if s.startswith('LRROW |'):
            f = [x.strip() for x in s.split('|')]
            if len(f) == 11:
                legacy += 1
                continue
            if len(f) < 12:
                continue
            _, wall, arm, reg, obj, unit, req, tol, dH, dS, dT, verd = f[:12]
            rows[(wall, arm, reg, obj)] = dict(unit=unit, req=_num(req), tol=_num(tol), devH=_num(dH), devS=_num(dS),
                                               devT=_num(dT), word=verd.split()[0] if verd else '',
                                               hdep='HDEP' in verd, moving='MOVING' in verd)
        elif s.startswith('LRARM |'):
            f = [x.strip() for x in s.split('|')]
            if len(f) >= 4:
                arms[(f[1], f[2])] = f[3]
                why[(f[1], f[2])] = f[4] if len(f) > 4 else ''
    m = re.search(r'\bT=(\d+)', text)
    return dict(rows=rows, arms=arms, why=why, token=(TOKEN in text), legacy=legacy,
                diag=(DIAG_TOKEN in text), horizon=int(m.group(1)) if m else None)


def parse_pin(path):
    pin = dict(exists=False, open={}, rows=None, val={}, horizon=None, ref={})
    if not os.path.exists(path):
        return pin
    pin['exists'] = True
    for ln in open(path, encoding='utf-8'):
        s = ln.strip()
        if not s or s.startswith('#'):
            continue
        f = [x.strip() for x in s.split('|')]
        if f[0] == 'HORIZON' and len(f) >= 2:       # ⭐ ROW W0.1: the horizon the pin was taken at
            pin['horizon'] = int(re.sub(r'[^0-9]', '', f[1]) or 0) or None
        elif f[0] == 'ROWS' and len(f) >= 2:
            pin['rows'] = int(f[1])
        elif f[0] == 'LR_OPEN' and len(f) >= 6:
            pin['open'][tuple(f[1:5])] = f[5]
        elif f[0] == 'LR_VAL' and len(f) >= 6:
            pin['val'][tuple(f[1:5])] = _num(f[5])
        elif f[0] == 'LR_REF' and len(f) >= 6:      # ⚖ R99: the record's dev@T for a family row
            pin['ref'][tuple(f[1:5])] = _num(f[5])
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
    if R['legacy']:
        # ⛔ ROW W0.1 / R70. The pre-R70 11-field row has no dev@T-40, so the SETTLED leg cannot be recomputed. A report
        # that cannot be scored at the live wall is NOT MEASURED and exits 2 -- never a pass, never a kill.
        L.append('  ⛔ PRE-R70 REPORT FORMAT: %d LRROW line(s) carry 11 fields (no dev@T-40 column). The SETTLED leg of'
                 % R['legacy'])
        L.append('     R70 (register §1.-468) CANNOT BE RECOMPUTED from them. CANNOT READ -- re-run the probe. NOT MEASURED.')
        return 'NOT MEASURED', L, False, {}, 0
    if not R['token'] and R['diag']:
        # The probe RAN TO COMPLETION and declared itself unscoreable (LR_ARMS / LR_REGIMES / LR_T != 200 / a AUSPAC_* override).
        # That is the mini battery's normal ending, not a truncation.
        L.append('  ⚠ DIAGNOSTIC RUN -- the probe FINISHED and declared itself NOT SCOREABLE (%d row(s) parsed).'
                 % len(R['rows']))
        L.append('     A reduced arm/regime set or a non-200 horizon is diagnosis, never D0 (R71, §1.-470). NOT MEASURED.')
        return 'NOT MEASURED', L, False, {}, len(R['rows'])
    if not R['token']:
        L.append('  ⛔ NO COMPLETION TOKEN ("%s") -- the probe did not finish; %d row(s) parsed. NOT MEASURED.' % (TOKEN, len(R['rows'])))
        return 'NOT MEASURED', L, False, {}, len(R['rows'])

    # ⭐ ROW W0.1: the horizon is DISCLOSED, never a kill. R70: the T = 400 count is history and the change between the two
    # instruments is a DIFFERENT INSTRUMENT, not a regression (§1.-468). The probe's own token already refuses T != 200.
    if R['horizon'] is not None:
        L.append('  horizon: report T=%d%s' % (R['horizon'], '' if R['horizon'] == 200 else '  ⚠ NOT the scoreable T=200 (R70)'))
    if R['horizon'] is not None and pin.get('horizon') and pin['horizon'] != R['horizon']:
        L.append('  ⚠ HORIZON CHANGED: pin taken at T=%d, report at T=%d -- DIFFERENT INSTRUMENTS. Any change in the open'
                 % (pin['horizon'], R['horizon']))
        L.append('     count is NOT a kill (R70, §1.-468); re-pin by hand citing the ruling.')

    fails, mism, hdep = {}, [], []
    convs = {}   # R75: accepted-and-disclosed CONVERGING rows
    walls = 0
    nmov = 0
    for key, r in sorted(R['rows'].items()):
        if r['word'] in ('REPORT', 'ABSENT'):
            if r['word'] == 'ABSENT':
                fails[key] = 'object ABSENT in this regime'
            continue
        walls += 1
        # ⭐ R70, ROW W0.1: TWO legs, both recomputed from the printed numbers. BAND as before; SETTLED is
        # |dev@T - dev@T-40| <= the SAME tol. A row passes only if both hold.
        nums = all(x == x for x in (r['devT'], r['req'], r['tol'], r.get('devS', float('nan'))))
        band = abs(r['devT'] - r['req']) <= r['tol'] + SLACK if nums else False
        settled = abs(r['devT'] - r['devS']) <= r['tol'] + SLACK if nums else False
        # ⚖ R75 (PRINCIPAL RULING 2026-09-21, STANDING_CLAUSES v11, register §1.-495; ROW W0.5): a row that is MONOTONICALLY CONVERGING WITH THE
        # RIGHT SIGN is ACCEPTED AND DISCLOSED, not failed. Recomputed here from the three printed numbers, never read from the verdict word:
        #   d(t) = dev@t - required;  CONVERGING  iff  |d200| < |d160| < |d100|,  sign d200 = sign d100,  |d200| <= 0.5*|d100|.
        # The wall stands in full for a row that is parked, diverging, wrong-signed, crossing, or converging slower than halving.
        # ⚠ CLARIFICATION OF v11's LAST SENTENCE (register §1.-503): the test is applied WHETHER OR NOT the row is inside the band. v11 said an
        # inside-the-band MOVING row still fails; read literally that fails a row for being CLOSER than one R75 accepts. A MOVING row that is not
        # converging by this test (travelling away, or through the band and out the other side) still FAILS, which is what MOVING exists to catch.
        if nums and r['devH'] == r['devH']:
            dH, dS, dT = r['devH'] - r['req'], r['devS'] - r['req'], r['devT'] - r['req']
            conv = (not (band and settled)) and abs(dT) < abs(dS) < abs(dH) and dT * dH > 0 and abs(dT) <= 0.5 * abs(dH)
        else:
            conv = False
        ok = (band and settled) or conv
        nmov += 0 if settled else 1
        if conv:
            convs[key] = (dH, dS, dT, r['tol'])
        legacy_word = conv and r['word'] in ('FAIL', 'MOVING')   # a pre-W0.5 report prints FAIL where R75 accepts: not a mismatch
        if ((r['word'] in ('PASS', 'CONVERGING')) != ok) and not legacy_word:
            mism.append('%s: printed %s, recomputed %s (dev@T %+.4f, dev@T-40 %+.4f, req %+.4f, tol %.4f)'
                        % ('/'.join(key), r['word'], 'PASS' if ok else 'FAIL', r['devT'], r['devS'], r['req'], r['tol']))
        if not ok:
            legs = []
            if not band:
                legs.append('dev@T %+.4f vs required %+.4f (tol %.4f)' % (r['devT'], r['req'], r['tol']))
            if not settled:
                legs.append('MOVING: |dev@T - dev@T-40| = %.4f > tol %.4f (dev@T-40 %+.4f)'
                            % (abs(r['devT'] - r['devS']), r['tol'], r['devS']))
            fails[key] = '; '.join(legs) + (' HDEP' if r['hdep'] else '')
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
    L.append('  %d wall row(s) scored; %d failing (incl. unsolved arms / absent objects); %d MOVING (R70 settled leg);'
             ' %d HDEP pass(es) disclosed' % (walls, len(fails), nmov, len(hdep)))
    # ⚖ ROW N4.1 (2026-09-22): the permanent demand-composition arm is REPORT-only (no wall); its headline gaps are PRINTED here so the
    # disclosure travels with every D0 read. R0's are the reference (the backward regime is where the property was measured).
    n41 = {k: R['rows'][k] for k in R['rows'] if k[0] == 'LR5' and k[1] == 'eps_wdr_perm' and k[3] in ('AU_Y_GAP', 'AU_U_GAP', 'AU_I_AU')}
    if n41:
        cells = []
        for rg in regs:
            got = {k[3]: v['devT'] for k, v in n41.items() if k[2] == rg}
            if got:
                cells.append('%s Y-gap %+.3f / u-gap %+.3f pp / rate %+.3f' % (rg, got.get('AU_Y_GAP', float('nan')), got.get('AU_U_GAP', float('nan')), got.get('AU_I_AU', float('nan'))))
        L.append('  ⚖ N4.1 DISCLOSURE (no wall): world demand +1 % PERMANENT leaves at Q200 -- ' + ' | '.join(cells))
    # ⚖ ROW LD1 (2026-09-26): the permanent commodity-price-trend arm is REPORT-only (no wall); its headline gaps are PRINTED here so the
    # disclosure travels with every D0 read, mirroring N4.1 exactly (same three objects, same regimes, same Q200 read).
    nld1 = {k: R['rows'][k] for k in R['rows'] if k[0] == 'LR5' and k[1] == 'eps_tot_perm' and k[3] in ('AU_Y_GAP', 'AU_U_GAP', 'AU_I_AU')}
    if nld1:
        cells = []
        for rg in regs:
            got = {k[3]: v['devT'] for k, v in nld1.items() if k[2] == rg}
            if got:
                cells.append('%s Y-gap %+.3f / u-gap %+.3f pp / rate %+.3f' % (rg, got.get('AU_Y_GAP', float('nan')), got.get('AU_U_GAP', float('nan')), got.get('AU_I_AU', float('nan'))))
        L.append('  ⚖ LD1 DISCLOSURE (no wall): commodity-price trend +10 % PERMANENT leaves at Q200 -- ' + ' | '.join(cells))
    if convs:
        rat = sorted(abs(v[2]) / v[3] for v in convs.values() if v[3] > 0)
        worst = max(convs.items(), key=lambda kv: abs(kv[1][2]) / kv[1][3] if kv[1][3] > 0 else 0)
        L.append('  ⚖ R75 CONVERGING (accepted and DISCLOSED, not failed): %d row(s) -- R0 %d / MCE %d / HY %d; |d200|/tol median %.1f, max %.1f (%s: %+.4f -> %+.4f -> %+.4f)'
                 % (len(convs), sum(k[2] == 'R0' for k in convs), sum(k[2] == 'MCE' for k in convs), sum(k[2] == 'HY' for k in convs),
                    rat[len(rat) // 2] if rat else 0.0, rat[-1] if rat else 0.0, '/'.join(worst[0]), worst[1][0], worst[1][1], worst[1][2]))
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
    fam = []
    for k in new:
        r = R['rows'].get(k)
        if r96_family(k) and r is not None and r['tol'] > 0:
            ref = pin['ref'].get(k)
            cap = max(R96_CAP * r['tol'], abs(ref - r['req']) if ref is not None else 0.0)   # ⚖ R99: no worse than the record
            if abs(r['devT'] - r['req']) <= cap + SLACK:
                fam.append(k)
    for k in new:
        if k in fam:
            r = R['rows'][k]
            L.append('  ⚖ R96 FAMILY (a tipped slow-mode sibling: DISCLOSED, pinned OPEN by --repin, NOT a kill) %s: dev@Q100 %+.4f, '
                     'dev@Q160 %+.4f, dev@T %+.4f vs tol %.4f (%.2fx) -- %s' % ('/'.join(k), r['devH'], r['devS'], r['devT'], r['tol'],
                     abs(r['devT'] - r['req']) / r['tol'], fails[k]))
            if pin['ref'].get(k) is not None and abs(r['devT'] - r['req']) > R96_CAP * r['tol']:
                L.append('     ⚖ R99: beyond 3x tol but NO WORSE than the record (ref@T %+.4f) -- disclosed' % pin['ref'][k])
        else:
            L.append('  ⛔ NEW FAILURE %s: %s' % ('/'.join(k), fails[k]))
    new = [k for k in new if k not in fam]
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
        L.append('  D0: OPEN -- %d standing failure(s), each with its owner; no new failure%s'
                 % (len(fails), '' if not fam else ' (%d R96 family row(s) disclosed above)' % len(fam)))
    else:
        status = 'PASS'
        L.append('  D0: PASS -- every LR wall passes in every regime')
    return status, L, kill, fails, walls


def write_pin(path, fails, walls, report_rows, old, horizon=None):
    out = ['# lr_pin.txt -- D0 LONG-RUN NEUTRALITY ratchet (check_lr_neutrality.py).',
           '# PIN-CLASS: MIXED   (ROWS / LR_VAL are run-written numbers; LR_OPEN owners are adjudicated; Check PP governs row by row)',
           '# Written by --repin (a HAND action; the battery never re-pins). Charter: research/model_build/programmes/dd_form_production_2026-09-16/prompt.md §4.',
           '# ROWS    | n                                   wall rows scored; fewer on a later run is a KILL',
           '# LR_OPEN | wall | arm | regime | object | owner    a failure standing TODAY, with its owning row/phase; a NEW one is a KILL',
           '# LR_VAL  | wall | arm | regime | object | dev@T   the pinned terminal deviation of an OPEN row (disclosure only)',
           '# LR_REF  | wall | arm | regime | object | dev@T   R99: the record\'s dev@T for EVERY R96 family row (the no-worse cap)',
           '# HORIZON | T=n                              the horizon the pin was taken at (R70, register §1.-468);',
           '#                                            a pin and a report at DIFFERENT T are different instruments and',
           '#                                            the change in the open count between them is NOT a kill',
           '# repinned %s' % datetime.datetime.now().strftime('%Y-%m-%d %H:%M'),
           'HORIZON | T=%s' % ('?' if horizon is None else horizon),
           'ROWS | %d' % walls]
    for k in sorted(fails):
        out.append('LR_OPEN | %s | %s' % (' | '.join(k), old.get(k, R143_OWNER if tuple(k) in R143_ROWS else R96_OWNER if r96_family(k) else OWNER.get(k[0], 'unowned'))))
    for k in sorted(fails):
        if k in report_rows:
            out.append('LR_VAL | %s | %.6f' % (' | '.join(k), report_rows[k]['devT']))
    for k in sorted(report_rows):
        if r96_family(k) and report_rows[k].get('devT') is not None:
            out.append('LR_REF | %s | %.6f' % (' | '.join(k), report_rows[k]['devT']))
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
        write_pin(pp, fails, walls, R['rows'], parse_pin(pp)['open'], R['horizon'])
        print('RE-PINNED %s (%d open, %d rows)' % (pp, len(fails), walls))
    if status == 'NOT MEASURED':
        return 2          # ⭐ ROW W0.1: cannot read -- missing, truncated, or the pre-R70 11-field format
    return 1 if kill else 0


# ================================================================================ SELF-TEST
def _syn(rows, arms=None, token=True, legacy=False, horizon=200, diag=False):
    """⭐ ROW W0.1. A row is a 10-tuple (.., dH, dS, dT, word) or a 9-tuple (.., dH, dT, word), in which case
    dS = dT -- SETTLED BY CONSTRUCTION. That keeps every pre-R70 fixture (here and in check_three_regime.py:1258/1449)
    meaning exactly what it meant: a band test, with the settled leg neutral. `legacy=True` emits the pre-R70
    ELEVEN-field row, which is the fixture for the format refusal."""
    t = ['synthetic lr report', 'run stamp: synthetic | T=%d, half-horizon %d' % (horizon, horizon // 2)]
    for row in rows:
        if len(row) == 10:
            wall, arm, reg, obj, req, tol, dH, dS, dT, word = row
        else:
            wall, arm, reg, obj, req, tol, dH, dT, word = row
            dS = dT
        if legacy:
            t.append('  LRROW | %s | %s | %s | %-22s | %% | %+8.4f | %.4f | %+9.4f | %+9.4f | %s'
                     % (wall, arm, reg, obj, req, tol, dH, dT, word))
        else:
            t.append('  LRROW | %s | %s | %s | %-22s | %% | %+8.4f | %.4f | %+9.4f | %+9.4f | %+9.4f | %s'
                     % (wall, arm, reg, obj, req, tol, dH, dS, dT, word))
    for (arm, reg, st) in (arms or []):
        t.append('  LRARM | %s | %s | %s | synthetic' % (arm, reg, st))
    if diag:
        t.append('LR NEUTRALITY PROBE (DIAGNOSTIC -- NOT SCOREABLE): synthetic')
    elif token:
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
    # ⚖ R96 (§1.-591): a NEW family failure within 3x tol is disclosed, not killed; beyond 3x it kills; outside the family it kills.
    f1 = [('LR3', 'eps_pibar_au', 'MCE', 'AU_IG', 0.0, 0.01, -0.0318, -0.0290, -0.0165, 'FAIL')]
    case('S18 R96: a new family row within 3x tol -> OPEN, disclosed, NO kill', _syn(f1), 'ROWS | 1\n', 'OPEN', False, 'R96 FAMILY')
    f2 = [('LR3', 'eps_pibar_au', 'MCE', 'AU_IG', 0.0, 0.01, -0.0600, -0.0500, -0.0450, 'FAIL')]
    case('S19 R96: a new family row BEYOND 3x tol still KILLS', _syn(f2), 'ROWS | 1\n', 'FAIL', True, 'NEW FAILURE LR3/eps_pibar_au/MCE/AU_IG')
    f3 = [('LR3', 'eps_s', 'MCE', 'AU_IG', 0.0, 0.01, -0.0318, -0.0290, -0.0165, 'FAIL')]
    case('S20 R96: the same row on an arm OUTSIDE the family still KILLS', _syn(f3), 'ROWS | 1\n', 'FAIL', True, 'NEW FAILURE LR3/eps_s/MCE/AU_IG')
    # ⚖ R143 (§1.-687): the two ruled LR4 rows are family rows; a neighbouring LR4 row (another regime or object) still KILLS.
    f4 = [('LR4', 'eps_pibar_perm', 'HY', 'AU_KB_NM', 0.0, 0.05, 0.2027, 0.2127, 0.1235, 'FAIL')]
    case('S23 R143: a new LR4/eps_pibar_perm/HY/AU_KB_NM failure within 3x tol -> OPEN, disclosed, NO kill', _syn(f4), 'ROWS | 1\n', 'OPEN', False, 'R96 FAMILY')
    # R203 (§1.-775) moved LR4/eps_pibar_perm/MCE/AU_KB_NM INTO the family, so S24's control is now the MCE row of the OTHER capital object (AU_K),
    # which stays outside it, and S24b asserts the ruled row is disclosed.
    # R385 (§1.-1086) moved LR4/eps_pibar_perm/MCE/AU_K INTO the family too, so S24's control is now the R0 row of the same object (R0 stays
    # outside the ruled set), and S24c asserts the ruled MCE AU_K row (RVXL2's numbers) is disclosed.
    f5 = [('LR4', 'eps_pibar_perm', 'R0', 'AU_K', 0.0, 0.05, 0.2027, 0.2127, 0.1235, 'FAIL')]
    case('S24 R143/R203/R385: a row of the arm OUTSIDE the ruled set (R0 AU_K) still KILLS', _syn(f5), 'ROWS | 1\n', 'FAIL', True, 'NEW FAILURE LR4/eps_pibar_perm/R0/AU_K')
    f5c = [('LR4', 'eps_pibar_perm', 'MCE', 'AU_K', 0.0, 0.05, 0.0398, 0.0742, 0.0503, 'FAIL')]
    case('S24c R385: the ruled MCE AU_K row (RVXL2 numbers) -> OPEN, disclosed, NO kill', _syn(f5c), 'ROWS | 1\n', 'OPEN', False, 'R96 FAMILY')
    f5b = [('LR4', 'eps_pibar_perm', 'MCE', 'AU_KB_NM', 0.0, 0.05, 0.1540, 0.1505, 0.0877, 'FAIL')]
    case('S24b R203: the ruled MCE AU_KB_NM row (DB5L1 numbers) -> OPEN, disclosed, NO kill', _syn(f5b), 'ROWS | 1\n', 'OPEN', False, 'R96 FAMILY')
    f6 = [('LR4', 'eps_pibar_perm', 'HY', 'AU_YER', 0.0, 0.05, 0.2027, 0.2127, 0.1235, 'FAIL')]
    case('S25 R143: another LR4 object in HY still KILLS', _syn(f6), 'ROWS | 1\n', 'FAIL', True, 'NEW FAILURE LR4/eps_pibar_perm/HY/AU_YER')
    # ⚖ R99: beyond 3x tol, but no worse than the record's LR_REF -> disclosed; worse than it -> still a kill.
    case('S21 R99: beyond 3x tol but NO WORSE than the record -> OPEN, no kill', _syn(f2), 'ROWS | 1\nLR_REF | LR3 | eps_pibar_au | MCE | AU_IG | -0.050000\n', 'OPEN', False, 'R99')
    case('S22 R99: beyond 3x tol and WORSE than the record -> KILL', _syn(f2), 'ROWS | 1\nLR_REF | LR3 | eps_pibar_au | MCE | AU_IG | -0.040000\n', 'FAIL', True, 'NEW FAILURE LR3/eps_pibar_au/MCE/AU_IG')
    case('S5 a truncated report -> NOT MEASURED, no kill', _syn(good, token=False), 'ROWS | 2\n', 'NOT MEASURED', False)
    case('S6 a shrinking row set -> KILL', _syn(good[:1] + good[2:]), 'ROWS | 2\n', 'FAIL', True, 'ROW SET SHRANK')
    case('S7 a NEW unsolved arm -> KILL', _syn(good, arms=[('eps_c', 'MCE', 'ABSENT')]), 'ROWS | 2\n', 'FAIL', True, '*SOLVE*')
    lie = [('LR1', 'pop', 'R0', 'AU_YER', 1.0, 0.02, 0.5, 0.5, 'PASS')] + good[1:]
    case('S8 a printed PASS whose numbers fail -> recomputed FAIL + MISMATCH', _syn(lie), 'ROWS | 2\n', 'FAIL', True, 'VERDICT MISMATCH')
    hd = [('LR1', 'pop', 'R0', 'AU_YER', 1.0, 0.02, 0.5, 1.0, 'PASS HDEP')] + good[1:]
    case('S9 an HDEP pass is disclosed, not failed', _syn(hd), 'ROWS | 2\n', 'PASS', False, '1 HDEP')
    case('S10 a HEALED pinned row is disclosed, no kill', _syn(good), 'ROWS | 2\nLR_OPEN | LR3 | eps_c | HY | AU_K | Phase N2\n',
         'PASS', False, 'HEALED')
    # ⚖ R75 / ROW W0.5 -- the CONVERGING clause. A converging row is ACCEPTED; one that does not halve, or crosses, still FAILS.
    cv = good[:1] + [('LR3', 'eps_c', 'HY', 'AU_K', 0.0, 0.01, 0.40, 0.25, 0.15, 'FAIL')] + good[2:]
    case('S15 R75: monotone, same sign, at least halving -> ACCEPTED even when the report printed FAIL', _syn(cv), 'ROWS | 2\n', 'PASS', False, 'R75 CONVERGING')
    slow = good[:1] + [('LR3', 'eps_c', 'HY', 'AU_K', 0.0, 0.01, 0.40, 0.35, 0.30, 'FAIL')] + good[2:]
    case('S16 R75: converging SLOWER than halving -> FAIL (the wall stands)', _syn(slow), 'ROWS | 2\n', 'FAIL', True, 'NEW FAILURE LR3/eps_c/HY/AU_K')
    cross = good[:1] + [('LR3', 'eps_c', 'HY', 'AU_K', 0.0, 0.01, 0.40, 0.10, -0.05, 'FAIL')] + good[2:]
    case('S17 R75: crosses zero -> FAIL (wrong-signed at T)', _syn(cross), 'ROWS | 2\n', 'FAIL', True, 'NEW FAILURE LR3/eps_c/HY/AU_K')
    # ⭐⭐ R70 / ROW W0.1 -- the SETTLED leg and the format refusal. ⚠ The workflow names these S10/S11; S10 was already
    # taken by the HEALED case above, so they are S11/S12 (and S13, the mismatch path the settled leg opens up).
    mov = [('LR1', 'pop', 'R0', 'AU_YER', 1.0, 0.02, 0.90, 0.95, 1.005, 'MOVING')] + good[1:]
    case('S11 INSIDE THE BAND but MOVING -> FAIL (R70 settled clause)', _syn(mov), 'ROWS | 2\n', 'FAIL', True,
         'MOVING: |dev@T - dev@T-40| = 0.0550 > tol 0.0200')
    case('S12 a PRE-R70 11-field report -> CANNOT READ, never a pass, never a kill', _syn(good, legacy=True), 'ROWS | 2\n',
         'NOT MEASURED', False, 'PRE-R70 REPORT FORMAT')
    lie2 = [('LR1', 'pop', 'R0', 'AU_YER', 1.0, 0.02, 0.90, 0.95, 1.005, 'PASS')] + good[1:]
    case('S13 a printed PASS that the settled leg FAILS -> recomputed FAIL + MISMATCH', _syn(lie2), 'ROWS | 2\n',
         'FAIL', True, 'VERDICT MISMATCH')
    # ⭐ ROW W0.3 (R71): a COMPLETE diagnostic run is NOT MEASURED, but it is not a TRUNCATION and must not say so.
    case('S14 a COMPLETE diagnostic run -> NOT MEASURED, and NOT reported as unfinished',
         _syn(good, token=False, diag=True), 'ROWS | 2\n', 'NOT MEASURED', False, 'DIAGNOSTIC RUN -- the probe FINISHED')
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
