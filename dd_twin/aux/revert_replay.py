#!/usr/bin/env python3
"""revert_replay.py -- ROW T2.1 (research/model_build/dd_twin_port/lean/ROW_T2.1.md): REPLAY EVERY HISTORICAL REVERT.

WHY IT EXISTS. The completion workflow's Tier 2 asks whether §C1's two clause-3 amendments (KE1, KE2)
change the historical revert rate. A memory of the rows cannot answer that; the rows' own scored CSVs
can. This drives BOTH scorers over every (pre, post) pair that survives on disk:
  OLD  clause3_scan.py AS IT STOOD before row T2.1 (blob OLD_BLOB, read from git, never retyped),
       driven through its own main() with only its two inputs substituted
  NEW  clause3_scan.py as it stands, through its scan_pair() API
and applies ONE clause-2 test to every attempt with a CSV, mechanically (below). Every other clause is
carried from the attempt's own record, cited file:line -- a PF wall cannot be recomputed from a CSV.

⛔ SIX VERIFIER STOPS SHAPED THIS FILE, AND MOST WERE A TEST APPLIED TO ONE ROW AND NOT ANOTHER (the first three below;
reads 4-6 then made every attempt's clause 4 explicit, and caught a control mis-cited and a failed control read as MET).
(1) row 2.5 was scored with a clause-2 trip read off a ledger summary; its own clause 2 needs an
UNATTRIBUTABLE worsening. (2) The fix then tested 2.5's TOTALGAP half and skipped its Check-Z half, which
the same file used to keep 3.1 reverted. (3) Row 1.4's and 3.8C's Check H "trips" were counted though
their clause text says "fix the construction", not revert. ⇒ every rule below is applied to EVERY attempt.

CLAUSE 2's CHECK-Z HALF, MECHANISED. "Check Z grows unadjudicated". Read here as: every leg whose verdict
BECAME DEFECT at the attempt must be NAMED in that row's own adjudication (shock/leg, brace forms such as
unemployment_{rate,gap}_pp expanded). An unnamed new DEFECT is a counted trip. ⚠ THE READING IS A CHOICE
AND IS STATED: the stricter reading -- "never PINNED" -- trips every reverted row by construction, because a
revert writes no pin, and so could never distinguish one revert from another.

ROW STATES, on the attempt its ledger row cites: STILL REVERTS (a counted trip survives) · EXONERATED (no
counted trip, nothing undetermined) · UNDETERMINED (a trip that cannot be scored today, e.g. no CSV).
Records prefixed R17-LICENSED / NOT A TRIP / NOT MEASURED / RECORDED ONLY are printed, never counted.

CONTROLS -- exit 1 if C3, the clean pairs or the name matcher fail:
  C3  no silent drift: NEW t1b-branch kills equal OLD's except exactly the two knife-edge re-classes
  M   the name matcher finds a brace-form leg it must find, and does not find a fabricated one

USAGE:  python3 dd_twin/aux/revert_replay.py      -> dd_twin/aux/revert_replay_report.txt
"""
import contextlib, importlib.util, io, os, re, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(HERE, 'revert_replay_report.txt')
REL = 'dd_twin/parity/biphasic_legs.csv'
REG = 'research/open project issues.md'
OLD_BLOB = 'ea84bdc64fe6d100d512f1ba84d68b7c3172b760'   # clause3_scan.py before row T2.1 (snap_T2.1/HASHES.txt)
E = 'research/model_build/dd_twin_port/ecb_ladder_2026-09-02/'
UNCOUNTED = ('R17-LICENSED', 'NOT A TRIP', 'NOT MEASURED', 'RECORDED ONLY')

# (tag, ledger rows, pre, post, the row's own adjudication record [files, 'REG:<section>'], [(clause, text, cite)])
ATTEMPTS = [
    ('L31C', ['3.1'], E + 'biphasic_legs_BEFORE_3_1.csv', E + 'biphasic_legs_AFTER_3_1_L31C.csv',
     [E + 'ADJUDICATION_3_1_L31B.md', 'REG:306'],
     [('1', 'R17-LICENSED: fx_ok FALSE in R0 is the FX_Q1_POS_PIN breach of a lagged-10y stage -- R17 (§5(2)) re-pins '
            'the first such breach if the row otherwise lands', '§1.-306 headline; research/model_build/dd_twin_port/lean/ROW_3.1.md:27,62'),
      # verifier read 3: clause 4 was never re-read for this attempt. Its own record calls C5 "NOT TRIPPED, degraded
      # and disclosed"; but C5 parsed the coefficients against the SAME table that wrote the history, a control that
      # could not fail -- the class row 3.8C counted as a clause-4 STOP. The one-test rule counts it here too.
      ('4', 'a control that could not fail: C5 read the same table that wrote the history (its own record: "degraded '
            'and disclosed", NOT TRIPPED); counted as row 3.8C counted its tautological controls',
       E + 'ADJUDICATION_3_1_L31B.md:25; research/model_build/dd_twin_port/lean/ROW_3.8C.md clause line')]),
    ('L34A', ['3.1', '3.2', '1.3'], E + 'biphasic_legs_BEFORE_3_1_3_2.csv', E + 'L34A_reports/biphasic_legs_L34A.csv',
     [E + 'ADJUDICATION_3_1_3_2_L34A.md', 'REG:321'],
     # verifier read 5: this attempt's clause 4 was silent
     [('4', 'UNDETERMINED: its record says "4 -- NOT TRIPPED. No control reported a failure", but eleven controls were NOT '
            'REPORTED (owed at L34B) -- unreported is not passed; printing was made mandatory only at L35B, citing this',
       E + 'ADJUDICATION_3_1_3_2_L34A.md:52; ' + E + 'ADJUDICATION_3_1_3_2_3_3_L35B.md:63')]),
    ('L35B', ['3.1', '3.2', '3.3', '1.3'], E + 'biphasic_legs_BEFORE_3_1_3_2_3_3.csv', E + 'L35B_reports/biphasic_legs_L35B.csv',
     [E + 'ADJUDICATION_3_1_3_2_3_3_L35B.md', 'REG:324'],
     [('4', 'printing obligation: C1-C3, C5-C8, C17, C18, C-W1..3 did not print (a STOP)',
       E + 'ADJUDICATION_3_1_3_2_3_3_L35B.md "4 -- TRIPPED (STOP)"')]),
    ('L54A', ['3.1'], 'git:70f08062^', E + 'L54A_evidence/parity/biphasic_legs.csv',
     ['research/model_build/dd_twin_port/lean/ROW_3.1.md', 'REG:367'],
     [('1', 'R17-LICENSED: fx_ok FALSE in R0 (irf_s(1) = +2.36e-08) and PF (fx(1) = -2.61e-04) is the FX_Q1_POS_PIN '
            'breach of a lagged-10y stage; the row itself says R17 re-pins it if the row otherwise lands',
       'research/model_build/dd_twin_port/lean/ROW_3.1.md:27,36,62'),
      ('2', 'RECORDED ONLY: TOTALGAP 103 -> 106, INSIDE 22 -> 19, Check Z 41 -> 47 -- its Check-Z half is scored below',
       'research/model_build/dd_twin_port/lean/ROW_3.1.md:37; dd_twin/L54A_guards.log:12 (gitignored run log)'),
      # verifier read 4: this attempt's clause 4 was never entered
      ('4', 'NOT MEASURED: rb3a_probe ABORTED because its R-B3(a) rewrite anchors on the perceived-law AU_I10Y_GAP line 3.1 '
            'RETIRES -- probe and stage are mutually exclusive as written (a battery probe\'s walls unmeasured, not a failed '
            'control of the row\'s own; a re-land must resolve it)', 'research/model_build/dd_twin_port/lean/ROW_3.1.md:37,39,58-61')]),
    ('L55A', ['3.8C'], 'git:da0719e0^', E + 'L55A_evidence/biphasic_legs.csv',
     ['research/model_build/dd_twin_port/lean/ROW_3.8C.md', 'REG:369'],
     [('1', 'NOT MEASURED: PF and RB3A aborted on the row\'s own typed pf_termpe wall', 'research/model_build/dd_twin_port/lean/ROW_3.8C.md P5'),
      ('2', 'RECORDED ONLY: TOTALGAP 103 -> 104, INSIDE 22 -> 21, Check Z 41 -> 50 -- its Check-Z half is scored below',
       'research/model_build/dd_twin_port/lean/ROW_3.8C.md clause line'),
      ('4', 'the row\'s own controls defective -- "FOUR OF THIS ROW\'S OWN CONTROLS WERE DEFECTIVE" (its clause line says '
            'three) -- a STOP', 'research/model_build/dd_twin_port/lean/ROW_3.8C.md settle 4 and clause line; §1.-369'),
      ('5', 'NOT A TRIP: Check H FAIL, but clause 5 reads "fix the construction, never the pin" -- not a revert',
       'dd_twin/aux/STANDING_CLAUSES.md clause 5; research/model_build/dd_twin_port/lean/ROW_3.8C.md clause line')]),
    ('L26A', ['2.5'], E + 'biphasic_legs_BEFORE_2_5.csv', E + 'biphasic_legs_AFTER_2_5_L26A.csv',
     [E + 'PREREG_2_5_T15_LR_USER_COST.md', 'REG:299'],
     [('2', 'RECORDED ONLY: INSIDE 16 -> 15 and TOTALGAP 109 -> 110, both ATTRIBUTED -- the row\'s clause 2 needs an '
            'UNATTRIBUTABLE worsening; its Check-Z half is scored below',
       E + 'PREREG_2_5_T15_LR_USER_COST.md:62,80; §1.-299'),
      # verifier read 4: clause 4 was never entered for this attempt. Each declared control (§3, :53-56) mapped to its
      # recorded result -- none was declared MANDATORY-PRINTING (the trigger L35B's clause-4 trip rested on).
      # ⛔ verifier read 5: first entered as NOT A TRIP. C2 FAILED AS WRITTEN -- it required the mint diff EMPTY and P2
      # measured "differ ONLY in their run stamps". The row read that as MET; no ruling has taken that reading.
      ('4', 'UNDETERMINED: C2 FAILED AS WRITTEN -- it required `git diff` on the mint files EMPTY, and P2 measured "the six '
            'mint files differ ONLY in their run stamps"; the row read that as MET (Check B PASS, the AU_IB_NM_HAT line '
            'identical), a reading no ruling has taken. The other five have results: C1 and C3 are pilot-run assertions '
            '(PILOT ALL PASS, P3) -- C1 reads FOUR production constants (theta_kq, uc_k_ss, sigma_nm, alpha_nm) and fires if '
            'theta_kq stops being sigma_nm/(1-alpha_nm); C4 is P2; C5 is P4\'s flip table; C6 is P5\'s pf_termpe values',
       E + 'PREREG_2_5_T15_LR_USER_COST.md:53-56,73-80; ' + E + 'apply_2_5.py:42-55')]),
    ('L14A', ['1.4'], None, None, [],
     [('3', 'UNDETERMINED: eps_s/dwelling_investment_pct -0.237 -> +0.226 vs cert -1.168 was scored at ARGMAX before the '
            'T1 labels existed; clause 3(b)\'s LOBE-ORDER exemption cannot be ruled out without a scored csv',
       'research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md row 1.4; §1.-281'),
      ('5', 'NOT A TRIP: its clause 5 (PREREG_CPI_AGGREGATE §4, adopted verbatim at PREREG_1_4:42) reads "Check H '
            'disagrees with any of the three => fix the construction, not a pin"; AU_IH_TARGET is not one of the three',
       'research/model_build/dd_twin_port/phase_c_2026-09-02/PREREG_CPI_AGGREGATE.md:101'),
      # ⛔ verifier read 6: first cited the CPI-aggregate controls AG-C1..C9 and said "no result survives" -- both wrong.
      ('4', 'UNDETERMINED ON ONE CONTROL: the row\'s own are L14-C1..C3; §1.-281 records L14-C2 (Check B PASS) and '
            'reports the L14-C3 diff read, but L14-C1\'s result is not stated ("dwelling.m\'s cross-check restated")',
       'research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_1_4_IH_TARGET_LR_LOADINGS.md:39-41; §1.-281')]),
    ('L38D', ['4b-M6'], None, None, [],
     [('1', 'P8: pf_termpe REFUSED AU_PQ_NM on the SPREAD wall (0 of 145 legs moved, both csvs byte-identical)',
       'research/open project issues.md §1.-334'),
      ('4', 'NOT MEASURED: C-BI / C-EQ / C-LIT PASS; nine controls NOT REACHED (the run stopped on clause 1 first)',
       'research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md row 4b-M6; §1.-334')]),
]
LEDGER = {'3.1': 'L54A', '3.2': 'L35B', '3.3': 'L35B', '1.3': 'L35B', '1.4': 'L14A', '2.5': 'L26A',
          '4b-M6': 'L38D', '3.8C': 'L55A'}
CLEAN = [('HEAD vs HEAD', 'git:HEAD', 'git:HEAD'),
         ('fd538b94 (KE1)', 'git:fd538b94^', 'git:fd538b94'),
         ('e343eb9c (1.2b park)', 'git:e343eb9c^', 'git:e343eb9c')]
PRED = {'L31C': set(), 'L54A': set(),
        'L34A': {('eps_c', 'real_exchange_rate_pct'), ('eps_g', 'real_exchange_rate_pct'), ('eps_g', 'exports_pct')},
        'L35B': {('eps_c', 'real_exchange_rate_pct'), ('eps_g', 'real_exchange_rate_pct'),
                 ('eps_pop_bar', 'real_exchange_rate_pct'), ('eps_ustar', 'exports_pct'),
                 ('eps_ustar', 'real_exchange_rate_pct')},
        'L55A': {('eps_pop_bar', 'real_exchange_rate_pct'), ('eps_ustar', 'exports_pct'),
                 ('eps_ustar', 'policy_rate_ann_pp'), ('eps_ustar', 'policy_rate_qtr_pp'),
                 ('eps_ustar', 'real_exchange_rate_pct'), ('eps_pop_bar', 'policy_rate_ann_pp'),
                 ('eps_pop_bar', 'policy_rate_qtr_pp')},
        'L26A': set()}
ALLOWED_T1B_DRIFT = {('L31C', ('eps_g', 'real_exchange_rate_pct')), ('L54A', ('eps_g', 'real_exchange_rate_pct'))}
# TOTALGAP / INSIDE are read from equivalence_legs.csv -- the object Check Z counts (biphasic omits 10 legs: 102, not 103)
EQREL = 'dd_twin/parity/equivalence_legs.csv'
EQV = {'L31C': (E + 'equivalence_legs_BEFORE_3_1.csv', E + 'equivalence_legs_AFTER_3_1_L31C.csv'),
       'L34A': (E + 'equivalence_legs_BEFORE_3_1_3_2.csv', E + 'L34A_reports/equivalence_legs_L34A.csv'),
       'L35B': (E + 'equivalence_legs_BEFORE_3_1_3_2_3_3.csv', E + 'L35B_reports/equivalence_legs_L35B.csv'),
       'L54A': ('git:70f08062^', E + 'L54A_evidence/parity/equivalence_legs.csv'),
       'L55A': ('git:da0719e0^', E + 'L55A_evidence/equivalence_legs.csv'),
       'L26A': (E + 'equivalence_legs_BEFORE_2_5.csv', E + 'equivalence_legs_AFTER_2_5_L26A.csv')}
# Real mentions the brace-aware matcher cannot see (verifier read 3). ⛔ CORRECTED at verifier read 4: this comment once
# said the list "can never manufacture an exoneration". FALSE -- an entry moves a leg from NAMED NOWHERE to NAMED, which
# is the direction OF exoneration. Two guards instead: every quote must be a VERBATIM substring of that attempt's own
# record (asserted in main(), so a paraphrase or a quote from another row fails the run), and the report prints which
# row states an entry changes (today: none -- L34A still reverts on clause 3, L55A on other unnamed legs).
MANUAL = {('L34A', 'eps_tot_perm', 'unemployment_gap_pp'): 'the eps_tot_perm/unemployment pair (BEFORE ratio 0.884)',
          ('L34A', 'eps_tot_perm', 'unemployment_rate_pp'): 'the eps_tot_perm/unemployment pair (BEFORE ratio 0.884)',
          ('L55A', 'eps_ustar', 'policy_rate_qtr_pp'): '`/policy_rate_qtr_pp` −0.041566→+0.013746'}


def text_of(src, rel=REL):
    if src.startswith('git:'):
        r = subprocess.run(['git', 'show', '%s:%s' % (src[4:], rel)], cwd=REPO, capture_output=True, text=True)
        assert r.returncode == 0, 'cannot read %s' % src
        return r.stdout
    return open(os.path.join(REPO, src), encoding='utf-8').read()


def record_text(paths):
    reg = open(os.path.join(REPO, REG), encoding='utf-8').read()
    out = []
    for p in paths:
        if p.startswith('REG:'):
            m = re.search(r'^### 1\.-%s .*?(?=^### 1\.-)' % p[4:], reg, re.S | re.M)
            assert m, 'register section §1.-%s not found' % p[4:]
            out.append(m.group(0))
        else:
            assert os.path.isfile(os.path.join(REPO, p)), 'record file missing: %s' % p
            out.append(open(os.path.join(REPO, p), encoding='utf-8').read())
    return '\n'.join(out)


def named(shock, leg, txt):
    """shock/leg in the text -- literally, or with ONE underscore-token inside a {a,b} brace group."""
    if '%s/%s' % (shock, leg) in txt:
        return True
    tk = leg.split('_')
    for i in range(len(tk)):
        pre, post = '_'.join(tk[:i]), '_'.join(tk[i + 1:])
        pat = (re.escape(shock + '/' + (pre + '_' if pre else '')) + r'\{[^}]*\b' + re.escape(tk[i]) + r'\b[^}]*\}'
               + (re.escape('_' + post) if post else ''))
        if re.search(pat, txt):
            return True
    return False


def load(path, name):
    spec = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(spec)
    argv, sys.argv = sys.argv, [path]
    spec.loader.exec_module(m)
    sys.argv = argv
    return m


def old_scorer():
    src = subprocess.run(['git', 'show', OLD_BLOB], cwd=REPO, capture_output=True, text=True)
    assert src.returncode == 0, 'OLD_BLOB %s is not in this repository' % OLD_BLOB
    tmp = os.path.join(tempfile.mkdtemp(), 'clause3_scan_old.py')
    body = src.stdout.replace("HERE = os.path.dirname(os.path.abspath(__file__))", "HERE = %r" % HERE)
    assert body != src.stdout, 'could not re-root the old scorer'
    open(tmp, 'w').write(body)
    return load(tmp, 'c3old')


def run_old(m, pre_txt, post_txt):
    """Drive the OLD scorer's main() with only its two inputs substituted."""
    fd, post = tempfile.mkstemp(suffix='.csv'); os.write(fd, post_txt.encode()); os.close(fd)
    class P:
        returncode = 0
        stdout = pre_txt
    m.subprocess = type('S', (), {'run': staticmethod(lambda *a, **k: P)})
    m.CSV = post
    argv, sys.argv = sys.argv, ['clause3_scan.py']
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        m.main()
    sys.argv = argv
    kills, t1b = set(), set()
    for line in buf.getvalue().splitlines():
        mm = re.match(r'\s+(\S+)\s+(\S+)\s+t1b_sign_ok .*=> (.*)$', line)
        if mm and 'KILL' in mm.group(3):
            t1b.add((mm.group(1), mm.group(2)))
    last = [l for l in buf.getvalue().splitlines() if l.startswith('CLAUSE 3:')][-1]
    if 'KILL' in last:
        kills = {tuple(x.strip().split('/', 1)) for x in last.split(':', 2)[2].split(',')}
    return kills, t1b


def main():
    new = load(os.path.join(HERE, 'clause3_scan.py'), 'c3new')
    old = old_scorer()
    R8 = new.r8_members()
    out = []
    P = out.append
    P('REVERT REPLAY -- row T2.1 (research/model_build/dd_twin_port/lean/ROW_T2.1.md). GENERATED; never hand-edited.')
    P('OLD scorer = clause3_scan.py blob %s (before row T2.1) ; NEW = the working clause3_scan.py' % OLD_BLOB[:12])
    P('floor NEGL = %.3e (negl_floor.m) ; KNIFE = %.2f (equivalence_battery.m) -- both parsed, never typed' % (new.NEGL, new.KNIFE))
    P('clause 2 Check-Z half, the STATED READING: a new DEFECT is adjudicated iff the row\'s own record NAMES it '
      '(the "never pinned" reading trips every revert by construction)')
    # ---- M: the name matcher must be able to fail both ways
    r25 = record_text([E + 'PREREG_2_5_T15_LR_USER_COST.md', 'REG:299'])
    m_hit = named('eps_tot_perm', 'unemployment_gap_pp', r25)
    m_miss = named('eps_c', 'not_a_real_leg_pp', r25)
    mok = m_hit and not m_miss
    P('M  name matcher: brace-form eps_tot_perm/unemployment_{rate,gap}_pp found in 2.5\'s record: %s ; a fabricated '
      'leg found: %s  => %s' % (m_hit, m_miss, 'PASS' if mok else 'FAIL'))
    # ---- M2: the TOTALGAP / INSIDE tally this file computes must reproduce check_equivalence's OWN at HEAD
    ce = subprocess.run([sys.executable, os.path.join(HERE, 'check_equivalence.py')], cwd=REPO,
                        capture_output=True, text=True).stdout
    pg = re.search(r'TOTAL GAP \(DEFECT \d+ \+ UNPORTED \d+\) = (\d+)', ce)
    pi = re.search(r'INSIDE ratchet \(monotone UPWARD\): (\d+)', ce)
    live = new.rows(open(os.path.join(REPO, EQREL), encoding='utf-8').read())
    mg = sum(r['verdict'].startswith('DEFECT') or 'unported' in r['verdict'] for r in live.values())
    mi = sum(r['verdict'].startswith('INSIDE') for r in live.values())
    m2 = bool(pg and pi) and mg == int(pg.group(1)) and mi == int(pi.group(1))
    P('M2 TOTALGAP/INSIDE tally at HEAD: this file %d / %d ; check_equivalence %s / %s  => %s'
      % (mg, mi, pg.group(1) if pg else '?', pi.group(1) if pi else '?', 'PASS' if m2 else 'FAIL'))
    P('')
    surv, c3fail, predres = {}, [], []
    for tag, led, pre, post, recp, rec in ATTEMPTS:
        P('== %s  (ledger row(s) %s)' % (tag, ', '.join(led)))
        counted, undetermined = [], False
        if pre:
            pt, qt = text_of(pre), text_of(post)
            ok, ot = run_old(old, pt, qt)
            O, N = new.rows(pt), new.rows(qt)
            res = new.scan_pair(O, N, R8)
            nk = set(res['kills'])
            nt = {k for k, _, kill in res['t1b'] if kill}
            P('   OLD scorer kills %d: %s' % (len(ok), ', '.join('%s/%s' % k for k in sorted(ok)) or '-'))
            P('   NEW scorer kills %d: %s' % (len(nk), ', '.join('%s/%s' % k for k in sorted(nk)) or '-'))
            for k, text, kill in res['t1b']:
                if kill or 'KNIFE' in text or 'R14' in text:
                    P('     t1b    %s/%s => %s' % (k[0], k[1], text))
            for k, text, kill, d in res['argmax']:
                if d != 'DEFER':
                    P('     argmax %s/%s => %s' % (k[0], k[1], text))
            drift = {(tag, k) for k in (ot ^ nt)}
            bad = drift - ALLOWED_T1B_DRIFT
            c3fail.extend(sorted(bad))
            P('   C3 t1b-branch drift OLD->NEW: %s%s' % (', '.join('%s/%s' % d[1] for d in sorted(drift)) or 'none',
                                                       '' if not bad else '  ⛔ UNEXPECTED'))
            if nk:
                counted.append(('3', 'clause-3 kill(s): ' + ', '.join('%s/%s' % k for k in sorted(nk))))
            # clause 2, Check-Z half -- the SAME test on every attempt, over ALL THREE kinds of Check Z finding
            # (verifier read 3: a new unpinned DEFECT, TOTALGAP ROSE, INSIDE FELL -- check_equivalence.py:142,154).
            # Per LEG: every leg behind a finding must be named in the row's record, or the finding is unadjudicated.
            txt = record_text(recp)
            eo, en = new.rows(text_of(EQV[tag][0], EQREL)), new.rows(text_of(EQV[tag][1], EQREL))
            isgap = lambda v: v.startswith('DEFECT') or 'unported' in v
            finds = {}
            for k in sorted(set(O) & set(N)):
                if N[k]['verdict'].startswith('DEFECT') and not O[k]['verdict'].startswith('DEFECT'):
                    finds.setdefault(k, []).append('new DEFECT')
            for k in sorted(set(eo) & set(en)):
                if eo[k]['verdict'].startswith('INSIDE') and not en[k]['verdict'].startswith('INSIDE'):
                    finds.setdefault(k, []).append('left INSIDE')
                if isgap(en[k]['verdict']) and not isgap(eo[k]['verdict']):
                    finds.setdefault(k, []).append('joined TOTALGAP')
            tg = (sum(isgap(r['verdict']) for r in eo.values()), sum(isgap(r['verdict']) for r in en.values()))
            ins = (sum(r['verdict'].startswith('INSIDE') for r in eo.values()),
                   sum(r['verdict'].startswith('INSIDE') for r in en.values()))
            P('   clause 2: TOTALGAP %d -> %d ; INSIDE %d -> %d   (equivalence_legs.csv, the object Check Z counts)' % (tg + ins))
            un, byhand = [], []
            for k, kinds in sorted(finds.items()):
                man = MANUAL.get((tag,) + k)
                if man is not None:
                    assert man in txt, 'MANUAL quote for %s %s/%s is not VERBATIM in that attempt\'s record: %r' % ((tag,) + k + (man,))
                if named(k[0], k[1], txt):
                    how = 'NAMED in the row\'s record'
                elif man:
                    how = 'NAMED -- found BY HAND, verbatim in the record: "%s"' % man
                    byhand.append(k)
                else:
                    how = '⛔ NAMED NOWHERE in the row\'s record'
                    un.append(k)
                P('   clause 2 %s/%s [%s] : %s' % (k[0], k[1], ', '.join(kinds), how))
            if byhand:
                P('   MANUAL changes this attempt\'s clause-2 verdict: %s' % ('NO -- other legs are unnamed' if un else
                  'YES -- without the hand-found names clause 2 would count'))
            if un:
                counted.append(('2', 'Check Z grew UNADJUDICATED: ' + ', '.join('%s/%s' % k for k in un)))
            elif finds:
                P('   clause 2 Check-Z half: every finding\'s leg is named with its reason (never pinned -- a revert writes none)')
            if tag in PRED:
                hit = nk == PRED[tag]
                predres.append((tag, hit))
                P('   prediction (ROW_T2.1.md): %s' % ('MET' if hit else 'MISSED -- predicted %s' % sorted('%s/%s' % k for k in PRED[tag])))
        else:
            P('   no scored csv survives for this attempt -- every clause carried from the record below')
        for c, what, cite in rec:
            un_c = what.startswith(UNCOUNTED)
            P('   clause %s (RECORDED%s): %s   [%s]' % (c, ', NOT COUNTED' if un_c else '', what, cite))
            if what.startswith('UNDETERMINED'):
                undetermined = True
            elif not un_c:
                counted.append((c, what))
        state = 'STILL REVERTS' if counted else ('UNDETERMINED' if undetermined else 'EXONERATED')
        surv[tag] = (state, counted)
        P('   => %s%s' % (state, (' -- counted: ' + ' | '.join('clause %s' % c for c, _ in counted)) if counted else ''))
        P('')
    P('== PAIRS THAT MUST COME BACK CLEAN (HEAD, and every commit since the scanner existed)')
    clean_ok = True
    for tag, pre, post in CLEAN:
        res = new.scan_pair(new.rows(text_of(pre)), new.rows(text_of(post)), R8)
        clean_ok = clean_ok and not res['kills']
        P('   %-24s NEW kills %d ; argmax flips %d' % (tag, len(res['kills']), len(res['argmax'])))
    P('')
    P('== THE ANSWER TIER 2 ASKS: each REVERTED ledger row, scored on the attempt its row cites')
    tally = {'STILL REVERTS': [], 'EXONERATED': [], 'UNDETERMINED': []}
    for row, tag in LEDGER.items():
        st, counted = surv[tag]
        tally[st].append(row)
        P('   %-6s %-5s %s%s' % (row, tag, st, (' -- ' + ' | '.join('clause %s' % c for c, _ in counted)) if counted else ''))
    P('   ⇒ of 8 (7 REVERTED ledger rows + BLOCKED 3.8C): STILL REVERTS %d (%s) · EXONERATED %d (%s) · UNDETERMINED %d (%s)'
      % tuple(x for st in ('STILL REVERTS', 'EXONERATED', 'UNDETERMINED') for x in (len(tally[st]), ', '.join(tally[st]) or '-')))
    P('')
    c3 = not c3fail
    P('M NAME MATCHER: %s' % ('PASS' if mok else 'FAIL'))
    P('C3 NO SILENT DRIFT: %s%s' % ('PASS' if c3 else 'FAIL', '' if c3 else ' -- ' + ', '.join('%s %s/%s' % (a, k[0], k[1]) for a, k in c3fail)))
    P('CLEAN PAIRS: %s' % ('PASS' if clean_ok else 'FAIL'))
    P('PREDICTIONS: %s' % ', '.join('%s %s' % (t, 'MET' if h else 'MISSED') for t, h in predres))
    ok_all = c3 and clean_ok and mok and m2
    P('M2 TALLY REPRODUCES CHECK_EQUIVALENCE: %s' % ('PASS' if m2 else 'FAIL'))
    P('REVERT REPLAY: %s' % ('PASS' if ok_all else 'FAIL'))
    open(OUT, 'w', encoding='utf-8').write('\n'.join(out) + '\n')
    print('\n'.join(out))
    return 0 if ok_all else 1


if __name__ == '__main__':
    sys.exit(main())
