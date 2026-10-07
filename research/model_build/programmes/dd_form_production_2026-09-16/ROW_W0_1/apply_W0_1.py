#!/usr/bin/env python3
"""apply_W0_1.py -- ROW W0.1: R70 in the instrument (T=200, the SETTLED clause, the 12th field).

Every anchor is asserted EXACTLY ONCE before it is replaced. --root defaults to the REAL repo, so
smoke on a clone with --root <clone> (feedback_apply_script_clone_path).
"""
import os, sys, io

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__))))
if '--root' in sys.argv:
    ROOT = os.path.abspath(sys.argv[sys.argv.index('--root') + 1])
else:
    ROOT = '/Users/davidstephan/Documents/AUSPAC'

def patch(relpath, edits):
    p = os.path.join(ROOT, relpath)
    t = io.open(p, encoding='utf-8').read()
    for i, (old, new) in enumerate(edits):
        n = t.count(old)
        assert n == 1, '%s edit %d: anchor occurs %d times, expected 1:\n---\n%s\n---' % (relpath, i, n, old[:300])
        t = t.replace(old, new)
    io.open(p, 'w', encoding='utf-8').write(t)
    print('patched %s (%d edits)' % (relpath, len(edits)))

# ============================================================ 1. lr_probe.m
E = []

# --- 1a. the horizon and the settlement window
E.append(("""global M_ options_
T = 400;
% ⭐ LR_T (2026-09-18): the solved horizon, overridable for DIAGNOSIS. The charter's walls are read at
% T = 400; a longer T is how you tell a SLOW MODE from a PERMANENT LEVEL, which is the question N1.3 left
% open (§1.-462) and which MCE's real wage now poses directly (+0.174 @Q200, +0.463 @Q400, target +1.00).
% Like LR_DIAG/LR_REGIMES/LR_ARMS it DOWNGRADES THE TOKEN: a run at a non-charter horizon is not D0.
tk = getenv('LR_T'); if ~isempty(tk), T = str2double(tk); assert(isfinite(T) && T >= 50 && T == fix(T), 'lr_probe: LR_T must be an integer >= 50'); end
H = T/2;
ABSF = 0.01;              % LR3 absolute floor: 1e-4 in log/fraction units = 0.01 in % / pp units""",
"""global M_ options_
% ⭐⭐ R70 -- THE HORIZON (PRINCIPAL RULING, register §1.-468; STANDING_CLAUSES v9), ROW W0.1, 2026-09-19:
% "on the horizon, let's make it T=200; if it hasn't converged by then it never will." T = 200 is THE ONLY
% SCOREABLE HORIZON. The charter's §11.9 (T = 400) and v6's "at T = 400" are SUPERSEDED. Half-horizon = Q100.
T = 200;
TSCORE = 200;             % the scoreable horizon; the token below downgrades on T ~= TSCORE
% ⭐ LR_T (2026-09-18, re-scoped by R70): the solved horizon, overridable for DIAGNOSIS ONLY. A longer T is how
% you tell a SLOW MODE from a PERMANENT LEVEL (§1.-462) -- but under R70 a slow mode is a DEFECT owned by row
% N2.2, and NO ROW MAY PROPOSE A LONGER HORIZON AS ITS REMEDY. ⚖ The token downgrade now fires on T ~= 200, NOT
% on LR_T being set: the token must describe the HORIZON THAT WAS SOLVED, not which knob set it, so LR_T=200 is
% scoreable and LR_T=800 is not. No T = 200 verdict is re-litigated with a longer-horizon number (v9).
tk = getenv('LR_T'); if ~isempty(tk), T = str2double(tk); assert(isfinite(T) && T >= 50 && T == fix(T), 'lr_probe: LR_T must be an integer >= 50'); end
H = T/2;
% ⭐⭐ THE SETTLED CLAUSE (R70's second sentence; PROVISIONAL implementing convention, §1.-468, reversible by a
% register entry). "Converged by Q200 or failed": a wall row passes only if it is inside tolerance at T AND has
% not MOVED by more than that same tolerance over the last SETW quarters, |x(T) - x(T-SETW)| <= tol. A row inside
% the band but still TRAVELLING through it is a FAIL (verdict word MOVING), not a disclosure. HDEP (the half
% horizon outside tolerance) stays a printed disclosure. SETW is literal 40 quarters, not a fraction of T.
SETW = 40;
S = T - SETW; assert(S >= 1, 'lr_probe: T must exceed the settlement window SETW=%d', SETW);
ABSF = 0.01;              % LR3 absolute floor: 1e-4 in log/fraction units = 0.01 in % / pp units"""))

# --- 1b. the run-stamp / row-format / verdict-legend header
E.append(("""frep('run stamp: %s | consumption_joint.mod %s | T=%d, half-horizon %d\\n', ...
     char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), strtrim(sha(1:min(12,end))), T, H);
frep('row format: LRROW | wall | arm | regime | object | unit | required | tol | dev@T/2 | dev@T | verdict\\n');
frep('verdict: PASS/FAIL on the dev@T (terminal); HDEP appended when dev@T/2 is outside tol of required (horizon dependence);\\n');""",
"""frep('run stamp: %s | consumption_joint.mod %s | T=%d, half-horizon %d, settlement window %d (x(T) vs x(%d))\\n', ...
     char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), strtrim(sha(1:min(12,end))), T, H, SETW, S);
frep('R70 (register §1.-468): T=%d is the ONLY scoreable horizon; this run is %s\\n', TSCORE, ...
     ternary(T == TSCORE, 'AT the scoreable horizon', 'DIAGNOSTIC -- NOT SCOREABLE (horizon)'));
frep('row format: LRROW | wall | arm | regime | object | unit | required | tol | dev@T/2 | dev@T-%d | dev@T | verdict\\n', SETW);
frep('verdict: PASS = inside tol at T AND SETTLED (|dev@T - dev@T-%d| <= tol). MOVING = inside the band but still\\n', SETW);
frep('travelling through it -- a FAIL (R70). FAIL = outside tol at T, with MOVING appended when it is also unsettled.\\n');
frep('HDEP appended when dev@T/2 is outside tol of required (horizon dependence);\\n');"""))

# --- 1c. the ABSENT row printf (11 -> 12 fields)
E.append(("""                frep('  LRROW | %s | %s | %s | %-22s | %-6s | %8s | %6s | %9s | %9s | ABSENT\\n', A(k).wall, A(k).id, rg, key, unit, '-', '-', '-', '-');""",
"""                frep('  LRROW | %s | %s | %s | %-22s | %-6s | %8s | %6s | %9s | %9s | %9s | ABSENT\\n', A(k).wall, A(k).id, rg, key, unit, '-', '-', '-', '-', '-');"""))

# --- 1d. the verdict and the scored row printf
E.append(("""            if strcmp(cls, 'report')
                v = 'REPORT'; nrep = nrep + 1;
            else
                okT = abs(x(T) - rT) <= tolT + 1e-12;
                v = ternary(okT, 'PASS', 'FAIL');
                if abs(x(H) - rH) > tolT + 1e-12, v = [v ' HDEP']; end
                if okT, npass = npass + 1; else, nfail = nfail + 1; FAILS{end+1} = sprintf('%s/%s/%s', A(k).id, rg, key); end %#ok<AGROW>
            end
            frep('  LRROW | %s | %s | %s | %-22s | %-6s | %+10.6f | %8s | %+11.6f | %+11.6f | %s\\n', ...
                 A(k).wall, A(k).id, rg, key, unit, rT, tolstr, x(H), x(T), v);""",
"""            if strcmp(cls, 'report')
                v = 'REPORT'; nrep = nrep + 1;
            else
                okT = abs(x(T) - rT) <= tolT + 1e-12;                % the BAND, as before
                okS = abs(x(T) - x(S)) <= tolT + 1e-12;              % ⭐ R70 SETTLED: same tol, last SETW quarters
                if okT && okS,       v = 'PASS';
                elseif okT,          v = 'MOVING';                   % inside the band, still travelling => FAIL (v9)
                elseif okS,          v = 'FAIL';
                else,                v = 'FAIL MOVING';              % outside AND unsettled -- both disclosed
                end
                if abs(x(H) - rH) > tolT + 1e-12, v = [v ' HDEP']; end
                if okT && okS, npass = npass + 1; else, nfail = nfail + 1; FAILS{end+1} = sprintf('%s/%s/%s', A(k).id, rg, key); end %#ok<AGROW>
            end
            frep('  LRROW | %s | %s | %s | %-22s | %-6s | %+10.6f | %8s | %+11.6f | %+11.6f | %+11.6f | %s\\n', ...
                 A(k).wall, A(k).id, rg, key, unit, rT, tolstr, x(H), x(S), x(T), v);"""))

# --- 1e. the token downgrade: LR_T set -> T ~= TSCORE
# ⭐ R70/W0.1: the horizon leg of the token is T ~= TSCORE, NOT "LR_T is set" -- LR_T=200 IS scoreable.
E.append(("""     ternary(DIAG || numel(REGSEL) < 3 || ~isempty(ARMSEL) || ~isempty(getenv('AUSPAC_RES_CARRY')) || ~isempty(getenv('AUSPAC_RES_DECAY')) || ~isempty(getenv('AUSPAC_G_QNM')) || ~isempty(getenv('AUSPAC_G_TYPED')) || ~isempty(getenv('LR_T')), 'LR NEUTRALITY PROBE (DIAGNOSTIC -- NOT SCOREABLE)', 'LR NEUTRALITY PROBE'), ...""",
"""     ternary(DIAG || numel(REGSEL) < 3 || ~isempty(ARMSEL) || ~isempty(getenv('AUSPAC_RES_CARRY')) || ~isempty(getenv('AUSPAC_RES_DECAY')) || ~isempty(getenv('AUSPAC_G_QNM')) || ~isempty(getenv('AUSPAC_G_TYPED')) || T ~= TSCORE, 'LR NEUTRALITY PROBE (DIAGNOSTIC -- NOT SCOREABLE)', 'LR NEUTRALITY PROBE'), ..."""))

# --- 1f. VARS: add the two STOCK objects
E.append(("""        'AU_PI_AU','AU_I_AU','AU_I10Y_GAP','AU_W','AU_RW_L','AU_S_GAP','AU_S_BAR','AU_B_ROW','AU_B_G','AU_GOV_DEBT_RES', ...
        'AU_NFA_BAR','AU_UBAR_EFF','AU_PIBAR'};""",
"""        'AU_PI_AU','AU_I_AU','AU_I10Y_GAP','AU_W','AU_RW_L','AU_S_GAP','AU_S_BAR','AU_B_ROW','AU_B_G','AU_GOV_DEBT_RES', ...
        'AU_NFA_BAR','AU_UBAR_EFF','AU_PIBAR', ...
        'AU_W_G_GAP','AU_NFA'};   % ⭐ ROW W0.1: the two STOCK RATIOS row N2.1b would WALL. AU_W_G_GAP is compiled today
                                  % (consumption_joint.mod:2613, the discounted accumulation of AU_B_G); AU_NFA does NOT
                                  % exist yet -- row N2.1 builds it, and until then lr_obj's has() guard prints ABSENT.
                                  % Printed as REPORT so N2.1b/N2.3 can be MEASURED from the report, MATLAB-free."""))

# --- 1g. lr_obj: the two stock objects' unit bridges
E.append(("""  case {'AU_GOV_DEBT_RES','AU_NFA_BAR'}
    unit = 'raw'; ok = has(key); if ok, x = dv(key); end""",
"""  case {'AU_GOV_DEBT_RES','AU_NFA_BAR'}
    unit = 'raw'; ok = has(key); if ok, x = dv(key); end
  case {'AU_W_G_GAP','AU_NFA'}     % ⭐ ROW W0.1: STOCK RATIOS, FRACTION class -> %GDP. The *100 bridge is VISIBLE.
    % AU_W_G_GAP = AU_B_G + AU_W_G_GAP(-1)*exp(-(g_y+pi_ss)/100) (consumption_joint.mod:2613): AU_B_G is a
    % FRACTION-of-GDP flow (the same object cum_B_G cumulates with its own *100), so the stock is fraction class too.
    % ⚠ Unlike cum_B_ROW/cum_B_G these are RATIOS, not cumulated flows: the unit is %GDP, not %GDPq.
    unit = '%GDP'; ok = has(key); if ok, x = 100*dv(key); end"""))

# --- 1h. the REPORT lists: supply arms (RPT), LR4, LR3
E.append(("""RPT = {'AU_QN_G_L','RER','AU_PQ','AU_X','AU_W','cum_B_ROW','cum_B_G','AU_GOV_DEBT_RES','AU_NFA_BAR','K_over_YSTAR'};""",
"""RPT = {'AU_QN_G_L','RER','AU_PQ','AU_X','AU_W','cum_B_ROW','cum_B_G','AU_GOV_DEBT_RES','AU_NFA_BAR','K_over_YSTAR', ...
       'AU_W_G_GAP','AU_NFA'};   % ⭐ ROW W0.1: the stock ratios, REPORTED. Walling them is row N2.1b's question, not this row's."""))

E.append(("""    W = add(W, {'AU_PIBAR','AU_PQ','AU_W','AU_I10Y_GAP','AU_QN_G_L','cum_B_ROW','cum_B_G','AU_GOV_DEBT_RES'}, NaN, NaN, 'report');""",
"""    W = add(W, {'AU_PIBAR','AU_PQ','AU_W','AU_I10Y_GAP','AU_QN_G_L','cum_B_ROW','cum_B_G','AU_GOV_DEBT_RES', ...
                'AU_W_G_GAP','AU_NFA'}, NaN, NaN, 'report');   % ⭐ ROW W0.1"""))

E.append(("""    W = add(W, {'cum_B_ROW','cum_B_G','AU_GOV_DEBT_RES','AU_NFA_BAR'}, 0, NaN, 'lr3');
    W = add(W, {'AU_PIBAR','AU_PQ','AU_PQ_NM','AU_W','AU_PI_AU','AU_I_AU','AU_QN_G_L'}, NaN, NaN, 'report');""",
"""    W = add(W, {'cum_B_ROW','cum_B_G','AU_GOV_DEBT_RES','AU_NFA_BAR'}, 0, NaN, 'lr3');
    % ⭐ ROW W0.1: the STOCK RATIOS are REPORTED here, not walled. ⚖ Row N2.1b's question is whether LR3 should wall
    % THESE and demote the two cumulated flow integrals above to REPORT (ECB-MC / FR-BDF stabilise STOCKS). That
    % argument is made from the convention BEFORE N2.1's battery, so it cannot be read as making a row pass.
    W = add(W, {'AU_PIBAR','AU_PQ','AU_PQ_NM','AU_W','AU_PI_AU','AU_I_AU','AU_QN_G_L','AU_W_G_GAP','AU_NFA'}, NaN, NaN, 'report');"""))

# --- 1i. the header prose: the T=400 conventions note
E.append(("""%   LR3  every temporary arm of the class set: every real LEVEL and STOCK RATIO back to baseline""",
"""%   LR3  every temporary arm of the class set: every real LEVEL and STOCK RATIO back to baseline"""))
E.pop()   # no-op guard removed; prose edit handled below

E.append(("""% ⛔ N0 FIXES NOTHING. It measures; a FAIL here is the baseline every later row is scored against.""",
"""% ⛔ N0 FIXES NOTHING. It measures; a FAIL here is the baseline every later row is scored against.
%
% ⭐⭐ R70, 2026-09-19 (register §1.-468, STANDING_CLAUSES v9, ROW W0.1): THE HORIZON IS T = 200 AND CONVERGENCE IS PART
% OF THE WALL. Every row above is read at T = 200 (half-horizon Q100) and passes only if it is inside tolerance there
% AND SETTLED -- |x(T) - x(T-40)| <= the same tolerance. A row inside the band but still travelling through it prints
% MOVING and counts as a FAIL. That is the ruling's second clause ("if it hasn't converged by then it never will") made
% operational; the convention is PROVISIONAL and a register entry reverses it."""))

# --- 1j. ⚠ LATENT DEFECT found while building this row: the ABSENT branch prints the verdict word ABSENT for
#         EVERY class, and check_lr_neutrality.py:111 scores ANY ABSENT row as a failure. That is right for a WALL
#         row (a wall cannot pass by leaving the table) and WRONG for a REPORT row, which is never scored at all.
#         It has never fired -- L104A has 1402 LRROW lines and ZERO ABSENT -- but W0.1 adds AU_NFA, which row N2.1
#         has yet to build, so it would fire ~42 times and read as a D0 KILL. The class is in scope here; use it.
E.append(("""            if ~okobj
                frep('  LRROW | %s | %s | %s | %-22s | %-6s | %8s | %6s | %9s | %9s | %9s | ABSENT\\n', A(k).wall, A(k).id, rg, key, unit, '-', '-', '-', '-', '-');
                continue
            end""",
"""            if ~okobj
                % \u2b50 ROW W0.1: the verdict WORD carries the class. A REPORT object that is not in this regime's
                % compiled model prints 'REPORT ABSENT' -- first word REPORT, so the scoreboard skips it, as it skips
                % every other REPORT row. A WALL object that is missing still prints 'ABSENT' and still FAILS.
                frep('  LRROW | %s | %s | %s | %-22s | %-6s | %8s | %6s | %9s | %9s | %9s | %s\\n', A(k).wall, A(k).id, rg, key, unit, '-', '-', '-', '-', '-', ...
                     ternary(strcmp(cls, 'report'), 'REPORT ABSENT', 'ABSENT'));
                continue
            end"""))

patch('auspac/probes/lr_probe.m', E)

# ============================================================ 2. check_lr_neutrality.py
C = []

# --- 2a. the docstring: R70, the settled clause, the format refusal, the exit codes
C.append(('''⚠ STATED LIMITS.
  (1) It sees only the terminal and half-horizon values the probe printed; a wall passing at T with a large T/2 deviation is
      flagged HDEP (horizon-dependent) and DISCLOSED, never failed -- the charter walls the terminal.
  (2) The probe's stock objects for NFA and government debt are PROXIES (cumulated flow balances, AU_NFA_BAR, the revenue
      residual stock); the auspac carries no NFA or debt STOCK (ledger row 8.1). A pass on a proxy is a pass on the proxy.
  (3) A truncated report (no completion token) is NOT MEASURED -- never a pass, never a kill.
''', '''⭐⭐ R70 -- THE HORIZON AND THE SETTLED CLAUSE (PRINCIPAL RULING, register §1.-468; STANDING_CLAUSES v9; ROW W0.1, 2026-09-19).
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
      residual stock); the auspac carries no NFA or debt STOCK (ledger row 8.1). A pass on a proxy is a pass on the proxy.
  (3) A truncated report (no completion token) is NOT MEASURED -- never a pass, never a kill.
  (4) ⚠ THE SETTLED LEG IS TWO POINTS, NOT A PATH. It reads x(T) and x(T-40) only, so a path OSCILLATING with a period near
      40 quarters (or any multiple) can sit at the same value at both reads and score SETTLED while still moving. It catches
      a MONOTONE drift through the band, which is the case R70 is about (§1.-462's ~281-quarter half-life mode); it cannot
      certify convergence. Nor is a settled row a converged one -- it is a row that has stopped moving at THIS resolution.
  (5) It cannot see whether 40 quarters is the right window. That number is v9's literal text, not a measurement.
'''))

C.append(("""EXIT:   0 no kill, 1 a D0 kill, 2 cannot read.""",
"""EXIT:   0 no kill, 1 a D0 kill, 2 cannot read (missing, truncated, or the pre-R70 11-field format).
        ⚠ Exit 2 was DOCUMENTED here from the start and never implemented -- every NOT MEASURED path returned 0. ROW W0.1
        implements it. Nothing in the battery calls this file's main(); check_three_regime.py calls evaluate() and reads the
        STATUS STRING, which is unchanged ('NOT MEASURED'), so no caller's contract moves."""))

# --- 2b. parse_report: the 12th field, the legacy refusal, the horizon
C.append(('''def parse_report(text):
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
    return dict(rows=rows, arms=arms, why=why, token=(TOKEN in text))''',
'''def parse_report(text):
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
    m = re.search(r'\\bT=(\\d+)', text)
    return dict(rows=rows, arms=arms, why=why, token=(TOKEN in text), legacy=legacy,
                horizon=int(m.group(1)) if m else None)'''))

# --- 2c. parse_pin: read the pinned horizon
C.append(("""    pin = dict(exists=False, open={}, rows=None, val={})
    if not os.path.exists(path):
        return pin
    pin['exists'] = True
    for ln in open(path, encoding='utf-8'):
        s = ln.strip()
        if not s or s.startswith('#'):
            continue
        f = [x.strip() for x in s.split('|')]
        if f[0] == 'ROWS' and len(f) >= 2:""",
"""    pin = dict(exists=False, open={}, rows=None, val={}, horizon=None)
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
        elif f[0] == 'ROWS' and len(f) >= 2:"""))

# --- 2d. evaluate: refuse the legacy format
C.append(("""    if not R['token']:""",
"""    if R['legacy']:
        # ⛔ ROW W0.1 / R70. The pre-R70 11-field row has no dev@T-40, so the SETTLED leg cannot be recomputed. A report
        # that cannot be scored at the live wall is NOT MEASURED and exits 2 -- never a pass, never a kill.
        L.append('  ⛔ PRE-R70 REPORT FORMAT: %d LRROW line(s) carry 11 fields (no dev@T-40 column). The SETTLED leg of'
                 % R['legacy'])
        L.append('     R70 (register §1.-468) CANNOT BE RECOMPUTED from them. CANNOT READ -- re-run the probe. NOT MEASURED.')
        return 'NOT MEASURED', L, False, {}, 0
    if not R['token']:"""))

# --- 2e. evaluate: the horizon disclosure
C.append(("""    fails, mism, hdep = {}, [], []
    walls = 0""",
"""    # ⭐ ROW W0.1: the horizon is DISCLOSED, never a kill. R70: the T = 400 count is history and the change between the two
    # instruments is a DIFFERENT INSTRUMENT, not a regression (§1.-468). The probe's own token already refuses T != 200.
    if R['horizon'] is not None:
        L.append('  horizon: report T=%d%s' % (R['horizon'], '' if R['horizon'] == 200 else '  ⚠ NOT the scoreable T=200 (R70)'))
    if R['horizon'] is not None and pin.get('horizon') and pin['horizon'] != R['horizon']:
        L.append('  ⚠ HORIZON CHANGED: pin taken at T=%d, report at T=%d -- DIFFERENT INSTRUMENTS. Any change in the open'
                 % (pin['horizon'], R['horizon']))
        L.append('     count is NOT a kill (R70, §1.-468); re-pin by hand citing the ruling.')

    fails, mism, hdep = {}, [], []
    walls = 0"""))

# --- 2f. the recomputation: band AND settled
C.append(("""        walls += 1
        ok = abs(r['devT'] - r['req']) <= r['tol'] + SLACK if all(x == x for x in (r['devT'], r['req'], r['tol'])) else False
        if (r['word'] == 'PASS') != ok:
            mism.append('%s: printed %s, recomputed %s (dev@T %+.4f, req %+.4f, tol %.4f)'
                        % ('/'.join(key), r['word'], 'PASS' if ok else 'FAIL', r['devT'], r['req'], r['tol']))
        if not ok:
            fails[key] = 'dev@T %+.4f vs required %+.4f (tol %.4f)%s' % (r['devT'], r['req'], r['tol'], ' HDEP' if r['hdep'] else '')
        elif r['hdep']:
            hdep.append('/'.join(key))""",
"""        walls += 1
        # ⭐ R70, ROW W0.1: TWO legs, both recomputed from the printed numbers. BAND as before; SETTLED is
        # |dev@T - dev@T-40| <= the SAME tol. A row passes only if both hold.
        nums = all(x == x for x in (r['devT'], r['req'], r['tol'], r.get('devS', float('nan'))))
        band = abs(r['devT'] - r['req']) <= r['tol'] + SLACK if nums else False
        settled = abs(r['devT'] - r['devS']) <= r['tol'] + SLACK if nums else False
        ok = band and settled
        nmov += 0 if settled else 1
        if (r['word'] == 'PASS') != ok:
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
            hdep.append('/'.join(key))"""))

C.append(("""    fails, mism, hdep = {}, [], []
    walls = 0
    for key, r in sorted(R['rows'].items()):""",
"""    fails, mism, hdep = {}, [], []
    walls = 0
    nmov = 0
    for key, r in sorted(R['rows'].items()):"""))

# --- 2g. the summary line names the MOVING count
C.append(("""    L.append('  %d wall row(s) scored; %d failing (incl. unsolved arms / absent objects); %d HDEP pass(es) disclosed'
             % (walls, len(fails), len(hdep)))""",
"""    L.append('  %d wall row(s) scored; %d failing (incl. unsolved arms / absent objects); %d MOVING (R70 settled leg);'
             ' %d HDEP pass(es) disclosed' % (walls, len(fails), nmov, len(hdep)))"""))

# --- 2h. write_pin: stamp the horizon
C.append(("""def write_pin(path, fails, walls, report_rows, old):""",
"""def write_pin(path, fails, walls, report_rows, old, horizon=None):"""))

C.append(("""           '# repinned %s' % datetime.datetime.now().strftime('%Y-%m-%d %H:%M'),
           'ROWS | %d' % walls]""",
"""           '# HORIZON | T=n                              the horizon the pin was taken at (R70, register §1.-468);',
           '#                                            a pin and a report at DIFFERENT T are different instruments and',
           '#                                            the change in the open count between them is NOT a kill',
           '# repinned %s' % datetime.datetime.now().strftime('%Y-%m-%d %H:%M'),
           'HORIZON | T=%s' % ('?' if horizon is None else horizon),
           'ROWS | %d' % walls]"""))

C.append(("""        R = parse_report(open(rp, encoding='utf-8', errors='replace').read())
        write_pin(pp, fails, walls, R['rows'], parse_pin(pp)['open'])""",
"""        R = parse_report(open(rp, encoding='utf-8', errors='replace').read())
        write_pin(pp, fails, walls, R['rows'], parse_pin(pp)['open'], R['horizon'])"""))

# --- 2i. main: exit 2 on cannot-read
C.append(("""    if '--repin' in argv and status != 'NOT MEASURED':
        R = parse_report(open(rp, encoding='utf-8', errors='replace').read())
        write_pin(pp, fails, walls, R['rows'], parse_pin(pp)['open'], R['horizon'])
        print('RE-PINNED %s (%d open, %d rows)' % (pp, len(fails), walls))
    return 1 if kill else 0""",
"""    if '--repin' in argv and status != 'NOT MEASURED':
        R = parse_report(open(rp, encoding='utf-8', errors='replace').read())
        write_pin(pp, fails, walls, R['rows'], parse_pin(pp)['open'], R['horizon'])
        print('RE-PINNED %s (%d open, %d rows)' % (pp, len(fails), walls))
    if status == 'NOT MEASURED':
        return 2          # ⭐ ROW W0.1: cannot read -- missing, truncated, or the pre-R70 11-field format
    return 1 if kill else 0"""))

# --- 2j. _syn: 12 fields, 9- or 10-tuples, and a legacy mode for the format control
C.append(('''def _syn(rows, arms=None, token=True):
    t = ['synthetic lr report']
    for (wall, arm, reg, obj, req, tol, dH, dT, word) in rows:
        t.append('  LRROW | %s | %s | %s | %-22s | %% | %+8.4f | %.4f | %+9.4f | %+9.4f | %s' % (wall, arm, reg, obj, req, tol, dH, dT, word))
    for (arm, reg, st) in (arms or []):
        t.append('  LRARM | %s | %s | %s | synthetic' % (arm, reg, st))
    if token:
        t.append('LR NEUTRALITY PROBE: synthetic')
    return '\\n'.join(t) + '\\n'


def selftest():''',
'''def _syn(rows, arms=None, token=True, legacy=False, horizon=200):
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
    if token:
        t.append('LR NEUTRALITY PROBE: synthetic')
    return '\\n'.join(t) + '\\n'


def selftest():'''))

# --- 2k. the three new self-test cases
C.append(("""    case('S10 a HEALED pinned row is disclosed, no kill', _syn(good), 'ROWS | 2\\nLR_OPEN | LR3 | eps_c | HY | AU_K | Phase N2\\n',
         'PASS', False, 'HEALED')
    shutil.rmtree(d, ignore_errors=True)""",
"""    case('S10 a HEALED pinned row is disclosed, no kill', _syn(good), 'ROWS | 2\\nLR_OPEN | LR3 | eps_c | HY | AU_K | Phase N2\\n',
         'PASS', False, 'HEALED')
    # ⭐⭐ R70 / ROW W0.1 -- the SETTLED leg and the format refusal. ⚠ The workflow names these S10/S11; S10 was already
    # taken by the HEALED case above, so they are S11/S12 (and S13, the mismatch path the settled leg opens up).
    mov = [('LR1', 'pop', 'R0', 'AU_YER', 1.0, 0.02, 0.90, 0.95, 1.005, 'MOVING')] + good[1:]
    case('S11 INSIDE THE BAND but MOVING -> FAIL (R70 settled clause)', _syn(mov), 'ROWS | 2\\n', 'FAIL', True,
         'MOVING: |dev@T - dev@T-40| = 0.0550 > tol 0.0200')
    case('S12 a PRE-R70 11-field report -> CANNOT READ, never a pass, never a kill', _syn(good, legacy=True), 'ROWS | 2\\n',
         'NOT MEASURED', False, 'PRE-R70 REPORT FORMAT')
    lie2 = [('LR1', 'pop', 'R0', 'AU_YER', 1.0, 0.02, 0.90, 0.95, 1.005, 'PASS')] + good[1:]
    case('S13 a printed PASS that the settled leg FAILS -> recomputed FAIL + MISMATCH', _syn(lie2), 'ROWS | 2\\n',
         'FAIL', True, 'VERDICT MISMATCH')
    shutil.rmtree(d, ignore_errors=True)"""))

patch('auspac/aux/check_lr_neutrality.py', C)

# ============================================================ 3. cmp_lr_verdicts.py (historical evidence, made format-aware)
V = []
V.append(("""import re,sys
def load(p):
    d={}
    for ln in open(p):
        if not ln.strip().startswith('LRROW'): continue
        f=[x.strip() for x in ln.strip().split('|')]
        # LRROW | wall | arm | regime | object | unit | required | tol | T/2 | T | verdict
        key=(f[1],f[2],f[3],f[4])
        d[key]=(f[5],f[6],f[7],f[8],f[9],f[10])
    return d""",
"""import re,sys
# ⭐ ROW W0.1 (2026-09-19, R70): FORMAT-AWARE. The pre-R70 row is ELEVEN fields
#     LRROW | wall | arm | regime | object | unit | required | tol | T/2 | T | verdict
# and the R70 row is TWELVE, with dev@T-40 inserted before dev@T:
#     LRROW | wall | arm | regime | object | unit | required | tol | T/2 | T-40 | T | verdict
# This is a HISTORICAL comparison script and both vintages are on disk, so it reads both and NORMALISES to the
# 6-tuple below (unit, required, tol, T/2, T, verdict) -- T is always the LAST number, verdict always the last
# field. Left positional it would have silently read dev@T-40 as dev@T on every new report.
def load(p):
    d={}
    for ln in open(p):
        if not ln.strip().startswith('LRROW'): continue
        f=[x.strip() for x in ln.strip().split('|')]
        if len(f)>=12:   vals=(f[5],f[6],f[7],f[8],f[10],f[11])   # R70: skip f[9] = dev@T-40
        elif len(f)==11: vals=(f[5],f[6],f[7],f[8],f[9],f[10])    # pre-R70
        else: continue
        key=(f[1],f[2],f[3],f[4])
        d[key]=vals
    return d"""))
patch('research/model_build/programmes/dd_form_production_2026-09-16/N1_3_evidence/cmp_lr_verdicts.py', V)
