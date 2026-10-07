#!/usr/bin/env python3
"""miss_split.py -- ROW 5.3: split §1.-351's class-table misses into PRODUCTION TICKETS and
AUSPAC STAGES, per SYNTHESIS §7.6(3).

WHY IT EXISTS. §7.6(3) asks every miss to be split into INHERITED (production's -> a ticket) and
OWN (-> a auspac stage). §1.-351 already computed that split from the band and production's own
verdict; this script CONSUMES it and never re-derives it, because an earlier version of that
column over-counted INHERITED by 7 for want of a side test.

⭐⭐ THE MAPPING RULE, AND WHY IT IS MECHANICAL. Assigning an inherited miss to a numbered
production ticket is an ATTRIBUTION, and most P-entries in the audit's §4 table are
SHOCK-SPECIFIC (P6 is the fiscal shock's CPI, P14 the FX shock's CPI, P7 the world-demand output
gap). A leg-only match would attach a plausible ticket to almost anything. So the rule is applied
over the P-table's own TEXT and is reproducible:

    EXACT     the P-entry names BOTH this shock and this leg's object  -> file the ticket
    CANDIDATE names the OBJECT but not the shock                       -> ticket candidate
    UNMAPPED  names neither                                            -> NO ticket is invented

⛔ Only EXACT may be filed. UNMAPPED is a RESULT -- it measures how much of §4's P-table is
missing -- not a failure to try harder.
"""
import os, re, sys, collections

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
TBL  = os.path.join(REPO, 'auspac', 'probes', 'class_table_report.txt')
SYN  = os.path.join(REPO, 'research', 'model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02', 'SYNTHESIS_AND_WORKFLOW.md')
OUT  = os.path.join(HERE, 'miss_split_report.txt')

# What each shock IS, in the words §4's P-table uses. Keys are the shock ids; values are the
# phrases a P-entry would use to name that shock. NEVER a guess about mechanism -- only naming.
SHOCK_WORDS = {
    'eps_i':        ['policy', 'monetary', '100 bp', '100bp', 'tightening'],
    'eps_g':        ['fiscal', 'government', 'govt', 'G +1', '1 %-of-GDP', '1%-of-GDP'],
    'eps_s':        ['FX', 'exchange rate', 'exchange-rate', 'appreciation'],
    'eps_tot_perm': ['commodity', 'terms of trade', 'terms-of-trade', 'ToT'],
    'eps_wdr':      ['world demand', 'world-demand'],
    'eps_c':        ['consumption shock'],
    'eps_pibar_au': ['inflation target'],
    'eps_ustar':    ['NAIRU'],
    'eps_pop_bar':  ['population'],
}
# What each certified leg IS, in those same words.
LEG_WORDS = {
    'gdp_pct':                ['GDP', 'output gap', 'yhat'],
    'consumption_pct':        ['consumption'],
    'business_investment_pct':['investment', 'ln_IB', 'uc_k', 'WACC'],
    'dwelling_investment_pct':['dwelling', 'housing', 'IH'],
    'exports_pct':            ['export'],
    'imports_pct':            ['import'],
    'cpi_inflation_yy_pp':    ['CPI', 'inflation'],
    'policy_rate_ann_pp':     ['policy rate', 'Taylor', 'i_au'],
    'real_exchange_rate_pct': ['exchange rate', 'RER', 's_gap'],
    'unemployment_rate_pp':   ['unemployment'],
    'unemployment_gap_pp':    ['unemployment'],
    'i10y_ann_pp':            ['10y', 'long rate', 'term premium'],
}


def parse_cells():
    """Read §1.-351's own CAUSE lines. CONSUMED, never recomputed (P2)."""
    shock = leg = None
    rows = []
    for l in open(TBL, encoding='utf-8'):
        m = re.match(r'^-- (\S+)(?:\s+([AB]))? \(', l)
        if m:
            shock = m.group(1) + (m.group(2) or '')
        # ⛔ CORRECTED before landing. The band pattern was [-+0-9.]+\.\.[-+0-9.]+, which cannot
        # match a ONE-SIDED band (class_bands.txt leaves lo or hi = NA where the reference models
        # disagree on sign, printed e.g. "0.24..NaN"). Those rows failed to update the leg label,
        # so their CAUSE lines were charged to the PREVIOUS leg -- which manufactured two phantom
        # "mixed-class" objects. \S+\.\.\S+ matches any band, one-sided included.
        ml = re.match(r'^  (\S+)\s+(?:\(no band\)|\S+\.\.\S+)\s', l)
        if ml:
            leg = ml.group(1)
        mc = re.match(r'^      CAUSE\[(R0|PF|HY)\]: (?:⛔ )?(INHERITED|OPPOSED|AUSPAC-OWN)', l)
        if mc:
            rows.append((shock, leg, mc.group(1), mc.group(2)))
    return rows


def parse_ptable():
    """The audit §4 P-table entries, id -> its own text."""
    P = {}
    for l in open(SYN, encoding='utf-8'):
        m = re.match(r'^\|\s*\*\*(P\d+)\*\*\s*\|(.*)$', l)
        if m:
            P[m.group(1)] = m.group(2)
    return P


def classify(shock, leg, P):
    """EXACT / CANDIDATE / UNMAPPED, over the P-table's own words."""
    sw = SHOCK_WORDS.get(shock, [])
    lw = LEG_WORDS.get(leg, [])
    exact, cand = [], []
    for pid, txt in P.items():
        t = txt.lower()
        hs = any(w.lower() in t for w in sw)
        hl = any(w.lower() in t for w in lw)
        if hs and hl:
            exact.append(pid)
        elif hl:
            cand.append(pid)
    if exact:
        return 'EXACT', exact
    if cand:
        return 'CANDIDATE', cand
    return 'UNMAPPED', []


def main():
    out = []
    def p(s=''):
        out.append(s); print(s)

    rows = parse_cells()
    P = parse_ptable()
    # ⛔ CORRECTED before landing. Keying on (shock, leg) ALONE silently collapsed an object whose
    # class DIFFERS BY REGIME onto whichever class was seen first -- e.g. eps_s/unemployment_rate_pp
    # is INHERITED under R0/HY and OPPOSED under PF, and the first version dropped the OPPOSED cell
    # entirely (25 objects instead of 28, and a 'R0/PF/HY/PF' regimes column that showed the bug).
    # The key is (shock, leg, CLASS), and mixed-class objects are reported as such: they matter,
    # because "inherited in one regime, AUSPAC-own in another" is not a filing category §7.6(3) has.
    objs = collections.OrderedDict()
    for sh, lg, rg, cls in rows:
        objs.setdefault((sh, lg, cls), {'cls': cls, 'regimes': []})['regimes'].append(rg)
    seen_cls = collections.defaultdict(set)
    for (sh, lg, cls) in objs:
        seen_cls[(sh, lg)].add(cls)
    MIXED = {k: sorted(v) for k, v in seen_cls.items() if len(v) > 1}

    p('AUSPAC MISS SPLIT -- ROW 5.3 (§7.6(3)): production tickets vs auspac stages')
    p('=' * 78)
    p('')
    p('  INPUT: §1.-351\'s class table (%s), CONSUMED not re-derived (P2) --' % os.path.basename(TBL))
    p('  its INHERITED/OPPOSED/AUSPAC-OWN column is computed there from the band and production\'s')
    p('  own verdict; an earlier version of it over-counted INHERITED by 7 for want of a side test.')
    p('  P-TABLE: audit §4, %d entries parsed.' % len(P))
    p('')
    p('  ⭐⭐ MAPPING RULE (mechanical, over the P-entry\'s OWN text):')
    p('     EXACT     names BOTH this shock and this leg\'s object -> FILE the ticket')
    p('     CANDIDATE names the OBJECT but not the shock           -> ticket CANDIDATE')
    p('     UNMAPPED  names neither                                -> NO ticket invented')
    p('')
    n_cell = len(rows)
    byc = collections.Counter(v['cls'] for v in objs.values())
    p('  %d cells -> %d distinct (shock, leg) objects: %s' % (
        n_cell, len(objs), ', '.join('%s %d' % (k, byc[k]) for k in ('INHERITED', 'OPPOSED', 'AUSPAC-OWN'))))
    p('')

    tally = collections.Counter()
    p('-' * 78)
    p('INHERITED -> PRODUCTION TICKETS (§7.6(3): production\'s miss, not a auspac stage)')
    p('%-14s %-26s %-7s %-10s %s' % ('shock', 'leg', 'regimes', 'mapping', 'ticket(s)'))
    for (sh, lg, _c), v in objs.items():
        if v['cls'] != 'INHERITED':
            continue
        kind, pids = classify(sh, lg, P)
        tally[kind] += 1
        mx = '  ⚠ MIXED' if (sh, lg) in MIXED else ''
        p('%-14s %-26s %-7s %-10s %s%s' % (sh, lg, '/'.join(v['regimes']), kind,
                                         ', '.join(pids) if pids else '(none in the P-table)', mx))
    p('')
    p('  ⇒ EXACT %d (file) · CANDIDATE %d (adjudication owed) · UNMAPPED %d (NO ticket exists)'
      % (tally['EXACT'], tally['CANDIDATE'], tally['UNMAPPED']))
    p('  ⚠ UNMAPPED is a MEASUREMENT of how much of §4\'s P-table is missing, not a failure to')
    p('    try harder. No ticket is invented for one.')
    p('')

    for cls, title in (('OPPOSED', 'OPPOSED -> AUSPAC STAGES (production missed the OTHER side/sign: auspac-own, NEVER a ticket)'),
                       ('AUSPAC-OWN', 'AUSPAC-OWN -> AUSPAC STAGES (production INSIDE the band)')):
        p('-' * 78)
        p(title)
        p('%-14s %-26s %s' % ('shock', 'leg', 'regimes'))
        for (sh, lg, _c), v in objs.items():
            if v['cls'] == cls:
                mx = '   ⚠ MIXED-CLASS: also %s in another regime' % (
                     ', '.join(x for x in MIXED.get((sh, lg), []) if x != cls)) if (sh, lg) in MIXED else ''
                p('%-14s %-26s %s%s' % (sh, lg, '/'.join(v['regimes']), mx))
        p('')

    if MIXED:
        p('-' * 78)
        p('⚠ MIXED-CLASS OBJECTS (%d) -- the SAME (shock, leg) is one class in one regime and another' % len(MIXED))
        p('  in another. §7.6(3) has no filing category for these: an object cannot be BOTH production\'s')
        p('  and AUSPAC\'s. Each needs adjudicating per regime, and NONE is auto-filed by this row.')
        for (sh, lg), cs in MIXED.items():
            p('    %-14s %-26s %s' % (sh, lg, ' + '.join(cs)))
        p('')
    p('=' * 78)
    p('MISS SPLIT (ROW 5.3): %d objects -- %d inherited (EXACT %d / CANDIDATE %d / UNMAPPED %d), '
      '%d opposed + %d auspac-own -> auspac stages'
      % (len(objs), byc['INHERITED'], tally['EXACT'], tally['CANDIDATE'], tally['UNMAPPED'],
         byc['OPPOSED'], byc['AUSPAC-OWN']) + ' ; MIXED-CLASS %d (unfilable as-is)' % len(MIXED))
    with open(OUT, 'w', encoding='utf-8') as f:
        f.write('\n'.join(out) + '\n')
    return 0


if __name__ == '__main__':
    sys.exit(main())
