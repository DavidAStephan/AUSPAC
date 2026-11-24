#!/usr/bin/env python3
"""check_three_regime.py -- THE SCOREBOARD (driver §1; ledger row 7.2, 2026-09-12).

WHAT IT IS. One machine-checked scoreboard per expectation regime -- R0 backward, HY hybrid,
MCE (the report's PF column) -- printing the six D-lines of
`research/model_build/dd_twin_port/WORKFLOW_dd_twin_THREE_REGIME_PRODUCTION_2026-09-12.md` §1:

  D0 long-run neutrality the EXACT tier (dd-form charter §4, 2026-09-16): LR1-LR4 walls, read from
                         run_lr_probe's report by check_lr_neutrality.py; a NEW failure is a KILL
  D1 solves              every regime solves the standard shock set
  D2 class conformance   >= 80 % of BANDED cells INSIDE per regime; no cell beyond 2x the
                         nearer band edge; every OUTSIDE carries a CAUSE
  D3 class sign          where class_bands.txt v2's SIGN column says AGREE, AUSPAC agrees
  D4 regime ordering     the fan on eps_i, and the anticipation walls
  D5 correctness walls   the existing gate tokens
  D6 disclosure          RETIRED at row P0.1 (register §1.-580): production parity is no longer run;
                         the line prints where its sealed last run lives and scores nothing

**THE PROGRAMME IS FINISHED WHEN ALL SIX READ PASS ON ONE BATTERY.**

⛔⛔ IT READS. IT DOES NOT RUN ANYTHING AND IT WRITES NO REPORT ANY BATTERY CONSUMES. Every
number here is parsed out of an artefact some battery leg wrote, and the artefact's own mtime is
printed beside it, because "a gate report is not proof the gate ran" (CLAUDE.md, trap 43).

⚖ WHICH LINES CAN KILL, AND WHY EACH. Driver §2's clause table is the authority:
  KILL   D1 (clause 1: solvability is correctness), D3 (clause 3': the class-sign test that
         replaces the production sign-flip kill), D5 (clause 1: the gate walls), and D2's
         **2x-edge leg only** (driver §2's new clause 6 -- the one economics wall, banded and
         portfolio-level).
  DISCLOSE  D2's INSIDE PERCENTAGE (a portfolio EXIT test and a no-shrink ratchet, never a
         per-leg wall -- driver §1.2, and CLAUDE.md's 2026-08-18 ruling stands per leg), D4's
         ORDERING clause (⛔ THE CLASS IS SPLIT ON IT: class_bands.txt's #ORDER block records
         ECB-(RE)BASE DAMPENING toward MCE while BOTH FR-BDF vintages AMPLIFY, so scoring one
         family's sign as the class's would be exactly the error driver §1.2 forbids), and D6
         in its entirety (R41's disclosure-ratchet form).
  KILL   D4's ANTICIPATION clauses. Those are NOT class-split: no forward-looking model in any
         family anticipates a dated shock LESS the further ahead it sees.

⭐ RATCHETS, NOT THRESHOLDS. `three_regime_pin.txt` carries, per regime, the INSIDE count and
the set of cells currently beyond 2x an edge, plus the guard verdicts that are OPEN today. A
guard that is failing BY DESIGN (Check Z's 41 open defects, Check W between a landing and its
re-pin, Check BR's T1 row -- ladder row 8.5, Check Q's stale notes, PF wall W3e -- row 11.2)
prints as OPEN-KNOWN and does NOT kill; a NEW one does. That is the design CLAUDE.md's Check J
paragraph argues for: fail on the NEXT case rather than restate the known ones.

⚠ STATED LIMITS.
  (1) It cannot see a number the class table did not compute. An ABSENT cell is reported ABSENT,
      never counted INSIDE and never counted OUTSIDE -- a table that silently omits legs would
      otherwise raise D2's percentage by losing its hardest cells.
  (2) It cannot tell a fresh artefact from a stale one except by mtime and by the band strings
      the table printed. If `class_table_report.txt` was written against an older
      `class_bands.txt`, D2/D3 report **STALE -- NOT MEASURED** rather than a number.
  (3) A band verdict is a peak-statistic comparison. INSIDE at the peak says nothing about the
      path between peaks, and 2x-an-edge is a magnitude test that cannot see a phase error.

USAGE:  python3 auspac/aux/check_three_regime.py [--repin] [--selftest]
EXIT:   0 no KILL fired, 1 a KILL fired, 2 the instrument could not read what it needs.
"""
import os
import re
import sys
import datetime

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DD = os.path.join(REPO, 'auspac')
BANDS = os.path.join(DD, 'parity', 'class_bands.txt')
TABLE = os.path.join(DD, 'probes', 'class_table_report.txt')
PIN = os.path.join(DD, 'aux', 'three_regime_pin.txt')
# ⭐ D0 (dd-form charter §4, Phase N0, 2026-09-16): the long-run neutrality line. Its logic lives in ONE place,
# check_lr_neutrality.py (own self-test), and is CALLED here, never restated. Paths are globals so this file's self-test can
# point D0 at a clean fixture: without that, a live D0 failure would leak into every synthetic D1-D3 control.
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import check_lr_neutrality as _lrn   # noqa: E402
LR_REPORT = _lrn.REPORT
LR_PIN = _lrn.PIN

REGIMES = ('R0', 'MCE', 'HY')          # AUSPAC's three; the table's PF column IS the MCE one
COLKEY = {'R0': 'R0', 'MCE': 'PF', 'HY': 'HY'}

# Artefacts every D-line reads, with the leg of run_step.sh that writes each.
ART = {
    'table':    (TABLE,                                        'class_table_probe (row 7.4)'),
    'pf0':      (os.path.join(DD, 'probes', 'pf_phase0_report.txt'),      'run_pf_battery'),
    'pf2':      (os.path.join(DD, 'probes', 'pf_phase2_report.txt'),      'run_pf_battery'),
    'pfgates':  (os.path.join(DD, 'gates', 'pf_gates_auspac_report.txt'),   'run_pf_battery'),
    'pfmon':    (os.path.join(DD, 'parity', 'pf_monetary_irf_report.txt'), 'run_pf_battery'),
    'hybmon':   (os.path.join(DD, 'parity', 'hyb_monetary_irf_report.txt'), 'run_pf_battery'),
    'mon':      (os.path.join(DD, 'parity', 'monetary_irf_report.txt'),   'run_pilot'),
    'e2e3':     (os.path.join(DD, 'parity', 'pf_e2_e3_report.txt'),       'run_pf_battery'),
    'pilot':    (os.path.join(DD, 'gates', 'pilot_gate_report.txt'),      'run_pilot'),
    'bgp':      (os.path.join(DD, 'probes', 'bgp_coherence_probe_report.txt'), 'run_bgp_coherence_probe'),   # ROW DB9.1 (register §1.-779)
}

OUT = []


def p(s=''):
    OUT.append(s)


def stamp(path):
    try:
        return datetime.datetime.fromtimestamp(os.path.getmtime(path)).strftime('%m-%d %H:%M')
    except OSError:
        return ' MISSING '


def read(path):
    try:
        return open(path, encoding='utf-8', errors='replace').read()
    except OSError:
        return None


# ======================================================================= class_bands.txt v2
def parse_bands(text):
    """v2: plain rows, plus the #SIGN / #REGIME / #ORDER / #NOBAND blocks."""
    bands, signs, regime, order, noband = {}, {}, {}, [], []
    for l in text.split('\n'):
        s = l.strip()
        if s.startswith('#SIGN '):
            f = [x.strip() for x in s[len('#SIGN '):].split('|')]
            if len(f) >= 3:
                signs[(f[0], f[1])] = (f[2], f[-1])
            continue
        if s.startswith('#REGIME '):
            f = [x.strip() for x in s[len('#REGIME '):].split('|')]
            if len(f) >= 6:
                regime[(f[0], f[1], f[2])] = (num(f[3]), num(f[4]), f[5], f[-1])
            continue
        if s.startswith('#ORDER '):
            f = [x.strip() for x in s[len('#ORDER '):].split('|')]
            if len(f) >= 4:
                order.append(tuple(f))
            continue
        if s.startswith('#NOBAND '):
            f = [x.strip() for x in s[len('#NOBAND '):].split('|')]
            if len(f) >= 3:
                noband.append(tuple(f))
            continue
        if not s or s.startswith('#'):
            continue
        f = [x.strip() for x in s.split('|')]
        if len(f) < 6 or not f[0].startswith('eps_'):
            continue
        bands[(f[0], f[1])] = (num(f[2]), num(f[3]), f[4], f[-1])
    return bands, signs, regime, order, noband


def num(t):
    try:
        return float(t)
    except ValueError:
        return float('nan')


def isnan(x):
    return x != x


# ================================================================= class_table_report.txt
CELL_RE = re.compile(
    r'^  (?P<leg>\S+)\s+'
    r'(?P<band>\(no band\)|\S+\.\.\S+)\s+'
    r'(?P<r0>\(not computed\)|[-+][0-9.]+ @\S+)\s+'
    r'(?P<r0v>INSIDE|OUTSIDE|NA)\s+'
    # ⛔ `\s*` BEFORE EACH TAG, NOT A SINGLE SPACE. class_table_probe prints `@Q%-3d%s`, so the
    # quarter is PADDED to three characters and the tag arrives after 1-3 spaces: `@Q2   FB-PEREQ`.
    # The single-space form silently dropped 30 cells -- both fallback arms in two regimes -- from
    # the moment the tag was added (2026-09-13). D2's BANDED counts were unaffected (those arms
    # carry no bands) but D3's sign tests were, because eps_pQ_nm has #SIGN rows.
    # ⚠ A PARSER THAT SILENTLY DROPS ROWS UNDERSTATES ITS OWN DENOMINATOR, the same class of defect
    #   as the vacuous pass this file was fixed for an hour earlier, one level finer.
    r'(?P<pf>ABSENT \(.*?\)|\(no auspac object\)|[-+][0-9.]+ @Q\d+\s*(?:BOUNDARY)?\s*(?:FB-PEREQ)?)\s+'
    r'(?P<pfv>INSIDE|OUTSIDE|NA)\s+'
    r'(?P<hy>ABSENT \(.*?\)|\(no auspac object\)|[-+][0-9.]+ @Q\d+\s*(?:BOUNDARY)?\s*(?:FB-PEREQ)?)\s+'
    r'\((?P<hyv>INSIDE|OUTSIDE|NA)\)\s*$')
ARM_RE = re.compile(r'^-- (?P<shock>eps_\S+?)(?P<arm>[AB])? \(')
CAUSE_RE = re.compile(r'^      CAUSE\[(R0|PF|HY)\]:\s*(?P<kind>[A-Z][A-Z\- ]*[A-Z])?')
# ⚖ R64 (2026-09-16, register §1.-448): D2's denominator is CONDITIONED on the cause KIND.
# An INHERITED cell is one the PRODUCTION model is ALSO outside, on the SAME SIDE of the SAME
# band -- AUSPAC reproduces production there, which is what a PORT is for. Excluding it is
# only legitimate while the classification is COMPUTED from the production column rather than
# asserted in prose, so this marker is REQUIRED and a cell missing it stays in the denominator.
INHERITED_COMPUTED = 'COMPUTED from the PRODUCTION column'
LEAD_RE = re.compile(r'^      LEAD: R0 (?P<R0>n\.s\.|[-+][0-9.]+ @Q\d+) \| PF (?P<PF>n\.s\.|[-+][0-9.]+ @Q\d+) \| HY (?P<HY>n\.s\.|[-+][0-9.]+ @Q\d+)\s*$')   # R58b


def parse_table(text):
    """cells[(shock, leg)] = {'band': str, 'R0': (val, verdict), 'PF': .., 'HY': ..,
                              'cause': set of regimes with a CAUSE line}"""
    cells, shock = {}, None
    key = None
    for l in text.split('\n'):
        m = ARM_RE.match(l)
        if m:
            shock = m.group('shock') + (m.group('arm') or '')
            key = None
            continue
        m = CELL_RE.match(l)
        if m and shock:
            key = (shock, m.group('leg'))
            cells[key] = {
                'band': m.group('band'),
                'R0': (val_of(m.group('r0')), m.group('r0v')),
                'PF': (val_of(m.group('pf')), m.group('pfv')),
                'HY': (val_of(m.group('hy')), m.group('hyv')),
                'q': {'R0': q_of(m.group('r0')), 'PF': q_of(m.group('pf')),
                      'HY': q_of(m.group('hy'))},
                'r0auspacq': 'auspac-q' in m.group('r0'),
                'absent': {c: m.group(c.lower()).startswith('ABSENT')
                           for c in ('R0', 'PF', 'HY')},
                'cause': set(),
                'causekind': {},
            }
            continue
        m = LEAD_RE.match(l)
        if m and key:
            cells[key]['lead'] = {c: val_of(m.group(c)) for c in ('R0', 'PF', 'HY')}   # R58b: the LEAD lobe
            continue
        m = CAUSE_RE.match(l)
        if m and key:
            cells[key]['cause'].add(m.group(1))
            kind = (m.group('kind') or '').strip()
            # R64: INHERITED counts as inherited ONLY when the line also carries the computed-from-
            # production marker. An asserted 'INHERITED' is demoted to AUSPAC-OWN, never the reverse.
            if kind == 'INHERITED' and INHERITED_COMPUTED not in l:
                kind = 'INHERITED-ASSERTED'
            cells[key].setdefault('causekind', {})[m.group(1)] = kind
    return cells


def val_of(s):
    m = re.match(r'^([-+][0-9.]+)', s)
    return float(m.group(1)) if m else None


def q_of(s):
    """The argmax QUARTER a cell was read at. R50's lobe rule needs it, not just the value.

    ⚠ ROW 11.16 (register §1.-421): an R0 cell prints PRODUCTION's certificate quarter (`@Q15(cert-q)`),
    so R50's clause (iii) -- "the AUSPAC's argmax moved" -- could never fire on R0 (row 11.15 M7: eps_g
    imports crossed lobes Q4 -> Q23 and read Q15 -> Q15). class_table_probe now prints `auspac-qN`
    beside it and that is the quarter returned when present."""
    m = re.search(r'auspac-q(\d+)', s)
    if m:
        return int(m.group(1))
    m = re.search(r'@Q(\d+)', s)
    return int(m.group(1)) if m else None


# ⚖ R50 (2026-09-13, register §1.-409): THE LOBE THRESHOLD, READ FROM equivalence_battery.m's own
# `KNIFE = ...;` -- the SAME constant clause3_scan.py's `_knife()` reads, and the same one the old
# clause 3(b) lobe machinery used. ⛔ NOT A NEW NUMBER: R50 reuses the threshold the programme
# already adopted for exactly this question, so nothing here is tuned.
def _knife():
    kp = os.path.join(DD, 'parity', 'equivalence_battery.m')
    try:
        m = re.search(r'^KNIFE\s*=\s*([0-9.]+)\s*;', open(kp, encoding='utf-8').read(), re.M)
    except OSError:
        return None
    return float(m.group(1)) if m else None


IMPLAUS_X = 3.0    # R58: |x| beyond 3x the band's FAR edge is implausible
# R469 (the principal, 2026-11-24, register §1.-1203): a cell whose bar is an ABSOLUTE size, in place of 3x the far edge. Consumption after a permanent
# 10 % commodity rise: its band has ONE edge, one comparator's five-year number (+0.24, still rising there), so 3x it (0.72) was never a measured bar.
IMPLAUS_ABS = {('eps_tot_perm', 'consumption_pct'): 2.0}
MATERIAL = 1.0     # R58b/R59: a wrong sign counts only at >= 1.0 x the band's NEARER edge (first pass used 25 %; revised, disclosed §1.-432)


def _signval(c, col):
    """R58b: the value the SIGN test reads -- the LEAD lobe when the table carries one, else the extremum."""
    ld = c.get('lead', {}).get(col)
    return ld if ld is not None else c[col][0]


def _edges(b):
    """(materiality reference, far) absolute band edges. The reference is the NEARER non-zero edge; a band with an edge AT zero measures
    materiality against its far edge (a zero edge has no size). One-sided bands use the finite edge. (None, None) if no finite edge."""
    vs = [abs(float(x)) for x in (b[0], b[1]) if x is not None and float(x) == float(x)]
    if not vs:
        return None, None
    nz = [v for v in vs if v > 0]
    return (min(nz) if nz else None), max(vs)


def _negl():
    """ROW 11.8 / R54: the negligibility floor, READ from parity/negl_floor.m (clause3_scan.py's source). None => fail closed."""
    kp = os.path.join(DD, 'parity', 'negl_floor.m')
    try:
        m = re.search(r'^\s*v\s*=\s*([0-9.eE+-]+)\s*;', open(kp, encoding='utf-8').read(), re.M)
    except OSError:
        return None
    return float(m.group(1)) if m else None


# ============================================================================== the pin
def parse_pin():
    """three_regime_pin.txt: `KEY | ...` rows; missing file => an empty (first-run) pin."""
    pin = {'INSIDE': {}, 'COND': {}, 'EDGE2X': set(), 'GUARD_OPEN': set(), 'WALL_OPEN': set(),
           'REFUSE_OPEN': set(), 'D3_OPEN': set(), 'D1_OPEN': set(), 'D3_VAL': {},
           'R0_AUSPACQ': False}
    t = read(PIN)
    if t is None:
        return pin, False
    for l in t.split('\n'):
        s = l.strip()
        if not s or s.startswith('#'):
            continue
        f = [x.strip() for x in s.split('|')]
        if f[0] == 'INSIDE' and len(f) >= 4:
            pin['INSIDE'][f[1]] = (int(f[2]), int(f[3]))
        elif f[0] == 'COND' and len(f) >= 4:      # R64's D2c count -- RETIRED by R88 (§1.-583): read and DROPPED, never written back
            pin['COND'][f[1]] = (int(f[2]), int(f[3]))
        elif f[0] == 'EDGE2X' and len(f) >= 4:
            pin['EDGE2X'].add((f[1], f[2], f[3]))
        elif f[0] == 'GUARD_OPEN' and len(f) >= 2:
            pin['GUARD_OPEN'].add(f[1])
        elif f[0] == 'WALL_OPEN' and len(f) >= 2:
            pin['WALL_OPEN'].add(f[1])
        elif f[0] == 'REFUSE_OPEN' and len(f) >= 2:
            pin['REFUSE_OPEN'].add(f[1])
        elif f[0] == 'D3_OPEN' and len(f) >= 4:
            pin['D3_OPEN'].add((f[1], f[2], f[3]))
        elif f[0] == 'D1_OPEN' and len(f) >= 2:
            pin['D1_OPEN'].add(f[1])
        elif f[0] == 'D3_VAL_R0_Q' and len(f) >= 2:
            pin['R0_AUSPACQ'] = (f[1] == 'auspac')
        elif f[0] == 'D3_VAL' and len(f) >= 5:
            try:
                q = int(f[5]) if len(f) >= 6 and f[5].isdigit() else None
                pin['D3_VAL'][(f[1], f[2], f[3])] = (float(f[4]), q)
            except ValueError:
                pass
    return pin, True


def write_pin(inside, edge2x, guard_open, wall_open, refuse_open, d3_open, d1_open, d3_val, r0_auspacq=False, cond=None):
    L = ["# three_regime_pin.txt -- the row-7.2 scoreboard's ratchets (driver §1).",
         "# PIN-CLASS: MEASURED. Every row here is written from a RUN of check_three_regime.py",
         "# against artefacts a battery produced; none of it is typed.",
         "# ⛔ RE-PIN BY HAND (`--repin`) AFTER ADJUDICATING, never automatically inside a battery:",
         "#    a ratchet that rewrites itself records nothing.",
         "#",
         "# INSIDE     | regime | inside | banded     the D2 portfolio count. NO-SHRINK, DISCLOSURE:",
         "#                                          a fall is PRINTED and adjudicated, never a kill.",
         "#   ⚖ R88 (§1.-579, built P0.5 §1.-583): INSIDE counts ALL banded cells; R64's COND (D2c) row is RETIRED --",
         "#   production is a COMPARATOR, and a cell production also misses is AUSPAC's to fix.",
         "# EDGE2X     | regime | shock  | leg        a cell beyond 2x the nearer band edge TODAY.",
         "#                                          A NEW one is a KILL (driver §2 clause 6).",
         "# GUARD_OPEN | name                        a guard failing BY DESIGN today (its owning row",
         "#                                          is named in the comment). A NEW failure is a KILL.",
         "# WALL_OPEN  | name                        ditto for a PF/gate wall.",
         "# REFUSE_OPEN| arm:regime                  an arm a regime REFUSES to solve today, with",
         "#                                          its owning row. A NEW refusal is a D1 KILL.",
         "# D3_OPEN    | regime | shock | leg         a cell on the wrong side of a class AGREE sign",
         "#                                          TODAY. A NEW one is a D3 KILL; a standing one is",
         "#                                          an OPEN disclosure with its owning row.",
         "# D1_OPEN    | leg                         a D1 solve leg failing TODAY, with its owning",
         "#                                          row. A NEW failure is a D1 KILL.",
         "# D3_VAL     | regime | shock | leg | value | quarter   EVERY class-AGREE-tested cell's",
         "#   ⭐ WHY EVERY CELL AND NOT JUST THE FAILING ONES (added 2026-09-12, row 8.1). D3's kill",
         "#   line reads \"THE STAGE LOST THIS SIGN\" -- a claim about a CHANGE -- and on its first",
         "#   real kill it could not show what the value had BEEN, because the class table is",
         "#   overwritten by every battery and a cell that was FINE last time left no record. A kill",
         "#   clause that cannot produce the number it moved from is not carrying its own evidence.",
         "# D3_VAL_R0_Q | auspac                        ROW 11.16: the R0 D3_VAL quarters are the AUSPAC's argmax",
         "#   quarters (auspac-qN), not production's cert-q. ABSENT => R50 never exempts an R0 cell (fail closed).",
         ""]
    if r0_auspacq:
        L.append('D3_VAL_R0_Q | auspac')
    for r in REGIMES:
        if r in inside:
            L.append('INSIDE | %s | %d | %d' % (r, inside[r][0], inside[r][1]))
    for k in sorted(edge2x):
        L.append('EDGE2X | %s | %s | %s' % k)
    for g in sorted(guard_open):
        L.append('GUARD_OPEN | %s' % g)
    for w in sorted(wall_open):
        L.append('WALL_OPEN | %s' % w)
    for r in sorted(refuse_open):
        L.append('REFUSE_OPEN | %s' % r)
    for k in sorted(d3_open):
        L.append('D3_OPEN | %s | %s | %s' % k)
    for k in sorted(d1_open):
        L.append('D1_OPEN | %s' % k)
    for k in sorted(d3_val):
        v, q = d3_val[k]
        L.append('D3_VAL | %s | %s | %s | %.6f | %s' % (k + (v, '' if q is None else q)))
    open(PIN, 'w', encoding='utf-8').write('\n'.join(L) + '\n')


# =================================================================================== main
def main(argv):
    repin = '--repin' in argv
    kills, discl = [], []

    bt = read(BANDS)
    tt = read(TABLE)
    if bt is None:
        print('check_three_regime: CANNOT READ %s' % BANDS)
        return 2
    bands, signs, regbands, order, noband = parse_bands(bt)

    p('=' * 94)
    p('AUSPAC THREE-REGIME SCOREBOARD -- driver §1 (ledger row 7.2). READS ONLY; RUNS NOTHING.')
    p('=' * 94)
    p('run stamp: %s' % datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S'))
    p('bands    : %s  [%s]  %d banded rows, %d sign-only, %d regime rows, %d order rows'
      % (os.path.relpath(BANDS, REPO), stamp(BANDS), len(bands), len(signs), len(regbands), len(order)))
    p('artefacts read, with the mtime beside each (trap 43 -- an old stamp means it did not run):')
    for k, (path, leg) in ART.items():
        p('   %-9s [%s] %-46s <- %s' % (k, stamp(path), os.path.relpath(path, REPO), leg))
    p('')

    pin, pin_exists = parse_pin()
    if not pin_exists:
        p('⚠ NO PIN FILE YET (%s): this run establishes the baseline. Every ratchet below reports'
          % os.path.relpath(PIN, REPO))
        p('  BASELINE rather than PASS, and nothing can be a ratchet KILL on a first run.')
        p('')

    # ------------------------------------------------------------------ FRESHNESS (limit 2)
    stale = None
    if tt is None:
        stale = 'class_table_report.txt is MISSING'
    elif os.path.getmtime(TABLE) < os.path.getmtime(BANDS):
        stale = ('the class table (%s) is OLDER than class_bands.txt (%s): it was scored against a '
                 'previous band file' % (stamp(TABLE), stamp(BANDS)))
    cells = parse_table(tt) if tt else {}

    # band-string agreement: the table prints `lo..hi` with num2str; rebuild and compare.
    mismatch = []
    if not stale:
        for (sh, leg), c in cells.items():
            b = bands.get((sh, leg))
            if b is None:
                if c['band'] != '(no band)':
                    mismatch.append('%s/%s: table has a band %s, class_bands has none'
                                    % (sh, leg, c['band']))
                continue
            want = '%s..%s' % (mnum(b[0]), mnum(b[1]))
            if c['band'] != want:
                mismatch.append('%s/%s: table %s vs class_bands %s' % (sh, leg, c['band'], want))
        if mismatch:
            stale = ('%d scored cell(s) carry a band the live class_bands.txt does not have'
                     % len(mismatch))
    # ⛔⛔ A TRUNCATED TABLE IS "NOT MEASURED", NEVER A PASS. Added 2026-09-13 after this
    # scoreboard reported `D2 DISCLOSED` and `D3: PASS (0 standing, 19 regained)` on a run where
    # `class_table_probe` had ABORTED at its HY leg and left a 39-line stub: **0 cells parsed, and
    # both lines read as if they had been measured.** A vacuous pass is worse than no scoreboard —
    # it is this file's own stated limit (1) one level up: a table that silently omits its cells
    # does not lower the score, it EMPTIES it, and an empty average is not a good one. The
    # freshness leg above compares BANDS and cannot see an absent table.
    # ⚖ THE TEST IS THE REPORT'S OWN COMPLETION TOKEN, not a cell-count threshold. That is this
    #   repo's own doctrine — "judge by the report tokens, never the exit code" (§1.-66) — it is
    #   exact rather than calibrated, and it needs no constant.
    # ⛔ MY FIRST BUILD USED A 16-CELL FLOOR ("one arm's worth of legs") AND THE CONTROLS KILLED IT:
    #   every synthetic fixture in the self-test has 5 cells, so the floor turned 10 of 12 controls
    #   STALE at a stroke. A threshold calibrated on the LIVE artefact is not a property of the
    #   artefact CLASS, and the fixtures are the same class. The token is.
    # Review row 0.1 (2026-11-10, research/audits_reviews/dynamics_review_2026-11-10): the token is matched at a LINE START. The report's
    # first line is 'AUSPAC CLASS TABLE PROBE -- ROW 9 ...', so the substring test above this fix could never fire on a truncated table.
    if not stale and tt is not None and not re.search(r'(?m)^CLASS TABLE PROBE \(', tt):
        stale = ('the class table carries NO completion token -- `class_table_probe` did not '
                 'finish (it writes "CLASS TABLE PROBE (...): PASS/FAIL" as its last line). '
                 'Read its report tail and the battery\'s _classtab.log; %d cell(s) parsed'
                 % len(cells))

    p('-' * 94)
    p('FRESHNESS (stated limit 2) -- can D2/D3 be read off this table at all?')
    p('-' * 94)
    if stale:
        p('  ⛔ STALE: %s' % stale)
        for m in mismatch[:8]:
            p('     %s' % m)
        if len(mismatch) > 8:
            p('     ... and %d more' % (len(mismatch) - 8))
        p('  ⇒ D2 and D3 report NOT MEASURED. They are not reported as failures: a number that')
        p('    was computed against a different band file is not evidence either way.')
    else:
        p('  + the class table was written at or after class_bands.txt, and every scored cell\'s')
        p('    printed band matches the live file. D2/D3 are readable.')
    p('  %d cell(s) parsed from the table.' % len(cells))
    p('')

    # ==================================================================== D0 LONG-RUN NEUTRALITY (KILL on NEW)
    p('-' * 94)
    p('D0 LONG-RUN NEUTRALITY -- the EXACT tier (dd-form charter §4): LR1 population, LR2 participation/hours/NAIRU/')
    p('   efficiency, LR3 temporary shocks leave no level trace, LR4 permanent target shift. KILL on a NEW failure.')
    p('-' * 94)
    d0_status, d0_lines, d0_kill, _, _ = _lrn.evaluate(LR_REPORT, LR_PIN)
    for ln in d0_lines:
        p(ln)
    if d0_kill:
        kills.append('D0')
    elif d0_status in ('OPEN', 'BASELINE', 'NOT MEASURED'):
        discl.append('D0 %s' % d0_status)
    p('')

    # ==================================================================== D1 SOLVES (KILL)
    p('-' * 94)
    p('D1 SOLVES -- every regime solves the standard shock set (KILL: driver §2 clause 1)')
    p('-' * 94)
    d1 = []
    pf0, pf2 = read(ART['pf0'][0]), read(ART['pf2'][0])
    d1.append(tok('pf_phase0 (the PF regime solves)', pf0, 'PF PHASE-0 PROBE: PASS'))
    d1.append(tok('pf_phase2 (terminal fixed point)', pf2, 'PF PHASE-2 PROBE: PASS'))
    # PESTAR / terminal fixed point residual
    if pf2:
        m = re.search(r'terminal-condition fixed point[^\n]*', pf2)
        p('  %s' % (m.group(0).strip() if m else
                    '⚠ pf_phase2 prints no "terminal-condition fixed point" line'))
    # refusals, read off the class table's own coverage section
    refus = []
    if tt:
        for m in re.finditer(r'^\s+(\S+): (PF REFUSED|HY REFUSED|.*REFUSED)[^\n]*', tt, re.M):
            refus.append(m.group(0).strip())
    refus = sorted(set(refus))
    refuse_now = set()
    for r in refus:
        m = re.match(r'(\S+): (PF|HY) REFUSED', r)
        refuse_now.add('%s:%s' % (m.group(1), {'PF': 'MCE', 'HY': 'HY'}[m.group(2)]) if m else r)
    newref = sorted(refuse_now - pin['REFUSE_OPEN'])
    if refus:
        p('  %d REFUSAL class(es) in the class table\'s own coverage section:' % len(refus))
        for r in refus:
            m = re.match(r'(\S+): (PF|HY) REFUSED', r)
            k = ('%s:%s' % (m.group(1), {'PF': 'MCE', 'HY': 'HY'}[m.group(2)])) if m else r
            p('     %s %s' % ('o OPEN-KNOWN' if k in pin['REFUSE_OPEN'] else '⛔ NEW', r))
    d1.append(('no NEW regime REFUSAL', not (newref and pin_exists)))
    # pf_termpe own-rate refusal
    pg = read(ART['pfgates'][0])
    termpe_ref = bool(pg and re.search(r'termpe[^\n]*REFUS', pg, re.I))
    d1.append(('no pf_termpe own-rate REFUSAL', not termpe_ref))
    # ⭐ D1 RATCHETS TOO, for the reason D3 and D5 do: a leg that is failing TODAY and is
    # ADJUDICATED OPEN must not kill every future row (driver §2's whole point), while a NEW
    # failure must. ⛔ IT IS STILL CLAUSE 1: the pin records which legs are open and WHY in its
    # own comment, and an unpinned failure is a kill.
    d1_open_now = set(name for name, ok in d1 if not ok)
    d1_new = sorted(d1_open_now - pin['D1_OPEN'])
    for name, ok in d1:
        known = name in pin['D1_OPEN']
        p('  %s %s%s' % ('+' if ok else ('o' if known else '-'), name,
                         '' if ok else ('  OPEN-KNOWN (ratcheted)' if known else
                                        ('  ⛔ NEW FAILURE' if pin_exists else '  (BASELINE)'))))
    d1ok = not (d1_new and pin_exists)
    if not d1ok:
        kills.append('D1')
    if not pin_exists:
        p('  D1: BASELINE -- no pin yet; %d leg(s) recorded OPEN: %s'
          % (len(d1_open_now), ', '.join(sorted(d1_open_now)) or 'none'))
    else:
        p('  D1: %s' % ('PASS' if d1ok else 'FAIL (KILL) -- %s' % ', '.join(d1_new)))
    p('')

    # ============================================= D2 CLASS CONFORMANCE (portfolio + 2x edge)
    p('-' * 94)
    p('D2 CLASS CONFORMANCE -- the INSIDE count over ALL banded cells per regime (R88; a DISCLOSURE RATCHET, not an exit test);')
    p('   no cell beyond 2x the nearer band edge AND implausible (KILL, clause 6 as narrowed by R58); every OUTSIDE has')
    p('   a CAUSE. ⛔ NEVER a per-leg wall: CLAUDE.md\'s 2026-08-18 ruling stands per leg. Production is a COMPARATOR (R88).')
    p('-' * 94)
    inside_now, edge_now, nocause = {}, set(), []
    if stale:
        p('  NOT MEASURED (see FRESHNESS above).')
        discl.append('D2 NOT MEASURED (stale table)')
    else:
        for reg in REGIMES:
            col = COLKEY[reg]
            n_in = n_out = n_absent = n_inh = 0   # n_inh: INHERITED-LABELLED outside cells, a DISCLOSURE only (R88)
            worst = (0.0, None)
            for (sh, leg), c in sorted(cells.items()):
                b = bands.get((sh, leg))
                if b is None:
                    continue
                lo, hi = b[0], b[1]
                if isnan(lo) and isnan(hi):
                    continue
                val, verd = c[col]
                if c['absent'][col] or val is None:
                    n_absent += 1
                    continue
                if verd == 'INSIDE':
                    n_in += 1
                elif verd == 'OUTSIDE':
                    n_out += 1
                    if c.get('causekind', {}).get(col) == 'INHERITED':
                        n_inh += 1                      # R88: counted for disclosure; the cell STAYS in the denominator
                    r = edge_ratio(val, lo, hi)
                    if r is not None:
                        if r > worst[0]:
                            worst = (r, '%s/%s %+.4f (%.2fx)' % (sh, leg, val, r))
                        if r > 2.0:
                            edge_now.add((reg, sh, leg))
                    if col not in c['cause']:
                        nocause.append('%s %s/%s' % (reg, sh, leg))
                else:
                    n_absent += 1
            tot = n_in + n_out
            inside_now[reg] = (n_in, tot)
            pct = (100.0 * n_in / tot) if tot else float('nan')
            p('  %-4s INSIDE %3d / %3d banded scored (%5.1f %%)   [%d cell(s) not scorable]'
              % (reg, n_in, tot, pct, n_absent))
            # ⚖ R88 (register §1.-579; built at row P0.5, §1.-583): R64's CONDITIONAL count (D2c) is RETIRED -- the charter retired
            # production as the benchmark, so a cell production ALSO misses is AUSPAC's to fix and stays in the denominator. The
            # INHERITED label survives as a DISCLOSURE (how many of the OUTSIDE cells production misses on the same side).
            p('       of the %d OUTSIDE, %d carry a COMPUTED INHERITED label (production outside the same side) -- disclosure only, R88'
              % (n_out, n_inh))
            if worst[1]:
                p('       worst OUTSIDE: %s' % worst[1])
            prev = pin['INSIDE'].get(reg)
            if prev:
                dp = n_in - prev[0]
                p('       ratchet: pinned %d/%d -> now %d/%d (%+d) -- DISCLOSURE, adjudicate in the'
                  ' landing verdict' % (prev[0], prev[1], n_in, tot, dp))
                if dp < 0:
                    discl.append('D2 INSIDE fell %+d in %s' % (dp, reg))
            else:
                p('       ratchet: BASELINE (no pinned count for %s yet)' % reg)
        newedge = sorted(edge_now - pin['EDGE2X'])
        goneedge = sorted(pin['EDGE2X'] - edge_now)
        p('  2x-EDGE: %d cell(s) beyond 2x the nearer edge; pinned %d; NEW %d; cleared %d'
          % (len(edge_now), len(pin['EDGE2X']), len(newedge), len(goneedge)))
        for k in newedge:
            p('     ⛔ NEW beyond-2x: %s %s/%s' % k)
        for k in goneedge:
            p('     ✅ cleared: %s %s/%s' % k)
        # ⚖ R58 (2026-09-14): clause 6 narrowed -- a NEW beyond-2x-nearer-edge cell kills only if it is ALSO implausible (|x| > IMPLAUS_X x the
        # FAR edge); 2x the nearer edge alone is a resemblance test and is now a disclosure.
        newedge_kill = []
        for k in newedge:
            rg, shk, lg = k
            cc = cells.get((shk, lg)); bb = bands.get((shk, lg))
            if cc is None or bb is None:
                continue
            vv = cc[COLKEY[rg]][0]; fe = _edges(bb)[1]
            if vv is not None and fe and abs(vv) > IMPLAUS_X * fe:
                newedge_kill.append(k)
        if newedge_kill and pin_exists:
            kills.append('D2 (2x edge AND implausible)')
        elif newedge and pin_exists:
            discl.append('%d new beyond-2x cell(s), none implausible (R58 disclosure)' % len(newedge))
        p('  CAUSE coverage: %d OUTSIDE cell(s) with NO CAUSE line' % len(nocause))
        for s in nocause[:6]:
            p('     %s' % s)
        if len(nocause) > 6:
            p('     ... and %d more' % (len(nocause) - 6))
        # ⚖ R88 / charter v6: the 80 % count is NOT an exit test. D2 prints ONE count per regime over ALL banded cells and
        # ratchets it (a fall is disclosed above and adjudicated in the landing verdict). The exit is charter §13: D0, D2', D3, D4, D5.
        p('  D2 (R88): one inside count per regime over ALL banded cells; production a COMPARATOR; not an exit test')
    p('')

    # =============================================== D2' ECONOMIC PLAUSIBILITY (R58, the EXIT test)
    p('-' * 94)
    p("D2' ECONOMIC PLAUSIBILITY (R58, 2026-09-14; the principal: 'economically sensible and not crazy magnitudes')")
    p('   IMPLAUSIBLE = |x| > %.0fx the band\'s FAR edge, or a wrong sign vs an AGREE consensus with |x| >= %.0f %% of the NEARER edge.'
      % (IMPLAUS_X, 100 * MATERIAL))
    for k in sorted(IMPLAUS_ABS):
        p('   %s/%s: an ABSOLUTE bar, |x| > %.3g, in place of the multiple (R469).' % (k[0], k[1], IMPLAUS_ABS[k]))
    p('-' * 94)
    implaus = []
    d2p_ok = None
    if stale:
        p('  NOT MEASURED (see FRESHNESS above).')
    else:
        for (sh, leg), b in sorted(bands.items()):
            c = cells.get((sh, leg))
            if c is None:
                continue
            ne, fe = _edges(b)
            want = b[2]
            for reg in REGIMES:
                col = COLKEY[reg]
                val, _ = c[col]
                if c['absent'][col] or val is None or fe is None:
                    continue
                why = ''
                if (sh, leg) in IMPLAUS_ABS:
                    if abs(val) > IMPLAUS_ABS[(sh, leg)]:
                        why = 'magnitude over the absolute bar %.3g (R469)' % IMPLAUS_ABS[(sh, leg)]
                elif abs(val) > IMPLAUS_X * fe:
                    why = 'magnitude %.2fx the far edge %.3g' % (abs(val) / fe, fe)
                elif want in ('AGREE+', 'AGREE-'):
                    sv = _signval(c, col)
                    if sv is not None and sv != 0 and (('+' if sv > 0 else '-') != want[-1]) and ne is not None and abs(sv) >= MATERIAL * ne:
                        why = 'material wrong LEAD-lobe sign %+.4f (%.0f %% of the nearer edge %.3g)' % (sv, 100 * abs(sv) / ne, ne)
                if why:
                    implaus.append((reg, sh, leg, val, why))
        for reg, sh, leg, val, why in implaus:
            p('     ⛔ %-4s %s/%s = %+.4f : %s' % (reg, sh, leg, val, why))
        d2p_ok = not implaus
        p("  D2': %s -- %d implausible (cell, regime) instance(s)" % ('PASS' if d2p_ok else 'NOT MET', len(implaus)))
    p('')

    # =============================================================== D3 CLASS SIGN (KILL)
    p('-' * 94)
    p('D3 CLASS SIGN -- where class_bands.txt v2 says AGREE, AUSPAC agrees in EVERY regime')
    p('   (KILL: clause 3\', which REPLACES the production sign-flip kill). SPLIT/NA: reported.')
    p('-' * 94)
    d3_viol, d3_split, d3_ok = [], 0, 0
    d3_now = set()
    d3_val_now = {}
    if stale:
        p('  NOT MEASURED (see FRESHNESS above).')
        discl.append('D3 NOT MEASURED (stale table)')
    else:
        sgn = {}
        for (sh, leg), b in bands.items():
            sgn[(sh, leg)] = (b[2], 'band')
        for (sh, leg), s in signs.items():
            sgn.setdefault((sh, leg), (s[0], 'sign-only R93-v3' if 'R93-v3' in s[1] else 'sign-only'))
        for (sh, leg), (want, src) in sorted(sgn.items()):
            c = cells.get((sh, leg))
            if c is None:
                continue
            if want not in ('AGREE+', 'AGREE-'):
                d3_split += 1
                continue
            for reg in REGIMES:
                col = COLKEY[reg]
                val, _ = c[col]
                if c['absent'][col] or val is None:
                    continue
                if val == 0.0:
                    continue
                got = '+' if val > 0 else '-'
                d3_val_now[(reg, sh, leg)] = (val, c['q'][col])
                if got != want[-1]:
                    d3_viol.append((reg, sh, leg, want, val, src))
                else:
                    d3_ok += 1
        p('  %d (cell, regime) sign tests with a class consensus: %d agree, %d DISAGREE.'
          % (d3_ok + len(d3_viol), d3_ok, len(d3_viol)))
        p('  %d cell(s) are SPLIT or NA and are reported only, never killed.' % d3_split)
        # ⭐⭐⭐ D3 RATCHETS, EXACTLY AS CLAUSE 3' DOES, AND THE FIRST BUILD OF THIS LEG DID NOT.
        # Clause 3' (STANDING_CLAUSES.md v2, §1.-405) kills only where the stage LOSES a class
        # sign; a sign AUSPAC NEVER HAD is a standing OPEN disclosure, "not a kill the next
        # unrelated stage inherits". D3 as first built killed on ANY disagreement -- so on its
        # first live run it returned KILL on 19 (cell, regime) pairs that are SIX known-open
        # cells times three regimes, every one of them a wrong sign `D` §2 already records.
        # ⛔ THAT IS THE OLD CLAUSE SET IN A NEW COAT: a scoreboard that fails on day one on
        # somebody else's standing defect is a scoreboard nobody can land a row against, which is
        # precisely the failure §1.-405 was written to end. The stage gate and the scoreboard must
        # ask the same question, and now they do.
        d3_now = set((reg, sh, leg) for reg, sh, leg, _, _, _ in d3_viol)
        d3_gone = sorted(pin['D3_OPEN'] - d3_now)
        # ⚖⚖ R50 (2026-09-13, register §1.-409): THE LOBE RULE. Clause 3′ tests the sign of the
        # ARGMAX OF |·|, and on a biphasic path the reported extremum can cross from one lobe to
        # the other while the path itself barely moves. The OLD clause 3 carried explicit
        # lobe-order machinery for exactly this (§1.-165, §1.-299, the FRAGILE/KNIFE class); 3′
        # inherited the sign test WITHOUT it, and row 7.1's verdict had already recorded the same
        # hazard one category over, for BANDS.
        # ⭐ MEASURED, not conjectured, and by two independent rows on ONE cell: HY
        # eps_s/policy_rate_ann_pp is −0.2042 @Q9 at base, +0.2077 @Q29 under row 8.1 and
        # +0.2091 @Q29 under row 8.5 — the extremum moves TWENTY QUARTERS while its magnitude
        # changes by ≤ 2.4 %, and R0's stays at Q12 on the positive lobe throughout. Both of
        # Phase 8's clause-3′ kills are that one cell doing this.
        # THE RULE: a sign loss is scored LOBE-CROSSING — pinned OPEN, NOT a kill — when
        #   (i)  the before-value is known (a D3_VAL row exists: no before, no exemption), AND
        #   (ii) min(|before|,|after|) / max(|before|,|after|) >= KNIFE, i.e. the two lobes are
        #        within the SAME threshold the old lobe machinery used, READ from
        #        equivalence_battery.m and never typed here, AND
        #   (iii) the argmax QUARTER actually moved (a sign flip at a FIXED quarter is a real
        #         flip, not a crossing, and stays a kill).
        # ⛔ IT IS AN EXEMPTION FROM THE KILL, NOT FROM THE RATCHET: the cell still enters
        #   D3_OPEN, still prints every run with both quarters, and still owes an adjudication.
        KNIFE = _knife()
        NEGL = _negl()
        d3_lobe = set()
        d3_negl = set()
        for reg, sh, leg, want, val, src in d3_viol:
            key = (reg, sh, leg)
            if key in pin['D3_OPEN'] or not pin_exists:
                continue
            # ROW 11.16: an R0 quarter is comparable only if BOTH the pin and the table carry AUSPAC's own
            # argmax quarter; otherwise the before is a cert-q and "moved" is meaningless -- no exemption.
            was = pin['D3_VAL'].get(key)
            # ⚖ R54 (row 11.8): both sides below the negligibility floor => the sign flipped between two
            # rounding-scale numbers; NEGLIGIBLE, pinned OPEN, NOT a kill (clause3_scan.py's KE2 rule).
            # Quarter-free, so it precedes R50's R0 AUSPAC-quarter guard.
            if was is not None and NEGL is not None and abs(was[0]) < NEGL and abs(val) < NEGL:
                d3_negl.add(key)
                continue
            if reg == 'R0' and not (pin['R0_AUSPACQ'] and cells[(sh, leg)].get('r0auspacq')):
                continue
            if was is None or KNIFE is None:
                continue
            wv, wq = was
            qnow = cells[(sh, leg)]['q'][COLKEY[reg]]
            if wv == 0 or val == 0 or wq is None or qnow is None:
                continue
            ratio = min(abs(wv), abs(val)) / max(abs(wv), abs(val))
            if ratio >= KNIFE and qnow != wq:
                d3_lobe.add(key)
        # ⚖ R59 (2026-09-14): a NEW sign loss below 25 % of the band's NEARER edge is IMMATERIAL -- pinned OPEN, disclosed, not a kill.
        # Sign-only rows carry no edge and keep the kill. Checked AFTER R54/R50, on whatever those left.
        d3_immat = set()
        d3_lead = set()
        for reg, sh, leg, want, val, src in d3_viol:
            key = (reg, sh, leg)
            if key in pin['D3_OPEN'] or key in d3_lobe or key in d3_negl:
                continue
            if (sh, leg) not in bands:
                # ⚖ R77 (2026-09-22, row N1.16): R59's LEAD-lobe clause needs no band edge, so it reaches SIGN-ONLY rows too. The class consensus is a
                # statement about the response a shock PRODUCES; on a biphasic path whose second lobe is the first one unwinding, the argmax picks a
                # lobe by a few per cent. R58b's lead lobe is >= 25 % of the path's own peak BY CONSTRUCTION, so it cannot be a rounding-scale value.
                # The materiality clause still needs an edge, so a sign-only row whose LEAD lobe is wrong-signed keeps the kill.
                svs = cells[(sh, leg)].get('lead', {}).get(COLKEY[reg])
                if svs is not None and svs != 0 and ('+' if svs > 0 else '-') == want[-1]:
                    d3_lead.add(key)
                continue
            ne = _edges(bands[(sh, leg)])[0]
            sv = _signval(cells[(sh, leg)], COLKEY[reg])
            lead_ok = sv is not None and sv != 0 and ('+' if sv > 0 else '-') == want[-1]
            if lead_ok or (ne is not None and ne > 0 and abs(sv if sv is not None else val) < MATERIAL * ne):
                d3_immat.add(key)   # R59/R58b: the LEAD lobe keeps the class sign, or the wrong sign is below the nearer edge
        # ⚖ R93 (§1.-579; built at row P0.4, §1.-584): a class_bands.txt v3 row (source tagged R93-v3) is DISCLOSURE for its
        # FIRST landing battery. Operationally: a v3 cell with NO pinned history at all (in neither D3_OPEN nor D3_VAL) cannot be
        # a NEW LOSS -- there is no before. The first --repin records it, and from then on it is an ordinary D3 row, so the
        # exemption EXPIRES BY ITSELF. ⛔ It reaches ONLY R93-v3 rows: a v2 cell missing from the pin still kills as before.
        d3_r93 = set((reg, sh, leg) for reg, sh, leg, want, val, src in d3_viol
                     if 'R93-v3' in src and (reg, sh, leg) not in pin['D3_OPEN'] and (reg, sh, leg) not in pin['D3_VAL'])
        d3_new = sorted(d3_now - pin['D3_OPEN'] - d3_lobe - d3_negl - d3_immat - d3_lead - d3_r93)
        for reg, sh, leg, want, val, src in d3_viol:
            key = (reg, sh, leg)
            known = key in pin['D3_OPEN']
            was = pin['D3_VAL'].get(key)
            qnow = cells[(sh, leg)]['q'][COLKEY[reg]]
            if was is None:
                wastxt = ''
            else:
                wv, wq = was
                wastxt = '  (was %+.4f%s)' % (wv, '' if wq is None else ' @Q%d' % wq)
            if known:
                mark, note = 'o', '  OPEN-KNOWN (ratcheted)'
            elif key in d3_r93:
                mark, note = '~', '  ⚖ R93 DISCLOSURE-FIRST: a v3 row on its first battery (no pinned history), NOT A KILL; --repin records it'
            elif key in d3_immat:
                mark = '~'
                note = ('  ⚖ R59 IMMATERIAL, NOT A KILL: |%.4f| < %.0f %% of the nearer band edge' % (val, 100 * MATERIAL))
            elif key in d3_lead:
                mark = '~'
                note = ('  ⚖ R77 LEAD LOBE AGREES, NOT A KILL: the lead lobe %+.4f keeps the class sign (sign-only row; pinned OPEN, adjudication owed)'
                        % cells[(sh, leg)]['lead'][COLKEY[reg]])
            elif key in d3_negl:
                mark = '~'
                note = ('  ⚖ R54 NEGLIGIBLE, NOT A KILL: |before| and |after| both below the floor %.3g' % NEGL)
            elif key in d3_lobe:
                wv, wq = was
                mark = '~'
                note = ('  ⚖ R50 LOBE-CROSSING, NOT A KILL: |%.4f| vs |%.4f| within KNIFE %.2f '
                        '(ratio %.4f) and the argmax moved Q%d -> Q%d'
                        % (wv, val, KNIFE, min(abs(wv), abs(val)) / max(abs(wv), abs(val)), wq, qnow))
            elif pin_exists:
                mark, note = '⛔', '  ⛔ NEW -- THE STAGE LOST THIS SIGN'
            else:
                mark, note = 'o', '  (BASELINE)'
            p('     %s %-4s %s/%s: class %s, auspac %+.4f%s%s  [%s]%s'
              % (mark, reg, sh, leg, want, val, '' if qnow is None else ' @Q%d' % qnow,
                 wastxt, src, note))
        for reg, sh, leg in d3_gone:
            p('     ✅ REGAINED: %-4s %s/%s now agrees with the class' % (reg, sh, leg))
        if d3_lobe:
            p('     ⚖ %d cell(s) scored LOBE-CROSSING under R50 — pinned OPEN, adjudication owed,'
              ' NOT a kill. ⚠ R50 reads the extremum''s VALUE and QUARTER, not the two lobes''' 
              % len(d3_lobe))
            p('       ratio: biphasic_legs.csv decomposes lobes for R0 ONLY, so a PF/HY lobe ratio')
            p('       is still unmeasured and this is evidence of a crossing, not a decomposition.')
        if d3_new and pin_exists:
            kills.append('D3')
        if not pin_exists:
            p('  D3: BASELINE -- no pin yet, so no disagreement can be a NEW loss. %d recorded OPEN.'
              % len(d3_now))
        elif d3_new:
            p('  D3: FAIL (KILL) -- %d NEWLY LOST sign(s)' % len(d3_new))
        else:
            p('  D3: PASS (every disagreement is ratcheted; %d standing, %d regained)'
              % (len(d3_now), len(d3_gone)))
    p('')

    # ============================================================ D4 REGIME ORDERING
    p('-' * 94)
    p('D4 REGIME ORDERING -- the fan on eps_i.')
    p('   ⛔⛔ THE ORDERING CLAUSE IS A DISCLOSURE, NOT A KILL, AND THE GROUND IS MEASURED:')
    p('   class_bands.txt\'s #ORDER block records ECB-(RE)BASE DAMPENING toward MCE while BOTH')
    p('   FR-BDF vintages AMPLIFY, seven years apart. Driver §1.2: where the class is SPLIT,')
    p('   reported only. The ANTICIPATION clauses below are NOT split and DO kill.')
    p('-' * 94)
    for o in order:
        p('   class: %-22s %s' % (o[0], o[1]))
    # ⭐ THE ORDERING IS READ OFF THE CLASS TABLE, NOT OFF THE THREE EXHIBITS. The exhibits use
    # three different baselines, windows and peak conventions -- comparing a number from one with
    # a number from another is the object mismatch this programme has paid for repeatedly. The
    # class table computes eps_i/gdp_pct for all three regimes in ONE pass with ONE convention.
    # The exhibits are printed BESIDE it as a cross-check, never as the ordering itself.
    troughs = {}
    ct = cells.get(('eps_i', 'gdp_pct'))
    if ct and not stale:
        for reg in REGIMES:
            v, _ = ct[COLKEY[reg]]
            troughs[reg] = None if ct['absent'][COLKEY[reg]] else v
        p('   auspac (class table eps_i/gdp_pct, ONE convention): %s'
          % ' | '.join('%s %s' % (r, fmt(troughs.get(r))) for r in REGIMES))
    else:
        p('   auspac (class table): NOT MEASURED -- the table is stale or carries no eps_i/gdp_pct')
    p('   cross-check, the three exhibits (each its OWN baseline/window -- NOT comparable across'
      ' regimes, printed only; R0 has no gdp_pct leg in its exhibit BY DESIGN): R0 %s | MCE %s |'
      ' HY %s'
      % (fmt(gdp_trough(read(ART['mon'][0]))), fmt(gdp_trough(read(ART['pfmon'][0]))),
         fmt(gdp_trough(read(ART['hybmon'][0])))))
    if all(troughs.get(r) is not None for r in REGIMES):
        r0, mce, hy = troughs['R0'], troughs['MCE'], troughs['HY']
        damp = abs(mce) < abs(r0)
        p('   auspac ordering: MCE %s R0 in magnitude ⇒ AUSPAC %s toward MCE (%s ECB-(RE)BASE,'
          % ('<' if damp else '>=', 'DAMPENS' if damp else 'AMPLIFIES',
             'agreeing with' if damp else 'agreeing with'))
        p('     %s FR-BDF). DISCLOSED; neither is the class\'s sign.'
          % ('disagreeing with' if damp else 'disagreeing with'))
        lo_, hi_ = sorted((abs(r0), abs(mce)))
        between = lo_ <= abs(hy) <= hi_ or abs(abs(hy) - lo_) <= 0.1 * lo_ or abs(abs(hy) - hi_) <= 0.1 * hi_
        p('   HY between R0 and MCE, or within 10 %% of either: %s (|HY| = %.4f vs [%.4f, %.4f])'
          % (between, abs(hy), lo_, hi_))
        if not between:
            discl.append('D4 HY outside the R0/MCE bracket')
    else:
        p('   ⚠ a GDP trough could not be parsed from every regime exhibit ⇒ the ordering line is')
        p('     NOT MEASURED. Which exhibits parsed is printed above.')
        discl.append('D4 ordering NOT MEASURED')
    e2 = read(ART['e2e3'][0])
    e3ok = bool(e2 and 'PF E2/E3 (§6.3): ALL WALLS PASS' in e2)
    p('   ANTICIPATION (E3a/E3c: the 10-y and FX impacts DECLINE with the announcement horizon k)')
    if e2:
        # ⚠ ROW 7.5(i) session (2026-09-15, register §1.-438): [superseded] this block printed "measured: 10-y impact 0.4020 -> 0.2915"
        # parsed from a TYPED LITERAL in pf_e2_e3.m's design statement (:338, the 2026-08-22 rb3a FIN build) -- identical at every battery,
        # whatever the model did. The LIVE line is pf_e2_e3's own computed flag, read here. Disclosure only: the kill below is unchanged and
        # rests on the E2/E3 walls, which test CONSUMPTION anticipation (E3c), not the 10-y or FX impacts.
        mlive = re.search(r'10y IMPACT declines with k \(production ([0-9.]+) -> ([0-9.]+) ann\.\): auspac-PF (true|false)', e2)
        if mlive:
            p('     live (pf_e2_e3, computed): 10-y IMPACT declines with k under auspac-PF: %s  (production %s -> %s)'
              % (mlive.group(3), mlive.group(1), mlive.group(2)))
        else:
            p('     live 10-y anticipation line NOT FOUND in pf_e2_e3 -- NOT MEASURED')
        m = re.search(r'10y impact ([0-9.]+) -> ([0-9.]+) over k = ([0-9.]+)\.\.([0-9]+)', e2)
        if m:
            p('     historical (TYPED in pf_e2_e3.m, the 2026-08-22 rb3a FIN build, NOT this run): 10-y impact %s -> %s over k = %s..%s' % m.groups())
    p('   %s pf_e2_e3 token: %s' % ('+' if e3ok else '-',
                                    'ALL WALLS PASS' if e3ok else 'NOT PASS / unreadable'))
    if not e3ok:
        kills.append('D4 (anticipation)')
    p('   D4: ordering DISCLOSED; anticipation %s' % ('PASS' if e3ok else 'FAIL (KILL)'))
    p('')

    # ============================================================ D5 CORRECTNESS WALLS
    p('-' * 94)
    p('D5 CORRECTNESS WALLS -- the existing gate tokens (KILL: driver §2 clause 1, unchanged)')
    p('-' * 94)
    walls = []
    pil = read(ART['pilot'][0])
    walls.append(('PILOT gate', bool(pil and 'PILOT GATE: ALL PASS' in pil)))
    if pg:
        for w in ('W1', 'W2', 'W3a', 'W3b', 'W3c'):   # ROW CO-W1 (register 1.-1174): W1 was not read; it failed unseen at COAF1 and COF1
            # ⛔ NOT `[^\n:]*`: these lines carry a ':' inside their own arithmetic
            # (`W3a permanent : |d(Q190) - shock| = ... : true`), so a non-greedy stop at the
            # FIRST colon never reaches the verdict. Match to the LAST colon on the line.
            m = re.search(r'^\s*(?:WALL )?%s\b.*:\s*(true|false)\s*$' % re.escape(w), pg, re.M)
            walls.append(('PF wall %s' % w, m.group(1) == 'true' if m else None))
        # W3E-R (register 1.-641, R109): the verdict is read only if EXACTLY ONE `WALL W3e` line exists
        mm = re.findall(r'^\s*WALL W3e : (true|false)\s*$', pg, re.M)
        walls.append(('PF wall W3e', mm[0] == 'true' if len(mm) == 1 else None))
    walls.append(('pf_e2_e3 walls', e3ok))
    walls.append(('PF monetary exhibit TIER 1', bool(read(ART['pfmon'][0]) and
                                                     'TIER 1 STRUCTURAL WALLS PASS' in read(ART['pfmon'][0]))))
    walls.append(('HY monetary exhibit TIER 1', bool(read(ART['hybmon'][0]) and
                                                     'TIER 1 STRUCTURAL WALLS PASS' in read(ART['hybmon'][0]))))
    mn = read(ART['mon'][0])
    walls.append(('R0 monetary exhibit TIER 1', bool(mn and 'TIER 1 STRUCTURAL PASS' in mn)))
    # ROW DB9.1 (register §1.-779): the balanced-growth coherence probe's own verdict is a WALL (its three growth pairs and its controls).
    # Until this row it was printed in the battery token but read by no clause: DB5L1/DB5L2 carried an unscored WALL FAILURE (§1.-778).
    bg = read(ART['bgp'][0])
    walls.append(('BGP coherence walls', (('BGP COHERENCE PROBE: WALLS PASS' in bg) if bg else None)))
    wall_open_now = set()
    for name, ok in walls:
        known = name in pin['WALL_OPEN']
        if ok is True:
            mark, note = '+', ''
        elif ok is None:
            mark, note = '?', '  (NOT PARSED -- reported, never counted as a pass)'
            wall_open_now.add(name)
        else:
            wall_open_now.add(name)
            mark = 'o' if known else '-'
            note = '  OPEN-KNOWN (ratcheted)' if known else '  ⛔ NEW FAILURE'
        p('  %s %-30s %s%s' % (mark, name, ok, note))
    newwalls = sorted(wall_open_now - pin['WALL_OPEN'])
    if newwalls and pin_exists:
        kills.append('D5 (new wall failure: %s)' % ', '.join(newwalls))
    if not pin_exists:
        p('  D5: BASELINE -- no pin yet, so no wall can be a NEW failure. %d wall(s) recorded as'
          ' OPEN by this run: %s' % (len(wall_open_now), ', '.join(sorted(wall_open_now)) or 'none'))
    elif newwalls:
        p('  D5: FAIL (KILL) -- %s' % ', '.join(newwalls))
    else:
        p('  D5: PASS (every open wall is ratcheted)')
    p('')

    # ================================================================ D6 DISCLOSURE
    p('-' * 94)
    p('D6 PRODUCTION PARITY -- RETIRED (row P0.1 = N0.3, register §1.-580; the charter retired production as the benchmark)')
    p('-' * 94)
    p('   Nothing is read and nothing is scored here. The shock battery, phase attribution, equivalence battery,')
    p('   Check Z and Check Q no longer run in any battery; their LAST MEASURED RUN (L135A, model 12468d041339)')
    p('   is sealed in auspac/parity/retired_parity_L135A/ (MANIFEST.txt, sha256 per file).')
    p('   The production value per banded cell stays printed in the class table as a COMPARATOR (R88).')
    p('   D6: RETIRED')
    p('')

    # ==================================================================== THE TOKEN
    p('=' * 94)
    lines = [
        ('D0 long-run neutral',  d0_status),
        ('D1 solves',            'PASS' if d1ok else 'FAIL'),
        ('D2\' plausibility',    'NOT MEASURED' if stale else ('PASS' if d2p_ok else 'NOT MET')),   # R58: the exit test
        ('D3 class sign',        'NOT MEASURED' if stale else
         ('FAIL' if 'D3' in kills else ('BASELINE' if not pin_exists else 'PASS'))),
        ('D4 regime ordering',   'PASS' if e3ok else 'FAIL'),
        ('D5 walls',             'PASS' if (not newwalls or not pin_exists) else 'FAIL'),
        ('D6 prod. parity',      'RETIRED'),
    ]
    for n, v in lines:
        p('  %-22s %s' % (n, v))
    tok_all = all(v == 'PASS' for n, v in lines[:6])   # D0-D5 (D0 added by the dd-form charter, 2026-09-16)
    p('')
    p('THREE-REGIME SCOREBOARD: %s' % (
        ('EXIT CONDITION MET (charter §13) -- D0-D5 PASS; DISCLOSED: %s' % ('; '.join(discl) if discl else 'nothing')) if tok_all and
        not kills else
        'KILL(S): %s' % '; '.join(kills) if kills else
        'NO KILL. OPEN: %s' % '; '.join(discl) if discl else 'NO KILL, NOTHING OPEN'))
    p('=' * 94)

    if repin:
        guard_open = set(pin['GUARD_OPEN'])
        write_pin(inside_now or {k: v for k, v in pin['INSIDE'].items()},
                  edge_now if not stale else pin['EDGE2X'],
                  guard_open, wall_open_now, refuse_now,
                  d3_now if not stale else pin['D3_OPEN'], d1_open_now,
                  d3_val_now if not stale else pin['D3_VAL'],
                  r0_auspacq=(not stale and any(c.get('r0auspacq') for c in cells.values())) if not stale
                  else pin['R0_AUSPACQ'],
                  cond=None)   # R88: COND (D2c) is never written back
        p('RE-PINNED %s (--repin, a HAND action: the battery never does this).'
          % os.path.relpath(PIN, REPO))

    print('\n'.join(OUT))
    return 1 if kills else 0


def mnum(x):
    """MATLAB num2str for the values this file carries, so the band strings can be compared."""
    if isnan(x):
        return 'NaN'
    if x == int(x) and abs(x) < 1e5:
        return str(int(x))
    s = '%.5g' % x
    return s


def edge_ratio(val, lo, hi):
    """How far OUTSIDE, as a multiple of the NEARER edge. None when the nearer edge is 0."""
    if not isnan(lo) and val < lo:
        e = lo
    elif not isnan(hi) and val > hi:
        e = hi
    else:
        return None
    if e == 0:
        return None
    return abs(val / e)


def gdp_trough(text):
    """The GDP peak/trough an eps_i monetary exhibit prints, in %; None if it cannot be read."""
    if not text:
        return None
    # ⛔ ONE PATTERN ONLY, the PF/HY exhibits' own GDP leg row. The R0 exhibit
    # (monetary_irf_report.txt) has NO gdp_pct leg -- it walls against `yhat_au`, which is a GAP,
    # not a level -- so R0 reads NOT PARSED here BY DESIGN. Reading a gap into a level column to
    # fill the cell would be the object mismatch this line exists to avoid.
    for rx in (r'^\s{2}GDP\s+([-+][0-9.]+) %',):
        m = re.search(rx, text, re.M)
        if m:
            try:
                return float(m.group(1))
            except ValueError:
                pass
    return None


def fmt(x):
    return 'NOT PARSED' if x is None else '%+.4f' % x


def tok(name, text, needle):
    return (name, bool(text and needle in text))




# =================================================================================== SELFTEST
# ⭐ THE SELF-TEST IS THE ROW'S OWN CONTROL (driver row 7.2: "a perturbed class table fails
# D2/D3 on cue"). It builds SYNTHETIC band and table files in a temp directory and asserts that
# each kill fires only on the perturbation that should fire it -- i.e. that the instrument can be
# SEEN TO FAIL. A guard that has never been observed failing is not evidence (clause 4's spirit).
# ⛔ It touches NO live artefact: every path is redirected for the duration and restored after.

_SYN_BANDS = """# synthetic bands for the self-test
eps_i          | gdp_pct                  | -0.68   | -0.147  | AGREE- | selftest
eps_i          | consumption_pct          | -0.30   | -0.12   | AGREE- | selftest
eps_i          | imports_pct              | -1.52   | -0.25   | SPLIT  | selftest
eps_g          | gdp_pct                  | 0.855   | 1.24    | AGREE+ | selftest
#SIGN eps_i | exports_pct | AGREE- | selftest sign-only row
"""

def _syn_table(gdp_r0='-0.5000', cons_pf='-0.2000', gdp_g_hy='+1.0000', exp_r0='-0.0700',
               gdp_r0_q=9, gdp_r0_tq=None, cons_inherited=None, exp_lead=None):
    """A minimal class table in class_table_probe.m's exact print format.

    ⛔ THE VERDICTS ARE COMPUTED FROM THE BAND, never typed. A synthetic fixture whose printed
    verdict disagrees with its own number is not a fixture, it is a second bug -- and the first
    build of this self-test had exactly that: a hand-typed INSIDE beside a -5.0 that the D2 leg
    then never examined, so C6's kill came from a DIFFERENT cell than the one C7 pinned.
    """
    def verd(v, lo, hi):
        x = float(v)
        okl = isnan(lo) or x >= lo
        okh = isnan(hi) or x <= hi
        return 'INSIDE' if (okl and okh) else 'OUTSIDE'

    def row(leg, lo, hi, r0, pf, hy, cause=(), r0q=9, r0tq=None, inherited=(), inherited_asserted=()):
        band = '(no band)' if lo is None else '%s..%s' % (mnum(lo), mnum(hi))
        vs = [('NA' if lo is None else verd(v, lo, hi)) for v in (r0, pf, hy)]
        r0cell = ('%s @Q%d(cert-q)' % (r0, r0q) if r0tq is None
                  else '%s @Q%d(cert-q,auspac-q%d)' % (r0, r0q, r0tq))
        l = ('  %-28s %-9s %-24s %-9s %-24s %-9s %-24s' %
             (leg, band, r0cell, vs[0], '%s @Q9  ' % pf, vs[1],
              '%s @Q9   (%s)' % (hy, vs[2])))
        for c in cause:
            l += '\n      CAUSE[%s]: AUSPAC-OWN -- [selftest] a cause line' % c
        for c in inherited:
            # R64 control: the COMPUTED marker is what licenses the exclusion.
            l += ('\n      CAUSE[%s]: INHERITED -- production (cert) is OUTSIDE the SAME SIDE of this'
                  ' band (-9.0000 @Q4; both BELOW, same sign). %s and the band, not cited: selftest'
                  % (c, INHERITED_COMPUTED))
        for c in inherited_asserted:
            l += ('\n      CAUSE[%s]: INHERITED -- production is outside too [selftest, ASSERTED:'
                  ' no computed marker]' % c)
        return l

    out = ['AUSPAC CLASS TABLE PROBE -- SYNTHETIC (self-test)', '',
           '-- eps_i (synthetic monetary) ------------------------------------------------']
    out.append(row('gdp_pct', -0.68, -0.147, gdp_r0, '-0.3000', '-0.5000', cause=('R0', 'PF', 'HY'),
                   r0q=gdp_r0_q, r0tq=gdp_r0_tq))
    # R64 controls: cons_inherited switches THIS cell's cause between AUSPAC-OWN, a COMPUTED
    # INHERITED (which leaves D2c's denominator) and an ASSERTED one (which must NOT).
    if cons_inherited == 'computed':
        out.append(row('consumption_pct', -0.30, -0.12, '-0.2000', cons_pf, '-0.2000',
                       inherited=('R0', 'PF', 'HY')))
    elif cons_inherited == 'asserted':
        out.append(row('consumption_pct', -0.30, -0.12, '-0.2000', cons_pf, '-0.2000',
                       inherited_asserted=('R0', 'PF', 'HY')))
    else:
        out.append(row('consumption_pct', -0.30, -0.12, '-0.2000', cons_pf, '-0.2000',
                       cause=('R0', 'PF', 'HY')))
    out.append(row('imports_pct', -1.52, -0.25, '-1.0000', '-1.0000', '-1.0000'))
    out.append(row('exports_pct', None, None, exp_r0, '-0.0700', '-0.0700'))
    if exp_lead is not None:   # R77 controls: class_table_probe.m's own LEAD line, R0 lead lobe supplied
        out.append('      LEAD: R0 %s @Q3 | PF -0.0700 @Q9 | HY -0.0700 @Q9' % exp_lead)
    out.append('')
    out.append('-- eps_g (synthetic fiscal) ------------------------------------------------')
    out.append(row('gdp_pct', 0.855, 1.24, '+1.0000', '+1.0000', gdp_g_hy))
    # ⚖ the completion token: these fixtures stand in for a FINISHED report, and the freshness
    # leg now (correctly) refuses a report that carries none. C12 is the fixture that omits it.
    out.append('')
    out.append('CLASS TABLE PROBE (ROW 9, ledger 5.2, SYNTHETIC): PASS -- self-test fixture')
    return '\n'.join(out) + '\n'


def _live_open_walls():
    """The walls the LIVE gate reports show as failing right now -- read, never typed."""
    pg = read(ART['pfgates'][0]) or ''
    out = []
    for w in ('W1', 'W2', 'W3a', 'W3b', 'W3c', 'W3e'):   # ROW CO-W1 (register 1.-1174)
        mm = re.findall(r'^\s*(?:WALL )?%s\b.*:\s*(true|false)\s*$' % re.escape(w), pg, re.M)
        m = mm[0] if (len(mm) == 1 or w != 'W3e') and mm else None   # W3E-R (register 1.-641, R109): W3e counted once
        if m is None or m == 'false':
            out.append('PF wall %s' % w)
    for name, path, needle in (('PILOT gate', ART['pilot'][0], 'PILOT GATE: ALL PASS'),
                               ('pf_e2_e3 walls', ART['e2e3'][0], 'PF E2/E3 (§6.3): ALL WALLS PASS'),
                               ('PF monetary exhibit TIER 1', ART['pfmon'][0], 'TIER 1 STRUCTURAL WALLS PASS'),
                               ('HY monetary exhibit TIER 1', ART['hybmon'][0], 'TIER 1 STRUCTURAL WALLS PASS'),
                               ('R0 monetary exhibit TIER 1', ART['mon'][0], 'TIER 1 STRUCTURAL PASS')):
        t = read(path)
        if not (t and needle in t):
            out.append(name)
    return out


def _live_open_d1():
    """The D1 solve legs failing on the LIVE artefacts right now -- read, never typed.

    The self-test redirects only BANDS/TABLE/PIN, so D1/D5 still read the real reports. Without
    this every pinned case would ALSO kill on whatever is open live, and a control's "a kill
    fired" would not be evidence that the leg under test fired at all -- the defect that made the
    first build of C6 meaningless.
    """
    out = []
    pf0, pf2 = read(ART['pf0'][0]), read(ART['pf2'][0])
    if not (pf0 and 'PF PHASE-0 PROBE: PASS' in pf0):
        out.append('pf_phase0 (the PF regime solves)')
    if not (pf2 and 'PF PHASE-2 PROBE: PASS' in pf2):
        out.append('pf_phase2 (terminal fixed point)')
    return out


def _live_open_refusals():
    """The refusal classes the LIVE class table shows -- read, never typed."""
    t = read(TABLE) or ''
    out = set()
    for m in re.finditer(r'^\s+(\S+): (PF|HY) REFUSED', t, re.M):
        out.add('%s:%s' % (m.group(1), {'PF': 'MCE', 'HY': 'HY'}[m.group(2)]))
    return sorted(out)


def selftest():
    import tempfile, shutil, time, io, contextlib
    global BANDS, TABLE, PIN, OUT, LR_REPORT, LR_PIN
    keep = (BANDS, TABLE, PIN)
    keep_lr = (LR_REPORT, LR_PIN)
    d = tempfile.mkdtemp(prefix='c3r_selftest_')
    # D0 points at a CLEAN passing fixture for every D1-D3 control (its own controls live in check_lr_neutrality --selftest)
    LR_REPORT = os.path.join(d, 'lr.txt'); LR_PIN = os.path.join(d, 'lrpin.txt')
    open(LR_REPORT, 'w', encoding='utf-8').write(_lrn._syn([('LR1', 'syn', 'R0', 'AU_YER', 1.0, 0.02, 1.0, 1.0, 'PASS')]))
    open(LR_PIN, 'w', encoding='utf-8').write('ROWS | 1\n')
    results = []

    def run(label, bands_txt, table_txt, pin_txt=None, expect_kill=None, expect_in=None, expect_out=None):
        global BANDS, TABLE, PIN, OUT
        BANDS = os.path.join(d, 'bands.txt'); TABLE = os.path.join(d, 'table.txt')
        PIN = os.path.join(d, 'pin.txt')
        open(BANDS, 'w', encoding='utf-8').write(bands_txt)
        time.sleep(0.01)
        open(TABLE, 'w', encoding='utf-8').write(table_txt)
        os.utime(TABLE, (time.time() + 5, time.time() + 5))   # table NEWER than bands
        if pin_txt is None:
            if os.path.exists(PIN):
                os.remove(PIN)
        else:
            open(PIN, 'w', encoding='utf-8').write(pin_txt)
        OUT = []
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            rc = main([])
        txt = buf.getvalue()
        ok = True
        note = []
        _ = rc
        if expect_kill is not None:
            got = ('KILL(S):' in txt)
            if got != expect_kill:
                ok = False; note.append('expected kill=%s, got %s' % (expect_kill, got))
            if expect_kill and isinstance(expect_kill, str):
                pass
        if expect_in:
            for needle in expect_in:
                if needle not in txt:
                    ok = False; note.append('missing %r' % needle)
        for needle in (expect_out or []):
            if needle in txt:
                ok = False; note.append('unexpected %r' % needle)
        results.append((label, ok, '; '.join(note), rc))
        return txt

    # ⭐ EVERY D3 CASE NOW CARRIES A PIN, and that is not bookkeeping. D3 was changed to RATCHET
    # (clause 3': a kill is a sign the stage LOSES, never one AUSPAC never had), so with no pin
    # file at all NOTHING can be a D3 kill -- the BASELINE state. A control for "does the kill
    # fire?" must therefore supply a pin that does NOT already carry the violation, and C8 below
    # supplies one that DOES. Without that pair the ratchet is untested.
    pinbase = ('INSIDE | R0 | 2 | 3\nINSIDE | MCE | 2 | 3\nINSIDE | HY | 2 | 3\n'
               + ''.join('WALL_OPEN | %s\n' % w for w in _live_open_walls())
               + ''.join('REFUSE_OPEN | %s\n' % r for r in _live_open_refusals())
               + ''.join('D1_OPEN | %s\n' % g for g in _live_open_d1()))

    # C1 -- a clean synthetic table: D2/D3 measured, no kill.
    run('C1 clean table measures D2/D3 and does not kill', _SYN_BANDS, _syn_table(),
        pin_txt=pinbase, expect_kill=False,
        expect_in=['D3: PASS', 'INSIDE', 'D2 (R88)'])
    # C2 -- STALENESS fires when the table predates the bands.
    BANDS = os.path.join(d, 'bands.txt'); TABLE = os.path.join(d, 'table.txt'); PIN = os.path.join(d, 'pin.txt')
    open(BANDS, 'w', encoding='utf-8').write(_SYN_BANDS)
    open(TABLE, 'w', encoding='utf-8').write(_syn_table())
    os.utime(TABLE, (1, 1))
    if os.path.exists(PIN):
        os.remove(PIN)
    OUT = []
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        main([])
    t = buf.getvalue()
    results.append(('C2 a table older than the bands reports STALE, not a number',
                    ('⛔ STALE' in t and 'D2 CLASS CONFORMANCE' in t and
                     'NOT MEASURED (see FRESHNESS above).' in t), '', 0))
    # C3 -- a NEWLY LOST AGREE sign kills D3.
    run('C3 a NEWLY lost AGREE sign KILLS D3', _SYN_BANDS,
        _syn_table(gdp_r0='+0.2000'), pin_txt=pinbase, expect_kill=True,
        expect_in=['D3: FAIL (KILL)', 'class AGREE-, auspac +0.2000',
                   'NEW -- THE STAGE LOST THIS SIGN'])
    # C19/C20 -- R77 (row N1.16): on a SIGN-ONLY row a new wrong-signed extremum whose LEAD lobe keeps the class sign is not a kill (C19);
    # the SAME extremum with a wrong-signed lead lobe still is (C20). The pair differs in the LEAD line alone.
    run('C19 a sign-only flip whose LEAD lobe keeps the class sign is NOT a kill (R77)', _SYN_BANDS,
        _syn_table(exp_r0='+0.0700', exp_lead='-0.0300'), pin_txt=pinbase, expect_kill=False,
        expect_in=['R77 LEAD LOBE AGREES, NOT A KILL'])
    run('C20 the same flip with a wrong-signed LEAD lobe IS still a kill (R77)', _SYN_BANDS,
        _syn_table(exp_r0='+0.0700', exp_lead='+0.0300'), pin_txt=pinbase, expect_kill=True,
        expect_in=['NEW -- THE STAGE LOST THIS SIGN'])
    # C4 -- the IDENTICAL flip on a SPLIT cell does NOT kill. The only difference from C3 is the
    # SIGN COLUMN, which is what makes C3 evidence about clause 3' rather than about arithmetic.
    # ⛔ THE FLIPPED VALUE IS CHOSEN TO STAY INSIDE 2x THE NEARER EDGE, and that is not a
    # convenience. The first build used +1.0 against a band of -1.52..-0.25, which is 4x the
    # nearer edge -- so the case killed on D2's clause 6 and said NOTHING about D3. A control that
    # fires on a leg other than the one under test is not a control for that leg. Same correction
    # applied to C3/C8's flip (+0.2 against -0.68..-0.147 is 1.36x, OUTSIDE but under the wall).
    run('C4 the same flip on a SPLIT cell does NOT kill', _SYN_BANDS,
        _syn_table().replace('-1.0000 @Q9   (INSIDE)', '+0.4000 @Q9   (OUTSIDE)'),
        pin_txt=pinbase, expect_kill=False,
        expect_in=['are SPLIT or NA and are reported only'])
    # C5 -- a #SIGN-only cell is live for D3 too, so the block is not decorative.
    run('C5 a NEWLY lost #SIGN-only sign KILLS D3', _SYN_BANDS,
        _syn_table(exp_r0='+0.0700'), pin_txt=pinbase, expect_kill=True,
        expect_in=['exports_pct: class AGREE-, auspac +0.0700', 'sign-only'])
    # ⭐ C8 -- THE D3 RATCHET ITSELF: C3's identical violation, PINNED, is OPEN-KNOWN and does not
    # kill. This is the pair that proves D3 asks clause 3''s question ("did the STAGE lose it?")
    # and not the old clause 3's ("is it wrong?"). Its first live run killed on 19 pairs that were
    # six standing cells x three regimes -- the old clause set in a new coat.
    run('C8 the SAME lost sign, PINNED, is OPEN-KNOWN and does NOT kill', _SYN_BANDS,
        _syn_table(gdp_r0='+0.2000'),
        pin_txt=pinbase + 'D3_OPEN | R0 | eps_i | gdp_pct\n', expect_kill=False,
        expect_in=['OPEN-KNOWN (ratcheted)', 'D3: PASS'])
    # ⭐⭐ C9/C10/C11 -- R50's LOBE RULE, one control per clause of it. Each isolates ONE clause by
    # changing ONE thing against C3's kill, so a pass is evidence about that clause and not about
    # arithmetic. The shared setup is C3's flip (-0.5 -> +0.2, an AGREE- cell losing its sign) with
    # a D3_VAL row supplying the before-value the rule needs.
    #   C9  magnitudes within KNIFE AND the quarter moved -> LOBE-CROSSING, no kill
    #   C10 the same magnitudes at the SAME quarter       -> still a KILL (clause iii)
    #   C11 the quarter moved but magnitudes OUTSIDE KNIFE -> still a KILL (clause ii)
    # ⛔ AND C3 ITSELF IS THE FOURTH CONTROL: it carries NO D3_VAL row, so clause (i) -- "no
    #   before, no exemption" -- is what keeps it a kill. R50 cannot exempt what it cannot compare.
    kn = _knife()
    # ROW 11.16: R0 cells carry the AUSPAC's argmax quarter (AUSPAC-qN) and the pin declares its R0 quarters
    # are AUSPAC quarters (D3_VAL_R0_Q | AUSPAC). C9-C11 use that format; the cert-q stays FIXED at Q15 in
    # all three so the only quarter that can move is AUSPAC's -- the M7 case exactly.
    tw = 'D3_VAL_R0_Q | auspac\n'
    run('C9 a lobe crossing (within KNIFE, quarter MOVED) is NOT a kill', _SYN_BANDS,
        _syn_table(gdp_r0='+0.2000', gdp_r0_q=15, gdp_r0_tq=29),
        pin_txt=pinbase + tw + 'D3_VAL | R0 | eps_i | gdp_pct | -0.204000 | 9\n', expect_kill=False,
        expect_in=['R50 LOBE-CROSSING, NOT A KILL', 'argmax moved Q9 -> Q29'])
    run('C10 the SAME magnitudes at the SAME quarter IS still a kill (clause iii)', _SYN_BANDS,
        _syn_table(gdp_r0='+0.2000', gdp_r0_q=15, gdp_r0_tq=9),
        pin_txt=pinbase + tw + 'D3_VAL | R0 | eps_i | gdp_pct | -0.204000 | 9\n', expect_kill=True,
        expect_in=['THE STAGE LOST THIS SIGN'])
    run('C11 a moved quarter but magnitudes OUTSIDE KNIFE IS still a kill (clause ii)', _SYN_BANDS,
        _syn_table(gdp_r0='+0.2000', gdp_r0_q=15, gdp_r0_tq=29),
        pin_txt=pinbase + tw + 'D3_VAL | R0 | eps_i | gdp_pct | -0.600000 | 9\n', expect_kill=True,
        expect_in=['THE STAGE LOST THIS SIGN'])
    # C11d/C11e -- ROW 11.8 / R54's NEGLIGIBILITY rule. The synthetic eps_i/gdp_pct cell is AGREE-; both
    # sides below the floor => not a kill (C11d); the same flip with the AFTER value above the floor => kill (C11e).
    ng = _negl()
    run('C11d a sign flip with BOTH sides below the NEGL floor is NOT a kill (R54)', _SYN_BANDS,
        _syn_table(gdp_r0='+%.4f' % (ng / 2), gdp_r0_q=15, gdp_r0_tq=9),
        pin_txt=pinbase + tw + 'D3_VAL | R0 | eps_i | gdp_pct | %.6f | 9\n' % (-ng / 2), expect_kill=False,
        expect_in=['R54 NEGLIGIBLE, NOT A KILL'])
    run('C11e the same flip with the AFTER value ABOVE the floor IS still a kill', _SYN_BANDS,
        _syn_table(gdp_r0='+0.2000', gdp_r0_q=15, gdp_r0_tq=9),   # R59/R58b: 0.20 is above the 0.147 nearer edge, so only R54 can exempt it
        pin_txt=pinbase + tw + 'D3_VAL | R0 | eps_i | gdp_pct | %.6f | 9\n' % (-ng / 2), expect_kill=True,
        expect_in=['THE STAGE LOST THIS SIGN'])
    # C13-C15 -- R58/R59 (2026-09-14). The synthetic eps_i/gdp_pct band is -0.68..-0.147: nearer 0.147, far 0.68.
    run("C13 a magnitude beyond 3x the far edge makes D2' NOT MET (R58)", _SYN_BANDS,
        _syn_table(gdp_r0='-2.5000'), pin_txt=pinbase, expect_kill=True,   # 3.7x the far edge: also clause 6 (narrowed by R58)
        expect_in=["D2': NOT MET", 'magnitude'])
    run('C14 a NEW small wrong sign (< 25 % of the nearer edge) is IMMATERIAL, not a kill (R59)', _SYN_BANDS,
        _syn_table(gdp_r0='+0.0200', gdp_r0_q=15, gdp_r0_tq=9),
        pin_txt=pinbase + tw + 'D3_VAL | R0 | eps_i | gdp_pct | -0.500000 | 9\n', expect_kill=False,
        expect_in=['R59 IMMATERIAL, NOT A KILL'])
    run('C15 a NEW material wrong sign IS still a kill (R59)', _SYN_BANDS,
        _syn_table(gdp_r0='+0.2000', gdp_r0_q=15, gdp_r0_tq=9),
        pin_txt=pinbase + tw + 'D3_VAL | R0 | eps_i | gdp_pct | -0.500000 | 9\n', expect_kill=True,
        expect_in=['THE STAGE LOST THIS SIGN'])
    # C11b/C11c -- ROW 11.16's FAIL-CLOSED legs. A pin WITHOUT AUSPAC-quarter declaration holds cert-q
    # quarters, so a moved AUSPAC-q proves nothing (C11b); a table WITHOUT AUSPAC-q prints a cert-q that
    # cannot move with AUSPAC (C11c). Both must stay kills.
    run('C11b R0 crossing against a pin with NO auspac-quarter declaration IS still a kill', _SYN_BANDS,
        _syn_table(gdp_r0='+0.2000', gdp_r0_q=15, gdp_r0_tq=29),
        pin_txt=pinbase + 'D3_VAL | R0 | eps_i | gdp_pct | -0.204000 | 15\n', expect_kill=True,
        expect_in=['THE STAGE LOST THIS SIGN'])
    run('C11c R0 cert-q-only table (no auspac-q) IS still a kill even with the declaration', _SYN_BANDS,
        _syn_table(gdp_r0='+0.2000', gdp_r0_q=29),
        pin_txt=pinbase + tw + 'D3_VAL | R0 | eps_i | gdp_pct | -0.204000 | 9\n', expect_kill=True,
        expect_in=['THE STAGE LOST THIS SIGN'])
    # ⭐ C12 -- A TRUNCATED TABLE IS "NOT MEASURED", NOT A PASS. The control for the defect this
    # scoreboard shipped with: on 2026-09-13 `class_table_probe` ABORTED at its HY leg and left a
    # 39-line stub, and this file reported `D2 DISCLOSED` and `D3: PASS (0 standing, 19 regained)`
    # off ZERO cells. A vacuous pass is worse than no scoreboard. The fixture here is one arm short
    # of the 16-leg floor, so it must come back STALE with the word STUB in it.
    # the stub is the fixture MINUS its completion token -- exactly what an aborted probe leaves.
    stub = '\n'.join(l for l in _syn_table().split('\n') if not l.startswith('CLASS TABLE PROBE'))   # the header line stays, as on a truncated real table
    run('C12 a TRUNCATED class table is NOT MEASURED, never a pass', _SYN_BANDS, stub,
        pin_txt=pinbase, expect_kill=False,
        expect_in=['NO completion token', "D2' plausibility       NOT MEASURED",
                   'D3 class sign          NOT MEASURED'])
    # C6 -- a NEW beyond-2x cell kills D2, but only against a pin that does not carry it.
    pin0 = pinbase
    run('C6 a NEW beyond-2x cell KILLS D2 (clause 6)', _SYN_BANDS,
        _syn_table(cons_pf='-5.0000'), pin_txt=pin0, expect_kill=True,
        expect_in=['NEW beyond-2x', 'D2 (2x edge AND implausible)'])
    # C7 -- the SAME cell, once PINNED, is OPEN-KNOWN and does NOT kill. The ratchet, demonstrated.
    run('C7 the same cell PINNED is OPEN-KNOWN and does NOT kill', _SYN_BANDS,
        _syn_table(cons_pf='-5.0000'),
        pin_txt=pin0 + 'EDGE2X | MCE | eps_i | consumption_pct\n', expect_kill=False,
        expect_in=['pinned 1; NEW 0'])

    # ⚖ R88 (§1.-579, P0.5 §1.-583) -- R64's exclusion is RETIRED, and that is tested in BOTH directions: a COMPUTED INHERITED
    # OUTSIDE cell (which R64 removed from the denominator) now STAYS in it -- the MCE denominator is the same 3 banded cells as a
    # AUSPAC-OWN outside cell gives -- and no D2c line is printed at all.
    run('C16 a COMPUTED INHERITED cell STAYS in D2\'s denominator (R88)', _SYN_BANDS,
        _syn_table(cons_pf='-5.0000', cons_inherited='computed'),
        pin_txt=pin0 + 'EDGE2X | MCE | eps_i | consumption_pct\n', expect_kill=False,
        expect_in=['MCE  INSIDE   3 /   4', '1 carry a COMPUTED INHERITED label'], expect_out=['D2c', 'AUSPAC-OWN  '])
    run('C17 a AUSPAC-OWN outside cell gives the SAME denominator as C16 (R88: the label moves no count)', _SYN_BANDS,
        _syn_table(cons_pf='-5.0000'),
        pin_txt=pin0 + 'EDGE2X | MCE | eps_i | consumption_pct\n', expect_kill=False,
        expect_in=['MCE  INSIDE   3 /   4', '0 carry a COMPUTED INHERITED label'], expect_out=['D2c'])

    # ⚖ R93 (§1.-584) -- DISCLOSURE-FIRST, both directions. C19: a wrong sign on an R93-v3 SIGN row with no pinned history is
    # NOT a kill. C20: the SAME wrong sign on the same row once the pin has recorded it AGREEING (a D3_VAL row) IS a kill -- the
    # exemption expires by itself. C21: a v2 SIGN row with no pinned history still KILLS (the rule reaches v3 rows only).
    _b19 = _SYN_BANDS.replace('#SIGN eps_i | exports_pct | AGREE- | selftest sign-only row',
                              '#SIGN eps_i | exports_pct | AGREE+ | R93-v3: selftest (the fixture exports are -0.07 in every regime)')
    assert _b19 != _SYN_BANDS
    run('C19 an R93-v3 sign row with no pinned history is DISCLOSURE-FIRST, not a kill', _b19, _syn_table(), pin_txt=pinbase,
        expect_kill=False, expect_in=['R93 DISCLOSURE-FIRST'])
    run('C20 the same row once pinned (D3_VAL agreeing) KILLS on a lost sign -- R93 expires', _b19, _syn_table(),
        pin_txt=pinbase + ''.join('D3_VAL | %s | eps_i | exports_pct | 0.070000 | 9\n' % r for r in ('R0', 'MCE', 'HY')),
        expect_kill=True, expect_in=['THE STAGE LOST THIS SIGN'])
    _b21 = _b19.replace('R93-v3: selftest', 'v2: selftest')
    run('C21 a v2 sign row with no pinned history still KILLS (R93 reaches v3 rows only)', _b21, _syn_table(), pin_txt=pinbase,
        expect_kill=True, expect_in=['THE STAGE LOST THIS SIGN'])

    # C18 -- D0 is LIVE in the token: a NEW long-run failure KILLS the scoreboard (dd-form charter §4).
    open(LR_REPORT, 'w', encoding='utf-8').write(_lrn._syn([('LR1', 'syn', 'R0', 'AU_YER', 1.0, 0.02, 0.5, 0.5, 'FAIL')]))
    run('C18 a NEW long-run neutrality failure KILLS via D0', _SYN_BANDS, _syn_table(), pin_txt=pinbase,
        expect_kill=True, expect_in=['NEW FAILURE LR1/syn/R0/AU_YER', 'D0 long-run neutral    FAIL'])
    BANDS, TABLE, PIN = keep
    LR_REPORT, LR_PIN = keep_lr
    shutil.rmtree(d, ignore_errors=True)
    print('=' * 94)
    print('check_three_regime SELF-TEST -- can each kill be SEEN to fire, and only on its own cause?')
    print('=' * 94)
    bad = 0
    for label, ok, note, rc in results:
        print('  %s %s%s' % ('PASS' if ok else 'FAIL', label, ('   [' + note + ']') if note else ''))
        bad += 0 if ok else 1
    print('')
    print('SELF-TEST: %s (%d of %d)' % ('PASS' if not bad else 'FAIL', len(results) - bad, len(results)))
    return 1 if bad else 0


if __name__ == '__main__':
    if '--selftest' in sys.argv[1:]:
        sys.exit(selftest())
    sys.exit(main(sys.argv[1:]))
