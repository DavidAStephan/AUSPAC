#!/usr/bin/env python3
"""check_auspac_irf.py -- CHECK U: AUSPAC's exhibit NUMBERS and DECLARED DEFAULTS, against
the artefacts that produce them.

WHY THIS EXISTS (register 1.-119; driver research/sessions_archive/NEXT_SESSION_dd_twin_cutover.md 3(1))

Production carries Check P (auspac/aux/check_paper_irf.py) because RDP 11.1's whole regime
table was found a vintage behind -- output-gap troughs -0.535/-0.489/-0.527 against a live
-0.336/-0.325/-0.342 -- under a note claiming every row was read from the pin file. AUSPAC
had no analogue, and 1.-118's convention flip re-pinned the 6.2 exhibit (auspac-PF business
investment -0.0703 @Q11 -> -0.0783 @Q12, GDP -0.1554 @Q20 -> -0.1590 @Q19, parity-1 business
investment 6.45 -> 7.41 % of certified). Nothing mechanical could see a doc left quoting the
old peaks.

AUSPAC's ten existing guards read report NUMBERS; Check T reads report PROSE, but only
ABSENCE claims ("X has no driver") and a fixed table of CAPABILITY phrases. Neither can see
a quoted IRF value, and neither can see a stated DEFAULT.

WHAT THE FIRST RUN FOUND, which is why section 2 exists at all. The sweep behind this guard
found the dominant live-staleness class in AUSPAC was not IRF numbers but DECLARED DEFAULTS
and STATUS claims, all left behind by two ruled flips:
  * auspac_baseline.m said "DEFAULT 'none'" and "res_window (default 1)" -- eighty lines above
    res_carry = 'hosts' and res_window = 12, which 1.-118 had made the defaults;
  * monetary_irf.m and cutover_package.m both printed "all residuals zero except the shock",
    which the same flip had made false, into the reports parity is read from -- and nothing
    moved, because the convention is INERT for an exercise that differences two simulations;
  * pf_monetary_irf.m and pf_e2_e3.m both printed "trend-OFF", five sessions after 1.-88 made
    trend-ON the ruled default; pf_exhibit_setup.m's own header said the same;
  * monetary_irf.m typed "The magnitude is 3.6% of certified" for the price leg where the
    live pair on its own line 50 gives 42.3 % -- a hardcoded baseline decoupled by ~12x;
  * monetary_irf.m's summary said "prices miss sign" three lines above its own "SIGN passes on
    ALL EIGHT legs", and directly under WALL P8 reading ": true";
  * cutover_package.m listed 6.2, 6.3 and 6.5 as OWED, on the ground that "AUSPAC is
    BACKWARD only ... the single largest remaining piece of the cutover package" -- false since
    1.-80 built the PF auspac, and all three DELIVERED at 1.-86.

WHAT IT CHECKS

Section 1 -- EXHIBIT NUMBERS. An EXPLICIT claim registry, Check P's doctrine: each entry names
  a claim site, a regex with one capturing group, and the authoritative report + quantity it
  must equal. Explicit means false positives are impossible and an unguarded claim shows up as
  a visible registry gap rather than as silence. Tolerance is half a unit in the last published
  digit, so a doc rounding -0.07834 to -0.0783 passes and a genuinely moved number fails.

Section 3 -- INTRA-REPORT CONSISTENCY (added 1.-120). A report's PROSE against that same
  report's OWN wall verdicts. This class has now bitten THREE TIMES and no guard could see any
  of them, because every one of them is internally sourced -- the number is live, the wall is
  green, and the sentence describing them is wrong:
    * 1.-97   monetary_irf said "THERE IS STILL NO TERM STRUCTURE IN THE AUSPAC" three screens
              below its own WALL P13/P14, which were reading AUSPAC's 10y response.
    * 1.-119  the same report's summary said "prices miss sign" three lines above its own
              "SIGN passes on ALL EIGHT legs" and directly under WALL P8 reading ": true".
    * 1.-120  the same report's summary said "PHASE exactly on both investment legs" while
              WALL P5q and P7q both read ": false" -- and it was FALSE WHEN WRITTEN (git show
              6d4a5587 has P5q already false). It was then carried verbatim into the DECISION
              MEMO the principal ruled the parity-wall question on.
  The test is mechanical: a claim phrase is paired with the WALL ID whose verdict decides it,
  and the two must agree. Registry-based like section 1, for the same reason -- an unguarded
  claim is a visible gap, a heuristic over English is a stream of false positives.

Section 4 -- CONVENTION PINNING (added 1.-121). A `auspac_baseline` config LABELLED with a
  convention name must PIN that convention, never inherit it from the default.
  WHY: 1.-118 made res_carry='hosts' the default, and THIRTEEN probe configurations written as
  `NONE = struct('trend', true)` -- control arms whose entire purpose is to be the UN-CARRIED
  baseline -- silently became carried arms. Each one now duplicates the arm it was built to be
  compared against, so the comparison is vacuous and reports a difference of zero as a finding.
  Nothing could see it: it is a struct OMISSION, not a prose claim (sections 2 and 3 are blind),
  no number moved, and no token changed. This is the EIGHTH instance of the register's own
  "PINNING IS NOT A ONE-TIME ACT" (1.-107) and the largest -- one default flip retired thirteen
  controls at once.
  ⚠ It is a LATENT hazard, not a live corruption: no battery item is affected. pf_phase2_probe's
  historical leg is pinned explicitly (1.-107's own fix) and rb3a_probe deliberately runs the
  shipped default. The damage is to any probe RE-RUN from here, which is exactly the class
  CLAUDE.md names -- "a superseded tool that still runs is a hazard; one that checks itself
  against the authoritative artefact is not".

Section 2 -- DECLARED DEFAULTS. Every prose claim of the form "default X" about a auspac option,
  resolved against the LIVE assignment parsed from the source. This is mechanical, not
  linguistic: the option's default is read from its own `name = value;` line in the file that
  owns it, and the prose must agree. Over-inclusive by the Check M / Check J doctrine, with a
  hand-adjudicated verdict per candidate in auspac_irf_pin.txt, so the guard fires on the NEXT
  case rather than restating the known ones.

STATED LIMITS, because a guard that oversells itself is worse than none:
  * Section 1 checks only what the registry names. It CANNOT find an unguarded claim. That is
    the deliberate trade Check P makes -- a registry gap is visible in the run output ("found
    no claim to check"), a heuristic's false positives are not.
  * Section 2 tests the DECLARED default against the ASSIGNED default. It cannot see a default
    that is correct but wrong for the model, and it cannot see a claim about behaviour ("the
    option is bit-identical when unused") that was true only under the old default. Those need
    a reader.
  * Neither section reads the model. A number can be internally consistent across every auspac
    artefact and still be wrong; that is what the battery walls are for.
  * It reads GENERATED reports, so it is only as current as the last battery run. A report
    older than its generator is the one thing this cannot detect -- run the battery first.

Exit 0 = PASS. Exit 1 = a stale claim, an unadjudicated default candidate, or a missing artefact.
Usage: python3 auspac/aux/check_auspac_irf.py [--verbose]
"""
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
AUSPAC = os.path.join(REPO, 'auspac')
PIN = os.path.join(AUSPAC, 'aux', 'auspac_irf_pin.txt')

NUM = r'[-+]?\d+\.?\d*(?:[eE][-+]?\d+)?'
VERBOSE = '--verbose' in sys.argv


def rd(rel):
    p = os.path.join(AUSPAC, rel)
    return open(p).read() if os.path.exists(p) else None


def norm(t):
    """Normalise a doc for claim matching.

    ⚠ THE UNICODE MINUS IS NOT COSMETIC. Every auspac doc writes negative peaks with U+2212
    (−), not ASCII hyphen, because they are prose. A registry written with `-` matched NOTHING
    and reported five 'claim not found' gaps that looked like registry drift -- a guard that
    silently checks nothing is the failure mode this file exists to prevent, so the gaps are
    printed loudly and the normaliser is applied on both sides. Whitespace collapses too, so a
    claim may be reflowed across lines without retiring its registry entry.
    """
    for dash in ('\u2212', '\u2013', '\u2014'):
        t = t.replace(dash, '-')
    t = t.replace('\u2192', '->')           # the docs' arrow, in every re-pin claim
    return re.sub(r'\s+', ' ', t)


# =============================================================== the authoritative side
def authority():
    """Quantities READ from AUSPAC's own generated exhibit reports.

    These reports are AUSPAC's CURRENT_IRF_PINS.txt: each is written end to end by its
    generator on every battery run, from objects the generator computes. Nothing here is typed.
    """
    A, missing = {}, []

    # ---- 6.2, AUSPAC-PF vs certified ll-R1 (pf_monetary_irf_report.txt) ----------------
    t = rd('parity/pf_monetary_irf_report.txt')
    if t is None:
        missing.append('parity/pf_monetary_irf_report.txt')
    else:
        # "  consumption       -0.2460 %    @Q22       -0.5267 @Q8       0.5329 true   false"
        for leg in ['consumption', 'business inv', 'dwelling inv', 'prices (pi)',
                    'unemployment', 'term structure', 'exchange rate', 'GDP']:
            m = re.search(r'^\s{2}%s\s+(%s)\s*%%?/?q?\s*(?:pp)?\s*(?:ann)?\s*@Q(\d+)'
                          % (re.escape(leg), NUM), t, re.M)
            if m:
                A[('pf62', leg)] = (float(m.group(1)), int(m.group(2)))
        m = re.search(r'ratio forward/backward\s+(%s)' % NUM, t)
        if m:
            A[('pf62', 'fb ratio')] = (float(m.group(1)), None)

    # ---- parity 1, AUSPAC-R0 as % of certified (monetary_irf_report.txt) ---------------
    t = rd('parity/monetary_irf_report.txt')
    if t is None:
        missing.append('parity/monetary_irf_report.txt')
    else:
        for leg in ['consumption', 'business inv', 'dwelling', 'term struct',
                    'exchange rate', 'unemployment']:
            m = re.search(r'^\s{4}%s\s+(%s)%%' % (re.escape(leg), NUM), t, re.M)
            if m:
                A[('p1pct', leg)] = (float(m.group(1)), None)

    # ---- the BALANCED-GROWTH COHERENCE TRIPLE (bgp_coherence_probe_report.txt) --------
    # ⭑ ADDED 2026-08-31 with T10, in the SAME EDIT as the RDP §2 paragraph that quotes these
    # three numbers -- the K3 rule this registry's own S11 block states. All three are WALLED
    # (0.013 / 0.022 / 0.020 %/q), so a doc left holding a superseded value would be claiming a
    # wall result, which is the worst class of stale number this file exists to catch.
    t = rd('probes/bgp_coherence_probe_report.txt')
    if t is None:
        missing.append('probes/bgp_coherence_probe_report.txt')
    else:
        for key, lhs in (('econ',   r'g\(POTENTIAL\) - g\(EXPENDITURE\)'),
                         ('sector', r'g\(POTENTIAL\) - g\(sector VA\)'),
                         ('trans',  r'g\(sector VA\) - g\(sector POTL\)')):
            m = re.search(r'\|\s*%s\s*\|\s*=\s*([\d.]+) %%/q' % lhs, t)
            if m:
                A[('bgp', key)] = (float(m.group(1)), None)

    # ---- the PF horizon wall (pf_phase2_report.txt) ----------------------------------
    t = rd('probes/pf_phase2_report.txt')
    if t is None:
        missing.append('probes/pf_phase2_report.txt')
    else:
        # anchored on the WALL line: a loose 'LEG C ... <number>' match picks up a
        # narrative 4.977e-03 six screens earlier -- two orders wrong, and plausible.
        m = re.search(r'worst relative difference in the consumption IRF = ([\d.]+e-\d+) \(wall', t)
        if m:
            A[('pf', 'legc')] = (float(m.group(1)), None)

    # ---- the AUSPAC's compiled dimensions (aux/auspac_model_object.json) ------------------
    # ⭑ AUSPAC analogue of production's Check I, added at §1.-133 with the RDP's new
    # §2 "Two Model Forms" subsection: the paper now STATES AUSPAC's dimensions, and before
    # this nothing mechanical could see them go stale. Read from the exported model object,
    # never from the .mod and never typed.
    import json as _json
    _tmo = os.path.join(AUSPAC, 'aux', 'auspac_model_object.json')
    if not os.path.exists(_tmo):
        missing.append('aux/auspac_model_object.json')
    else:
        _c = _json.load(open(_tmo))['counts']
        for _k in ('endo', 'orig_endo', 'aux', 'exo', 'param'):
            A[('auspacdim', _k)] = (float(_c[_k]), None)

    # ---- PHASE 6: the estimation coverage table (aux/phase6_estimation_report.txt) ----
    # ⭑ ADDED 2026-09-07 (register §1.-357, R-CUT-1 ruled NO). The ruling's payload is that the
    # two significant native rejections become a DISCLOSURE in the paper instead of a coefficient
    # change -- so the paper now states them, and an unguarded number in the paper is exactly what
    # §1.-119 built this guard for. The source is the GENERATED table, which itself asserts its
    # export is fresh against the .mod and that T17's ported column still matches the live model.
    _p6 = os.path.join(AUSPAC, 'aux', 'phase6_estimation_report.txt')
    if not os.path.exists(_p6):
        missing.append('aux/phase6_estimation_report.txt')
    else:
        t = open(_p6, encoding='utf-8').read()
        m = re.search(r'PHASE 6 TABLE: PASS\s+--\s+(\d+) compiled speeds; (\d+) with a native NLS '
                      r'estimate, (\d+) escalated', t)
        if m:
            A[('phase6', 'nspeed')] = (float(m.group(1)), None)
            A[('phase6', 'nnative')] = (float(m.group(2)), None)
            A[('phase6', 'nescal')] = (float(m.group(3)), None)
        for _nm, _key in (('au_ecm_pac_mining', 'mining'), ('au_ecm_pac_pq', 'prices')):
            m = re.search(re.escape(_nm) + r'\s+native ([\d.]+) \(t ([\d.]+)\)\s+vs ported ([\d.]+)', t)
            if m:
                A[('phase6', _key + '_native')] = (float(m.group(1)), None)
                A[('phase6', _key + '_t')] = (float(m.group(2)), None)
                A[('phase6', _key + '_ported')] = (float(m.group(3)), None)

    # ---- STAGE 1: the six-shock battery (shock_battery_report.txt) -------------------
    # ⚖ ROW P0.1 (register §1.-580): the production-parity object is RETIRED from every battery. Stages 1, 1b and
    # the class-bands block now read the SEALED last run (parity/retired_parity_L135A/, MANIFEST sha256 per file) --
    # a record that cannot move, so a doc quoting it is checked against evidence, never against a report a hand
    # run may have rewritten. A hand re-run writes parity/*.txt, which nothing here reads.
    # ⭑ ADDED AT §1.-133, driver NEXT_SESSION_dd_twin_RDP.md STAGE 2: "Build the guard BEFORE
    # the prose it guards, so no claim is ever briefly unguarded." Stage 1 produced ~90 legs of
    # new numbers that the register, the findings memo and the paper all quote; before this,
    # NOTHING could see a doc left holding a superseded one.
    t = rd('parity/retired_parity_L135A/shock_battery_report.txt')
    if t is None:
        missing.append('parity/retired_parity_L135A/shock_battery_report.txt')
    else:
        m = re.search(r'SHOCK BATTERY \(6 shocks \+ 1 null port\): TIER 1 STRUCTURAL MISS on (\d+) '
                      r'leg\(s\); TIER 2 PHASE MISS on (\d+); (\d+) of (\d+) TIER-3 COMPARATORS '
                      r'OUTSIDE BAND; (\d+) UNATTRIBUTED', t)
        if m:
            A[('sb', 't1miss')]  = (float(m.group(1)), None)
            A[('sb', 't2miss')]  = (float(m.group(2)), None)
            A[('sb', 't3out')]   = (float(m.group(3)), None)
            A[('sb', 't3n')]     = (float(m.group(4)), None)
            A[('sb', 'unattr')]  = (float(m.group(5)), None)
        # the two headline per-leg numbers, each read from its own leg line
        m = re.search(r'TIER 1 STRUCTURAL \(BLOCKS\)\s+sign\s+PASS (\d+) / MISS (\d+)', t)
        if m:
            A[('sb', 't1pass')] = (float(m.group(1)), None)
            A[('sb', 't1n')] = (float(m.group(1)) + float(m.group(2)), None)   # decidable set, DERIVED (ladder row 0.1 grew it 83 -> 92)
        m = re.search(r'TIER 2 PHASE\s+\(BLOCKS\)\s+peak quarter\s+PASS (\d+) / MISS (\d+)', t)
        if m:
            A[('sb', 't2pass')] = (float(m.group(1)), None)
            A[('sb', 't2n')] = (float(m.group(1)) + float(m.group(2)), None)
        m = re.search(r'^  gdp_pct\s+\+0\.962798 Q200 level\s+(%s) @Q' % NUM, t, re.M)
        if m:
            A[('sb', 'pop gdp lr')] = (float(m.group(1)), None)
        m = re.search(r'^  gdp_pct\s+\+0\.611914 peak @Q12\s+(%s) @Q(\d+)' % NUM, t, re.M)
        if m:
            A[('sb', 'ustar gdp')] = (float(m.group(1)), int(m.group(2)))
        m = re.search(r'NORMALISATION BASE IS (%s) — BELOW THE 1e-12 FLOOR' % NUM, t)
        if m:
            A[('sb', 'popA base')] = (float(m.group(1)), None)
        m = re.search(r"over au_pac\.mod's declarations : (\d+) match", t)
        if m:
            A[('sb', 'nullport ctrl')] = (float(m.group(1)), None)

    # ---- STAGE 1b: the measured attributions (phase_attribution_report.txt) ----------
    t = rd('parity/retired_parity_L135A/phase_attribution_report.txt')
    if t is None:
        missing.append('parity/retired_parity_L135A/phase_attribution_report.txt')
    else:
        m = re.search(r'PHASE ATTRIBUTION: (\d+) of (\d+) LOCALISED \(I (\d+) / H-up (\d+) / '
                      r'H-speed (\d+) / S (\d+)\); (\d+) MULTI-SOURCE; (\d+) OPEN', t)
        if m:
            for i, k in enumerate(['loc', 'owed', 'I', 'Hup', 'Hsp', 'S', 'M', 'O'], start=1):
                A[('pa', k)] = (float(m.group(i)), None)
        m = re.search(r'^    AU_HH_COR\s+(\d+) chain', t, re.M)
        if m:
            A[('pa', 'hhcor chains')] = (float(m.group(1)), None)
        m = re.search(r'CHAINS LANDING ON AN ACTUAL §1\.-125 PHASE RULING: (\d+) of (\d+)', t)
        if m:
            A[('pa', 'ruled chains')] = (float(m.group(1)), None)
        m = re.search(r'over Q1-200 = (%s)' % NUM, t)
        if m:
            A[('pa', 'p43a resid')] = (float(m.group(1)), None)

    # ---- ladder row 0.2/0.6 (2026-09-02): the CLASS BANDS block (equivalence_report.txt) ----
    # Comparator numbers quoted in the RDP's AUSPAC class note are READ from the block the battery
    # prints; the block computes no flag, and neither does this -- it only keeps the prose honest.
    t = rd('parity/retired_parity_L135A/equivalence_report.txt')
    if t is None:
        missing.append('parity/retired_parity_L135A/equivalence_report.txt')
    else:
        m = re.search(r'(\d+) leg-bands read; AUSPAC outside (\d+), PRODUCTION outside (\d+)\.', t)
        if m:
            A[('cb', 'n')] = (float(m.group(1)), None); A[('cb', 'auspac out')] = (float(m.group(2)), None)
            A[('cb', 'prod out')] = (float(m.group(3)), None)
        m = re.search(r'^  eps_i\s+cpi_inflation_yy_pp@RBA\s+\S+\s+(%s) @Q(\d+)\s+(\w+)\s+(%s) @Q(\d+)\s+(\w+)' % (NUM, NUM), t, re.M)
        if m:
            A[('cb', 'rba auspac')] = (float(m.group(1)), int(m.group(2))); A[('cb', 'rba cert')] = (float(m.group(4)), int(m.group(5)))

    # ---- WALL T7, the projection output-gap level (tot_parking_report.txt) -----------
    t = rd('parity/tot_parking_report.txt')
    if t is None:
        missing.append('parity/tot_parking_report.txt')
    else:
        m = re.search(r'mean AU_Y_GAP over\s*\n\s*Q\d+-\d+ = (%s)' % NUM, t)
        if m:
            A[('t7', 'ygap')] = (float(m.group(1)), None)
    return A, missing


# ============================================================ SECTION 1: the registry
# (label, file under auspac/ or REPO, regex with ONE capturing group, authority key)
# A claim site is listed here EXPLICITLY. Adding a claim to a doc without adding it here is
# invisible to this guard -- that is Check P's trade, made knowingly.
REGISTRY = [
    # -- auspac/README.md, the trap ledger's live 1.-118 entry
    # P49 (§1.-137): the §1.-118 re-pin sentence is [superseded] in the README; these three
    # rows now guard the P49 re-pin sentence that replaced it as the live claim.
    # ⭐⭐ REPAIRED 2026-09-01 (§1.-249). THE `business inv` ROW'S REGEX MATCHED NOTHING and had
    # been reporting `claim not found` -- the exact "a guard that silently checks nothing"
    # failure this file's own header warns about, in this file. It anchored on
    # `re-pinned the exhibit again**: business inv **`, wording the README stopped using when
    # the S10A vintage was written as `**The Stage-2 regenerations**:`. MEASURED COST: the claim
    # it should have guarded was stale at -2.1164 against a live -2.1175, and only the GDP row
    # (whose looser anchor still matched) fired. ⛔ THE PROSE WAS NOT CONTORTED TO FIT THE DEAD
    # REGEX -- the README now carries an explicit, stable `LIVE §6.2 PIN` marker and BOTH rows
    # anchor on it, so the next re-pin cannot silently orphan one of them. NON-GREEDY on
    # purpose: the normaliser collapses whitespace, so a greedy [^\n]* would run past this
    # sentence to the last matching pair anywhere later in the file.
    ('README 6.2 business inv peak', 'auspac/README_BUILD_HISTORY.md',
     r'LIVE §6\.2 PIN[^\n]*?business inv \*\*(-[\d.]+)\*\*', ('pf62', 'business inv')),
    ('README 6.2 GDP peak', 'auspac/README_BUILD_HISTORY.md',
     r'LIVE §6\.2 PIN[^\n]*?GDP \*\*(-[\d.]+)\*\*', ('pf62', 'GDP')),
    ('README parity-1 business inv %', 'auspac/README_BUILD_HISTORY.md',
     r'parity-1\s+business inv \*\*([\d.]+) %\*\*', ('p1pct', 'business inv')),
    # -- the standing roadmap ledger (stage-6 row)
    ('roadmap LEG C after flip', 'research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md',
     r'LEG C 1\.177e-04 -> \*\*([\d.]+e-\d+)\*\* \(better\)', ('pf', 'legc')),
    ('roadmap WALL T7 after flip', 'research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md',
     r'`WALL T7 = (-[\d.]+) : true`', ('t7', 'ygap')),
    ('roadmap 6.2 business inv peak', 'research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md',
     r'business inv -0\.0703 @Q11 -> (-[\d.]+) @Q12', ('pf62', 'business inv')),
    # -- STAGE 1 (§1.-133). The findings memo and the register both quote these; the registry
    #    is EXPLICIT, so an unguarded claim shows up as a visible gap rather than as silence.
    ('findings T1 miss count', 'research/paper_rdp/dd_twin_rdp_2026-08-23/FINDINGS_P40_P44.md',
     r'\*\*T1 sign PASS 73 / MISS (\d+)\*\*', ('sb', 't1miss')),
    ('findings T2 miss count', 'research/paper_rdp/dd_twin_rdp_2026-08-23/FINDINGS_P40_P44.md',
     r'\*\*T2 phase PASS 3 / MISS (\d+)\*\*', ('sb', 't2miss')),
    ('findings T3 outside', 'research/paper_rdp/dd_twin_rdp_2026-08-23/FINDINGS_P40_P44.md',
     r'T3 (\d+) of 83 outside the retained band', ('sb', 't3out')),
    ('findings unattributed', 'research/paper_rdp/dd_twin_rdp_2026-08-23/FINDINGS_P40_P44.md',
     r'returned \*\*(\d+) UNATTRIBUTED\*\* legs', ('sb', 'unattr')),
    ('findings pop-B GDP long run', 'research/paper_rdp/dd_twin_rdp_2026-08-23/FINDINGS_P40_P44.md',
     r'gives long-run GDP \*\*\+([\d.]+) %\*\*', ('sb', 'pop gdp lr')),
    ('findings ustar GDP', 'research/paper_rdp/dd_twin_rdp_2026-08-23/FINDINGS_P40_P44.md',
     r'Twin `\+([\d.]+) % @Q71`', ('sb', 'ustar gdp')),
    ('findings null-port control', 'research/paper_rdp/dd_twin_rdp_2026-08-23/FINDINGS_P40_P44.md',
     r"over \*\*production's own `au_pac\.mod`\*\* returns \*\*(\d+) matches\*\*",
     ('sb', 'nullport ctrl')),
    ('findings localised count', 'research/paper_rdp/dd_twin_rdp_2026-08-23/FINDINGS_P40_P44.md',
     r'PHASE ATTRIBUTION: (\d+) of 25 LOCALISED', ('pa', 'loc')),
    ('findings multi-source', 'research/paper_rdp/dd_twin_rdp_2026-08-23/FINDINGS_P40_P44.md',
     r'The (\d+) \(M\) legs are all `eps_s`', ('pa', 'M')),
    ('findings HH_COR chains', 'research/paper_rdp/dd_twin_rdp_2026-08-23/FINDINGS_P40_P44.md',
     r'\| `AU_HH_COR` \| \*\*(\d+)\*\* \|', ('pa', 'hhcor chains')),
    ('findings ruled chains', 'research/paper_rdp/dd_twin_rdp_2026-08-23/FINDINGS_P40_P44.md',
     r'\*\*(\d+) of 20 localised chains reach an actual §1\.-125 phase ruling\.\*\*',
     ('pa', 'ruled chains')),
    ('findings P43-A residual', 'research/paper_rdp/dd_twin_rdp_2026-08-23/FINDINGS_P40_P44.md',
     r'measured with no differencing, is \*\*([\d.]+e-\d+)\*\*', ('pa', 'p43a resid')),
    # -- ⭑ THE RDP's NEW §2 SUBSECTION (§1.-133). Driver criterion 5: "every IRF number in the
    #    rewritten paper is covered by a Check P analogue reading AUSPAC's own pin file, with an
    #    explicit claim registry so an unguarded claim shows up as a VISIBLE REGISTRY GAP rather
    #    than silence." Extended here to AUSPAC's DIMENSIONS for the same reason.
    ('RDP auspac endo count', 'documentation/rdp/sections/S02_overview.tex',
     r'AUSPAC compiles to \\textbf\{(\d+) endogenous variables\}', ('auspacdim', 'endo')),
    ('RDP auspac declared count', 'documentation/rdp/sections/S02_overview.tex',
     r'endogenous variables\} \((\d+) declared', ('auspacdim', 'orig_endo')),
    ('RDP auspac aux count', 'documentation/rdp/sections/S02_overview.tex',
     r'declared, (\d+) preprocessor', ('auspacdim', 'aux')),
    # ⚠⚠ ANCHORED ON THE AUSPAC'S OWN SENTENCE, AND THAT IS NOT FUSSiness. The first draft of
    # this entry read r'\\textbf\{(\d+) exogenous shocks\}' and matched PRODUCTION's "92
    # exogenous shocks" three paragraphs earlier IN THE SAME FILE -- so it reported AUSPAC's
    # exogenous count as 92 against a live 47 and Check U went FAIL on its first run. The
    # guard caught it, which is the point; but an UNANCHORED claim regex in a file that
    # describes TWO models is the §1.-111 class ("a device meant to remove a wall's influence
    # re-creating it elsewhere") in registry form -- it would have "guarded" an AUSPAC number
    # against a production one and printed PASS for as long as the two happened to agree.
    ('RDP auspac exo count', 'documentation/rdp/sections/S02_overview.tex',
     r'AUSPAC compiles to \\textbf\{\d+ endogenous variables\} \(\d+ declared, \d+ preprocessor '
     r'auxiliaries\), \\textbf\{(\d+) exogenous shocks\}', ('auspacdim', 'exo')),
    ('RDP auspac param count', 'documentation/rdp/sections/S02_overview.tex',
     r'\\textbf\{(\d+) parameters\}, across thirteen blocks', ('auspacdim', 'param')),
    # -- programme RW (register §1.-1244, 2026-12-07): the rewrite's dimensions paragraph (Section 2.6, sections_rw/W02_glance.tex),
    #    guarded now rather than at landing. Each regex is anchored on its own sentence (the §1.-133 lesson above).
    ('RDP-RW auspac declared count', 'documentation/rdp/sections_rw/W02_glance.tex',
     r'AUSPAC has (\d+) equations, grouped into fifteen blocks', ('auspacdim', 'orig_endo')),
    ('RDP-RW auspac aux count', 'documentation/rdp/sections_rw/W02_glance.tex',
     r'Dynare adds (\d+) auxiliary variables for longer lags', ('auspacdim', 'aux')),
    ('RDP-RW auspac endo count', 'documentation/rdp/sections_rw/W02_glance.tex',
     r'so AUSPAC solves for (\d+) endogenous variables', ('auspacdim', 'endo')),
    ('RDP-RW auspac exo count', 'documentation/rdp/sections_rw/W02_glance.tex',
     r'AUSPAC has (\d+) exogenous variables, which are the residuals', ('auspacdim', 'exo')),
    ('RDP-RW auspac param count', 'documentation/rdp/sections_rw/W02_glance.tex',
     r'AUSPAC has (\d+) parameters, a count that includes the expectation weights', ('auspacdim', 'param')),
    # -- ⭑ THE RDP's PORTED-SPEEDS DISCLOSURE (§1.-357, R-CUT-1 = NO). Each regex is ANCHORED on
    #    this paragraph's own wording, per the §1.-133 lesson: an unanchored count in a file that
    #    describes TWO models once matched production's number and printed PASS.
    ('RDP ported speeds n', 'documentation/rdp/sections/S02_overview.tex',
     r'Of the \\textbf\{(\d+)\} error-correction speeds AUSPAC compiles', ('phase6', 'nspeed')),
    ('RDP ported speeds native n', 'documentation/rdp/sections/S02_overview.tex',
     r'speeds AUSPAC compiles, \\textbf\{(\d+)\} carry a native', ('phase6', 'nnative')),
    ('RDP ported speeds rejecting n', 'documentation/rdp/sections/S02_overview.tex',
     r'On the\s+remaining \\textbf\{(\d+)\} the native estimate is both precise',
     ('phase6', 'nescal')),
    ('RDP mining native speed', 'documentation/rdp/sections/S02_overview.tex',
     r'mining investment speed, natively \\textbf\{([\d.]+)\}', ('phase6', 'mining_native')),
    ('RDP mining ported speed', 'documentation/rdp/sections/S02_overview.tex',
     r'mining investment speed, natively \\textbf\{[\d.]+\} against\s+a ported \$([\d.]+)\$',
     ('phase6', 'mining_ported')),
    ('RDP mining native t', 'documentation/rdp/sections/S02_overview.tex',
     r'a ported \$[\d.]+\$ \(\$t=\\textbf\{([\d.]+)\}\$\), and the non-mining',
     ('phase6', 'mining_t')),
    ('RDP prices ported speed', 'documentation/rdp/sections/S02_overview.tex',
     r'value-added price speed, natively\s+\\textbf\{[\d.]+\} against a ported \\textbf\{([\d.]+)\}',
     ('phase6', 'prices_ported')),
    ('RDP prices native speed', 'documentation/rdp/sections/S02_overview.tex',
     r'value-added price speed, natively\s+\\textbf\{([\d.]+)\}', ('phase6', 'prices_native')),
    ('RDP prices native t', 'documentation/rdp/sections/S02_overview.tex',
     # ⚠ ONE space, not two: norm() collapses all whitespace, so a regex carrying the doc's
     # own double space after a full stop matches NOTHING. This entry was written with two and
     # reported a gap on its first run -- the registry printed it loudly, which is the design.
     r'against a ported \\textbf\{[\d.]+\} \(\$t=\\textbf\{([\d.]+)\}\$\)\.\s+Neither is adopted',
     ('phase6', 'prices_t')),
    ('RDP parity T1 pass', 'documentation/rdp/sections/S02_overview.tex',
     r'agrees on \\textbf\{(\d+)\} of \d+ decidable legs', ('sb', 't1pass')),
    ('RDP parity T1 n', 'documentation/rdp/sections/S02_overview.tex',
     r'agrees on \\textbf\{\d+\} of (\d+) decidable legs', ('sb', 't1n')),
    ('RDP parity T1 miss', 'documentation/rdp/sections/S02_overview.tex',
     r'decidable legs and misses on \\textbf\{(\d+)\}', ('sb', 't1miss')),
    ('RDP parity T2 pass', 'documentation/rdp/sections/S02_overview.tex',
     r'peak quarter\} agrees on \\textbf\{(\d+)\} of \d+', ('sb', 't2pass')),
    ('RDP parity T2 n', 'documentation/rdp/sections/S02_overview.tex',
     r'peak quarter\} agrees on \\textbf\{\d+\} of (\d+)', ('sb', 't2n')),
    ('RDP parity T2 miss', 'documentation/rdp/sections/S02_overview.tex',
     r'of \d+\s*and misses on \\textbf\{(\d+)\}', ('sb', 't2miss')),
    ('RDP parity T3 outside', 'documentation/rdp/sections/S02_overview.tex',
     r'and \\textbf\{(\d+)\} of \d+ relative-magnitude', ('sb', 't3out')),
    ('RDP auspac pop multiplier', 'documentation/rdp/sections/S02_overview.tex',
     r'long-run output multiplier is \\textbf\{\$\+([\d.]+)\$ per cent\}', ('sb', 'pop gdp lr')),
    # -- ⭑ T10 (2026-08-31): §2's de-drift paragraph quotes the BALANCED-GROWTH COHERENCE
    #    TRIPLE. Registered in the same edit as the prose (K3). Each regex is anchored on its
    #    own sentence clause, not on a bare number -- the §1.-133 lesson that an unanchored
    #    claim regex in a file describing TWO models will happily guard the wrong one.
    ('RDP coherence economy-wide', 'documentation/rdp/sections/S02_overview.tex',
     r'potential and expenditure growth is \\textbf\{([\d.]+)\} per cent per quarter',
     ('bgp', 'econ')),
    ('RDP coherence sector VA', 'documentation/rdp/sections/S02_overview.tex',
     r'potential and sector value-added growth is \\textbf\{([\d.]+)\} against 0\.022',
     ('bgp', 'sector')),
    ('RDP coherence transition', 'documentation/rdp/sections/S02_overview.tex',
     r'sector value-added and sector potential is \\textbf\{([\d.]+)\} against 0\.020',
     ('bgp', 'trans')),
    # -- S11's PROVENANCE paragraph repeats the three parity tallies. K3: an AUSPAC number in a
    #    .tex is registered IN THE SAME EDIT, or it is an unguarded claim that LOOKS guarded.
    ('RDP S11 T1 pass', 'documentation/rdp/sections/S11_properties.tex',
     r'agrees on the \\emph\{sign\} of (\d+) of \d+ decidable', ('sb', 't1pass')),
    ('RDP S11 T1 n', 'documentation/rdp/sections/S11_properties.tex',
     r'agrees on the \\emph\{sign\} of \d+ of (\d+) decidable', ('sb', 't1n')),
    ('RDP S11 T2 pass', 'documentation/rdp/sections/S11_properties.tex',
     r'on the \\emph\{peak quarter\} of (\d+) of \d+', ('sb', 't2pass')),
    ('RDP S11 T3 outside', 'documentation/rdp/sections/S11_properties.tex',
     r'one-per-cent relative band on (\d+) of \d+ magnitude', ('sb', 't3out')),
    # -- ladder row 0.6 (2026-09-02): the RDP's AUSPAC CLASS note, read from the CLASS BANDS block
    ('RDP auspac class bands n', 'documentation/rdp/sections/S02_overview.tex',
     r'across \\textbf\{(\d+)\} leg-band comparisons', ('cb', 'n')),
    ('RDP auspac class outside', 'documentation/rdp/sections/S02_overview.tex',
     r'AUSPAC sits outside its band on \\textbf\{(\d+)\}', ('cb', 'auspac out')),
    ('RDP prod class outside', 'documentation/rdp/sections/S02_overview.tex',
     r'the \\emph\{ll\} form on \\textbf\{(\d+)\}', ('cb', 'prod out')),
    ('RDP auspac RBA yy', 'documentation/rdp/sections/S02_overview.tex',
     r'AUSPAC\'s year-ended CPI trough of \$(-[\d.]+)\$', ('cb', 'rba auspac')),
    ('RDP prod RBA yy', 'documentation/rdp/sections/S02_overview.tex',
     r'the certified \$(-[\d.]+)\$ sits just outside', ('cb', 'rba cert')),
    # -- the live cutover driver
    ('driver LEG C after flip', 'research/sessions_archive/NEXT_SESSION_dd_twin_cutover.md',
     r'LEG C 1\.177e-04 -> \*\*([\d.]+e-\d+)\*\*', ('pf', 'legc')),
    ('driver WALL T7 after flip', 'research/sessions_archive/NEXT_SESSION_dd_twin_cutover.md',
     r'WALL T7 \+0\.06330 -> (-[\d.]+) : true', ('t7', 'ygap')),
    ('driver 6.2 business inv peak', 'research/sessions_archive/NEXT_SESSION_dd_twin_cutover.md',
     r'twin-PF business inv \*\*-0\.0703 @Q11 -> (-[\d.]+) @Q12\*\*', ('pf62', 'business inv')),
    ('driver 6.2 GDP peak', 'research/sessions_archive/NEXT_SESSION_dd_twin_cutover.md',
     r'GDP \*\*-0\.1554 @Q20 -> (-[\d.]+) @Q19\*\*', ('pf62', 'GDP')),
    ('driver parity-1 business inv %', 'research/sessions_archive/NEXT_SESSION_dd_twin_cutover.md',
     r'parity-1 business inv \*\*6\.45 -> ([\d.]+) %\*\*', ('p1pct', 'business inv')),
]


def close(paper, live):
    """Equal to half a unit in the last published digit of the QUOTED value."""
    s = repr(float(paper))
    if 'e' in s or 'E' in s:
        mant = s.split('e')[0]
        dec = len(mant.split('.')[1]) if '.' in mant else 0
        exp = int(s.split('e')[1])
        tol = 0.5 * 10 ** (-dec + exp)
    else:
        dec = len(s.split('.')[1]) if '.' in s else 0
        tol = 0.5 * 10 ** (-dec)
    return abs(float(paper) - float(live)) <= tol * (1 + 1e-9)


def section1(A, pin):
    fails, checked, gaps, retired = [], 0, [], []
    for label, rel, pat, key in REGISTRY:
        path = os.path.join(REPO, rel)
        if not os.path.exists(path):
            gaps.append('%s (missing file %s)' % (label, rel))
            continue
        txt = open(path).read()
        if rel.endswith('.tex'):
            # ⭐ 2026-09-29 (register §1.-696): a FULL-LINE LaTeX comment is not text. The re-pin notes the landings insert
            # between wrapped lines (S02_overview.tex:365-367) split 'preprocessor auxiliaries' and turned the RDP AUSPAC exo-count
            # claim into a permanent 'claim not found' gap. Only whole comment lines are dropped, so an inline \\% is untouched.
            txt = '\n'.join(l for l in txt.split('\n') if not re.match(r'^\s*%', l))
        m = re.search(pat, norm(txt))
        if not m:
            gaps.append('%s (claim not found -- reworded or removed?)' % label)
            continue
        if key not in A:
            gaps.append('%s (no authority for %s)' % (label, str(key)))
            continue
        # ⛔⛔⛔ DO NOT ADD A PROXIMITY-BASED [superseded] ESCAPE HERE. IT WAS TRIED AT M6 STEP
        # s_bar AND IT TURNED THIS CHECK INTO A GUARD THAT CHECKS NOTHING -- 23 of 23 registry
        # claims retired themselves and the run reported PASS.
        # ⭑ THE CAUSE IS NOT A BAD WINDOW SIZE, IT IS AN AMBIGUOUS CONVENTION: a claim that has
        # just been CORRECTED carries a note saying what the SUPERSEDED value was, and that note
        # necessarily sits next to the claim. So "a [superseded] token near a number" cannot
        # distinguish "this line is a historical record, leave it" from "this line was fixed, and
        # here is what it used to say" -- and the second is the more common case in this repo.
        # ⚠ Sections 2 and 3 get away with the same heuristic only because their candidates are
        # DECLARATIONS and REPORT TOKENS, which do not attract correction notes.
        # ⇒ Retiring a section-1 claim needs an EXPLICIT PER-CLAIM VERDICT (Check T's
        # auspac_claims_pin.txt is the pattern in this repo), not a proximity test.
        # ⭑ IMPLEMENTED 2026-08-31 per that note (the design the STAGE 8d deferral named): the
        # pin key is  S1|<label>|<quoted-text>  -- the QUOTED VALUE IS PART OF THE KEY, so a pin
        # retires exactly ONE vintage of one claim and self-expires the moment the document's
        # number changes. Only HISTORICAL (a dated record of its own pass) and SUPERSEDED (a live
        # doc deliberately quoting an old vintage, marked at the site) retire a stale claim, and
        # a retired claim is PRINTED, never silent.
        quoted, (live, _) = float(m.group(1)), A[key]
        checked += 1
        if VERBOSE:
            print('    %-34s quoted %-12s live %s' % (label, quoted, live))
        if not close(quoted, live):
            pkey = 'S1|%s|%s' % (label, m.group(1))
            if pin.get(pkey) in ('HISTORICAL', 'SUPERSEDED'):
                retired.append('  %-34s quoted %-12s vs live %-12s  pinned %s'
                               % (label, quoted, live, pin.get(pkey)))
                continue
            fails.append('  %-34s quoted %-12s vs live %-12s  [%s]'
                         % (label, quoted, live, rel))
    return fails, checked, gaps, retired


# ==================================================== SECTION 2: the declared defaults
# (option, owning source, regex for the LIVE assignment with ONE group, prose regex with ONE
#  group giving the DECLARED default, a normaliser)
DEFAULTS = [
    # ⚠ EVERY PROSE PATTERN IS ANCHORED ON ITS OWN OPTION NAME. An unanchored
    # r"DEFAULT '([a-z_]+)'" matched the FIRST such string in the file, which -- after this
    # guard's own motivating note was written into auspac_baseline.m's header -- was the note
    # QUOTING the bug ("a comment still reading `DEFAULT 'none'`"). A guard that reads its own
    # explanation as a declaration is the §1.-111 class in a new place: the read looks right.
    ('res_carry', 'parity/auspac_baseline.m',
     r"^res_carry = '([a-z_]+)';", r"`opts\.res_carry`[^\n]*DEFAULT '([a-z_]+)'"),
    ('res_window', 'parity/auspac_baseline.m',
     r'^res_window = (\d+);', r'`opts\.res_window`[^\n]*DEFAULT (\d+)'),
    ('res_decay', 'parity/auspac_baseline.m',
     r'^res_decay = ([0-9.]+);', r'`opts\.res_decay`[^\n]*DEFAULT ([0-9.]+)'),
    ('trend', 'parity/auspac_baseline.m',
     r"if ~isfield\(opts, 'trend'\), opts\.trend = (\w+);", r'`opts\.trend` \(DEFAULT (\w+) since'),
    ('eff_regime', 'parity/auspac_baseline.m',
     r"^\s{4}effreg = '(\w+)';", r"`opts\.eff_regime`[^\n]*DEFAULT '(\w+)'"),
    ('nsup_mode', 'parity/auspac_baseline.m',
     r"^\s{4}nsupmode = '(\w+)';", r"`opts\.nsup_mode`[^\n]*DEFAULT '(\w+)'"),
    ('qm_trend_mode', 'parity/auspac_baseline.m',
     r"^\s{4}qmmode = '(\w+)';", r"`opts\.qm_trend_mode`[^\n]*DEFAULT '(\w+)'"),
    ('wdr_dedrift_mode', 'parity/auspac_baseline.m',
     r"^\s{4}wdrded = '(\w+)';", r"`opts\.wdr_dedrift_mode`[^\n]*DEFAULT '(\w+)'"),
    ('iad_dedrift_mode', 'parity/auspac_baseline.m',
     r"^\s{4}iadded = '(\w+)';", r"`opts\.iad_dedrift_mode`[^\n]*DEFAULT '(\w+)'"),
    ('qnm_dedrift_mode', 'parity/auspac_baseline.m',
     r"^\s{4}qnmded = '(\w+)';", r"`opts\.qnm_dedrift_mode`[^\n]*DEFAULT '(\w+)'"),
    ('rest_growth', 'parity/auspac_baseline.m',
     r"^\s{4}restg = '(\w+)';", r"DEFAULT '(\w+)': flipped with wdr_window"),
    # ROW DH2b (register 1.-671, R132): the scenario belief convention, owned by the one copy of the conditioning loop.
    ('beliefs', 'scenario/condition_path.m',
     r"^beliefs = '(\w+)';", r"`opts\.beliefs`[^\n]*DEFAULT '(\w+)'"),
]

# Prose ANYWHERE under auspac/ that states a default for one of the options above is a
# CANDIDATE. Deliberately over-inclusive: a [superseded] marker is what retires one, and that
# is adjudicated in the pin, not guessed here.
CANDIDATE = re.compile(
    r'(?i)(?:^|[^`\w])(res_carry|res_window|res_decay|opts\.trend|eff_regime|rest_growth|nsup_mode|qm_trend_mode|wdr_dedrift_mode|iad_dedrift_mode|qnm_dedrift_mode|opts\.beliefs)\b'
    r'[^\n]{0,80}?\bdefaults?\b[^\n]{0,40}?'
    r"(?:'([a-z_]+)'|\b(\d+(?:\.\d+)?)\b|\b(true|false)\b)")


def live_defaults():
    out, miss = {}, []
    for opt, rel, assign, _ in DEFAULTS:
        t = rd(rel)
        if t is None:
            miss.append(rel)
            continue
        m = re.search(assign, t, re.M)
        if m:
            out[opt] = m.group(1)
        else:
            miss.append('%s: assignment for %s not found' % (rel, opt))
    return out, miss


def load_pin():
    pin = {}
    if not os.path.exists(PIN):
        return pin
    for ln in open(PIN):
        ln = ln.split('#')[0].strip()
        if not ln:
            continue
        parts = ln.split(None, 1)
        if len(parts) == 2:
            pin[parts[1].strip()] = parts[0]
    return pin


def section2(live):
    """Declared defaults in prose vs the live assignment."""
    fails, checked, cands = [], 0, []

    # -- 2a. the OWNING file's own declaration, which must be right unconditionally
    for opt, rel, _, prose in DEFAULTS:
        t = rd(rel)
        if t is None:
            continue
        m = re.search(prose, t)
        if not m:
            cands.append('%s: %s has no current DEFAULT declaration' % (rel, opt))
            continue
        checked += 1
        decl, act = m.group(1).lower(), str(live.get(opt, '?')).lower()
        if VERBOSE:
            print('    %-12s declared %-8s live %s' % (opt, decl, act))
        if decl != act:
            fails.append('  %-12s declared %-10s vs live %-10s  [%s]' % (opt, decl, act, rel))

    # -- 2b. the RATCHET over every other default claim under auspac/
    pin = load_pin()
    unadjudicated = []
    for dirpath, _, names in os.walk(AUSPAC):
        for n in sorted(names):
            if not (n.endswith('.m') or n.endswith('.mod') or n.endswith('.md')):
                continue
            p = os.path.join(dirpath, n)
            rel = os.path.relpath(p, REPO)
            try:
                lines = open(p, errors='replace').read().splitlines()
            except OSError:
                continue
            for i, ln in enumerate(lines, 1):
                m = CANDIDATE.search(ln)
                if not m:
                    continue
                opt = m.group(1).replace('opts.', '')
                val = (m.group(2) or m.group(3) or m.group(4) or '').lower()
                if not val:
                    continue
                # a [superseded] marker on the line or the two above retires the claim
                ctx = ' '.join(lines[max(0, i - 3):i])
                if '[superseded]' in ctx.lower():
                    continue
                act = str(live.get(opt, '')).lower()
                if val == act:
                    continue
                key = '%s|%s|%s|%s' % (rel, i, opt, val)
                loose = '%s|%s|%s' % (rel, opt, val)
                cands.append(key)
                if pin.get(key) in ('SUPERSEDED', 'SCOPED', 'HISTORICAL') or \
                   pin.get(loose) in ('SUPERSEDED', 'SCOPED', 'HISTORICAL'):
                    continue
                unadjudicated.append('  %-58s %s declared %-8s vs live %s'
                                     % ('%s:%d' % (rel, i), opt, val, act or '(unknown)'))
    return fails, checked, cands, unadjudicated


# =========================================== SECTION 3: intra-report consistency
# (label, report, claim regex, wall-verdict regex, expected verdict when the claim holds)
#
# HOW TO READ AN ENTRY. `claim` is the prose that asserts something; `wall` captures the
# verdict of the wall that decides it; `expect` is the verdict the prose IMPLIES. If the prose
# is present and the wall disagrees with `expect`, the report contradicts itself.
#
# ⚠ The prose is DERIVED at the generator for all three known cases, so these entries are
# expected to find no claim at all -- and that is reported as a gap, loudly, not as silence.
# They stay in the registry because a future edit could retype them, which is the whole point
# of a ratchet.
CONSISTENCY = [
    ('parity-1 prices sign-vs-phase', 'parity/monetary_irf_report.txt',
     r'prices miss (sign)\b', r'WALL P8[^\n]*: (true|false)', 'false',
     'the summary says prices miss SIGN; WALL P8 is the sign verdict'),
    ('parity-1 phase on investment legs', 'parity/monetary_irf_report.txt',
     r'(?i)PHASE exact(?:ly)? on (both investment legs)', r'WALL P5q[^\n]*: (true|false)', 'true',
     'the summary claims phase is exact on business investment; WALL P5q decides it'),
    ('parity-1 phase on dwelling', 'parity/monetary_irf_report.txt',
     r'(?i)PHASE exact(?:ly)? on (both investment legs)', r'WALL P7q[^\n]*: (true|false)', 'true',
     'the same claim, for dwelling; WALL P7q decides it'),
    ('parity-1 term-structure absence', 'parity/monetary_irf_report.txt',
     r'(THERE IS STILL NO TERM STRUCTURE IN THE AUSPAC)',
     r'WALL P13[^\n]*: (true|false)', 'false',
     'the §1.-97 fossil; WALL P13 reads whether the long rate responds at all'),
]


def section3():
    fails, checked, gaps = [], 0, []
    for label, rel, claim, wallpat, expect, why in CONSISTENCY:
        t = rd(rel)
        if t is None:
            gaps.append('%s (report absent: %s)' % (label, rel))
            continue
        cm = re.search(claim, t)
        # ⚠ A [superseded] MARKER RETIRES THE CLAIM, AND IT IS NOT ALWAYS ON THE SAME LINE.
        # Section 3's first run fired on the §1.-97 fossil, which monetary_irf.m QUOTES in
        # order to correct it -- with the marker on the FOLLOWING line, because the quote is
        # reflowed prose. A same-line lookahead called that a live contradiction. The window is
        # the claim's own line plus the two after it, matching section 2's convention.
        if cm is not None:
            upto = t[:cm.start()].count('\n')
            lines = t.splitlines()
            ctx = ' '.join(lines[upto:upto + 3])
            if '[superseded]' in ctx.lower():
                gaps.append('%s (claim present but marked [superseded] at the site)' % label)
                continue
        wm = re.search(wallpat, t)
        if wm is None:
            gaps.append('%s (wall verdict not found -- wall renamed?)' % label)
            continue
        if cm is None:
            gaps.append('%s (claim absent -- DERIVED at the generator, as intended)' % label)
            continue
        checked += 1
        verdict = wm.group(1)
        if VERBOSE:
            print('    %-34s claim present, wall %s, expected %s' % (label, verdict, expect))
        if verdict != expect:
            fails.append('  %-34s prose asserts %-28s but the wall reads %s\n      %s'
                         % (label, '"%s"' % cm.group(1), verdict, why))
    return fails, checked, gaps


# =============================================== SECTION 4: convention pinning
CONVENTIONS = ['none', 'targets', 'hosts_real', 'hosts', 'all']


def section4():
    """A config LABELLED with a convention must PIN it. Ratcheted in auspac_irf_pin.txt."""
    pin = load_pin()
    fails, checked, cands = [], 0, []
    for dirpath, _, names in os.walk(AUSPAC):
        for n in sorted(names):
            if not n.endswith('.m'):
                continue
            path = os.path.join(dirpath, n)
            rel = os.path.relpath(path, REPO)
            if rel.endswith('auspac_baseline.m'):
                continue
            txt = open(path, errors='replace').read()
            if 'auspac_baseline(' not in txt:
                continue
            # (a) NAMED configs:  NONE = struct(...)   /  HOSTS = struct(...)
            # (b) LABELLED cells: 'none', struct(...)
            found = []
            for m in re.finditer(r'^\s*([A-Za-z_]\w*)\s*=\s*struct\(([^;]*?)\)\s*;', txt, re.M):
                found.append((m.group(1).lower(), m.group(2), m.start()))
            for m in re.finditer(r"'(%s)'\s*,\s*struct\(([^;)]*(?:\([^)]*\))?[^;)]*)\)"
                                 % '|'.join(CONVENTIONS), txt):
                found.append((m.group(1).lower(), m.group(2), m.start()))
            for label, body, pos in found:
                conv = next((c for c in CONVENTIONS if c == label or label.endswith('_' + c)
                             or label == c.replace('_', '')), None)
                if conv is None:
                    continue
                if not re.search(r'auspac_baseline\(', txt):
                    continue
                checked += 1      # count EVERY labelled config, so the run reports COVERAGE
                if "res_carry" in body:
                    continue          # pinned -- correct
                line = txt[:pos].count('\n') + 1
                key = '%s|%s|%s' % (rel, conv, 'unpinned')
                cands.append(key)
                if pin.get(key) in ('HISTORICAL', 'SCOPED', 'SUPERSEDED'):
                    continue
                fails.append('  %-52s config labelled %-6s does not pin res_carry'
                             % ('%s:%d' % (rel, line), "'%s'" % conv))
    return fails, checked, cands


def main():
    print('[auspac-irf] Check U -- AUSPAC exhibit numbers and declared defaults\n')
    A, amiss = authority()
    if amiss:
        print('  FATAL: authoritative report(s) absent -- run the battery first:')
        for m in amiss:
            print('    - %s' % m)
        return 1
    print('  authority: %d quantities read from AUSPAC\'s own generated reports' % len(A))

    f1, c1, gaps, retired = section1(A, load_pin())
    print('\n  S1 EXHIBIT NUMBERS: %d registry claim(s) checked' % c1)
    if gaps:
        print('    NOTE %d registry entr(ies) found no claim to check (registry drift, or the'
              % len(gaps))
        print('    doc was reworded -- an unguarded claim is meant to be VISIBLE here):')
        for g in gaps:
            print('      - %s' % g)
    if retired:
        print('    NOTE %d stale claim(s) RETIRED by explicit per-vintage pin (printed, never'
              % len(retired))
        print('    silent; the pin self-expires if the document\'s number changes):')
        print('\n'.join(retired))
    if f1:
        print('\n  S1 STALE:')
        print('\n'.join(f1))

    live, lmiss = live_defaults()
    f2, c2, cands, unadj = section2(live)
    print('\n  S2 DECLARED DEFAULTS: %d owning declaration(s) checked, %d candidate claim(s) swept'
          % (c2, len(cands)))
    if lmiss:
        print('    NOTE could not resolve: %s' % '; '.join(lmiss))
    if f2:
        print('\n  S2 OWNING FILE DECLARES A DEFAULT IT DOES NOT USE:')
        print('\n'.join(f2))
    if unadj:
        print('\n  S2 UNADJUDICATED DEFAULT CLAIM(S) -- mark [superseded] at the site, correct it,')
        print('  or add a verdict to auspac/aux/auspac_irf_pin.txt:')
        print('\n'.join(unadj))

    f4, c4, cands4 = section4()
    print('\n  S4 CONVENTION PINNING: %d labelled config(s) inspected' % c4)
    if f4:
        print('\n  S4 A CONFIG NAMES A CONVENTION IT DOES NOT PIN (it will inherit the default,')
        print('  and the default has moved before -- §1.-118 retired thirteen controls this way):')
        print('\n'.join(f4))

    f3, c3, gaps3 = section3()
    print('\n  S3 INTRA-REPORT CONSISTENCY: %d claim(s) checked against their own walls' % c3)
    if gaps3:
        print('    NOTE %d registry entr(ies) found no claim (DERIVED at the generator, or the'
              % len(gaps3))
        print('    report was reworded). Printed, never silent:')
        for g in gaps3:
            print('      - %s' % g)
    if f3:
        print('\n  S3 A REPORT CONTRADICTS ITS OWN WALLS:')
        print('\n'.join(f3))

    if f1 or f2 or unadj or f3 or f4:
        print('\n[auspac-irf] Check U FAIL.')
        print('  The generated reports are authoritative. Re-run AUSPAC battery, then correct')
        print('  the claim -- or, if you are deliberately quoting a superseded vintage, mark it')
        print('  [superseded] at the site rather than leaving it in live prose.')
        return 1
    print('\n[auspac-irf] Check U PASS.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
