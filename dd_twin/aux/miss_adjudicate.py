#!/usr/bin/env python3
"""miss_adjudicate.py -- ROW 5.3b: adjudicate the mappings ROW 5.3 left OWED.

WHY IT EXISTS. §1.-352 (row 5.3) split 64 class-table cells into 28 (shock, leg) objects and mapped
the 12 INHERITED ones onto the audit §4 P-table by a MECHANICAL NAMING rule: EXACT (the entry names
both the shock and the leg's object) -> file; CANDIDATE (object only) -> owed; UNMAPPED (neither) ->
no ticket invented. Only the 3 EXACT ones were filed. **7 CANDIDATE + 2 UNMAPPED + 1 mixed-class
object were left owed**, and NEXT_SESSION_PROMPT_CLOSE_THE_AUDIT.md §3 Tier A requires each of them
adjudicated to a production ticket or to `NO TICKET EXISTS` with the search written down.

WHAT THIS ADDS: THE DIRECTION TEST. A naming match is not an attribution. A P-entry earns an object
only if the mechanism it names could produce THIS object's miss IN THE DIRECTION MEASURED. So each
P-entry carries a DECLARED EFFECT -- {leg class -> TOO-SMALL | TOO-LARGE}, plus a shock lock where
the entry is shock-specific -- and every declaration is printed WITH THE P-ENTRY'S OWN WORDS beside
it, because a constant typed into an instrument is a claim (trap §6.1).

  ⭐ TWO ENTRIES DECLARE NO EFFECT AT ALL AND SO CAN NEVER OWN A BAND MISS:
     P12 is DOC-ONLY   -- its defect is that COMMENTS assert liveness the code does not have. A
                          comment cannot move an IRF; its consequence is a PORTING hazard.
     P13 is UNDECLARED -- "its unit class is OPEN and its two readers disagree", i.e. the entry
                          itself says the sign/size is not known, so it cannot direction-test.

  DIRECTION MEASURED, never typed: production's certified value and the band both come from
  §1.-351's class_table_report.txt. TOO-LARGE / TOO-SMALL is |prod| vs |the band edge it is outside|,
  which is the comparison a magnitude miss actually makes; SIGN-DIFFERS is flagged beside it and does
  not change the magnitude verdict (P6's own text describes exactly that case -- an "inflation-
  neutral" response that undershoots through zero).

CONTROLS, each asserted so a failure is an exit code and not a paragraph (trap §6.2):
  C1  the direction test must REJECT at least one candidate the naming rule accepted -- a test that
      accepts everything discriminates nothing (§1.-351's lesson).
  C2  all 3 EXACT objects ALREADY FILED at §1.-352 must SURVIVE it. If one did not, this row would
      be overturning §1.-352 rather than extending it, and that has to be visible.
  C3  counterfactual, printed: how many objects would flip NO-TICKET -> FILED if P12 were treated as
      behavioural. If that is 0 the DOC-ONLY exclusion is decorative; it is load-bearing only if the
      report would actually differ.
  C4  for each UNMAPPED object, search the P-table with an INDEPENDENT word set -- the MODEL's own
      names for the object, not miss_split's leg words -- and assert 0 hits.
      ⛔ THE FIRST VERSION OF C4 WAS A TAUTOLOGY AND THE VERIFIER CAUGHT IT: it re-ran exactly the
      predicate that DEFINES `UNMAPPED`, so its result was 0 by construction and `fails.append` was
      unreachable. A control that cannot fail proves nothing. C4 now carries a POSITIVE ARM: the
      same independent search over a leg that IS mapped must return > 0, so the search is SEEN to
      fire before its 0 is believed.

USAGE:  python3 dd_twin/aux/miss_adjudicate.py     # writes miss_adjudicate_report.txt
EXIT:   0 all controls hold, 1 any control fails.
"""
import os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import miss_split as MS                      # ONE source of truth for the P-table and the leg words

TBL = MS.TBL
OUT = os.path.join(HERE, 'miss_adjudicate_report.txt')

# ---------------------------------------------------------------------------------------------
# Each P-entry's DECLARED EFFECT. `eff` maps a LEG CLASS to the direction the entry's own named
# mechanism pushes that leg RELATIVE TO THE CLASS. `shock` locks a shock-specific entry. `quote` is
# the entry's own words that license the declaration -- printed, so the claim is auditable.
# ---------------------------------------------------------------------------------------------
P_MECH = {
    'P1':  dict(eff={'policy_rate': 'TOO-SMALL', 'inflation': 'TOO-LARGE'}, shock=None,
                quote='long-run policy response to inflation 0.21 ... the cost-push policy response '
                      'being 14-28x weaker than ECB\'s  => the RULE under-responds, so the rate '
                      'moves TOO LITTLE and what it fails to stabilise (inflation) moves TOO MUCH'),
    'P2':  dict(eff={'i10y': 'TOO-SMALL'}, shock=None,
                quote='the long rate has no domestic cyclical channel (beta1_tp = chi_i10y_u = '
                      'chi_i10y_pv = 0) => the 10y under-responds to domestic conditions'),
    'P3':  dict(eff={'investment': 'TOO-LARGE'}, shock=None,
                quote='10y -> WACC -> uc_k is 5.6x ECB ... investment per +1 pp of 10y is -3.37 vs '
                      'FR-BDF -0.47/-0.86 => investment responds TOO MUCH to a rate move'),
    'P4':  dict(eff={'inflation': 'TOO-SMALL'}, shock=None,
                quote='gamma_w = 0 -- no CPI-indexation term in the wage Phillips curve => the '
                      'wage-price loop is WEAKER, so inflation moves TOO LITTLE'),
    'P5':  dict(eff={'dwelling': 'TOO-SMALL'}, shock=None,
                quote='dwelling investment is 2.7-3.1x TOO SMALL vs FR-BDF ... ph_eq entirely inert'
                      '  [⛔ NO gdp KEY: "IH/GDP 1.42 vs 3.85-4.41" is a COMPOSITION ratio, not a '
                      'claim about the GDP response, so declaring one would be unlicensed]'),
    'P6':  dict(eff={'inflation': 'TOO-SMALL'}, shock='eps_g',
                quote='a 1 %-of-GDP fiscal expansion is inflation-neutral (CPI -0.007 %/q) where '
                      'FR-BDF gets +0.19...+0.45 pp => fiscal inflation is TOO SMALL'),
    'P7':  dict(eff={'gdp': 'TOO-SMALL', 'inflation': 'TOO-SMALL'}, shock='eps_wdr',
                quote='a permanent world-demand boom opens NO output gap (kappa_xq routes it into '
                      'market potential ~1:1); deflator +0.0005 %/q vs ECB-BASE +0.035'),
    'P11': dict(eff={'exports': 'TOO-SMALL'}, shock=None,
                quote='more than half of exports respond to NOTHING cyclical (w_x_res = 0.516 '
                      'capacity-tied, b_xres = 0, psi_qm = 0); export elasticity to world demand '
                      '2.4x BELOW ECB-BASE => exports move TOO LITTLE'),
    'P12': dict(eff={}, shock=None, kind='DOC-ONLY',
                quote='"Comments that assert liveness the code does not have" -- the defect is in '
                      'the COMMENT, not the equation; a comment cannot move an IRF, so P12 can '
                      'never own an OUTSIDE verdict. Its consequence is a PORTING hazard'),
    'P13': dict(eff={}, shock=None, kind='UNDECLARED',
                quote='"tau_GST_gap\'s unit class is OPEN and its two readers disagree" -- the '
                      'entry itself says the size is unknown, so it cannot be direction-tested'),
    'P14': dict(eff={'inflation': 'TOO-LARGE'}, shock='eps_s',
                quote='the FX shock\'s CPI impact is 2.9x the class deep edge (-2.33 pp ann.) => FX '
                      'pass-through to CPI is TOO LARGE'),
}
# Legs -> the effect class a P-entry would speak about.
# ⭐ C4's INDEPENDENT word set. Deliberately NOT miss_split's LEG_WORDS -- these are the names the
# MODEL and the audit's prose use for the object, so a hit here is evidence miss_split's narrower
# search MISSED an entry. `_POS` is the positive arm: a leg that IS mapped, whose search must fire.
IND_WORDS = {
    'imports_pct':          ['import', 'q_m', 'ln_M', 'm_gap', 'eta_m', 'psi_m', 'absorption',
                             'penetration'],
    'unemployment_rate_pp': ['unemploy', 'labour', 'labor', 'employment', 'nairu', 'u_gap',
                             'ustar', 'participation', 'okun'],
}
IND_POS = ('exports_pct', ['export', 'w_x_res', 'b_xres', 'psi_qm', 'x_gap'])

LEG_CLASS = {
    'gdp_pct': 'gdp', 'consumption_pct': 'consumption', 'business_investment_pct': 'investment',
    'dwelling_investment_pct': 'dwelling', 'exports_pct': 'exports', 'imports_pct': 'imports',
    'cpi_inflation_yy_pp': 'inflation', 'policy_rate_ann_pp': 'policy_rate',
    'real_exchange_rate_pct': 'fx', 'unemployment_rate_pp': 'unemployment',
    'unemployment_gap_pp': 'unemployment', 'i10y_ann_pp': 'i10y',
}


def parse_table():
    """band + production's certified value per (shock, leg), from §1.-351's report. CONSUMED."""
    shock = leg = None
    band, prod, cls = {}, {}, {}
    for l in open(TBL, encoding='utf-8'):
        m = re.match(r'^-- (\S+)(?:\s+([AB]))? \(', l)
        if m:
            shock = m.group(1) + (m.group(2) or '')
        ml = re.match(r'^  (\S+)\s+(\(no band\)|\S+\.\.\S+)\s', l)      # one-sided bands included
        if ml:
            leg = ml.group(1)
            b = ml.group(2)
            if b != '(no band)':
                lo, hi = b.split('..')
                band[(shock, leg)] = (lo, hi)
        mc = re.match(r'^      CAUSE\[(R0|PF|HY)\]: (?:⛔ )?(INHERITED|OPPOSED|TWIN-OWN)', l)
        if mc:
            cls.setdefault((shock, leg), set()).add(mc.group(2))
            mp = re.search(r'\(([-+][0-9.]+) @Q\d+;', l)
            if mp:
                prod[(shock, leg)] = float(mp.group(1))
    return band, prod, cls


def direction(prod, lo, hi):
    """TOO-LARGE / TOO-SMALL against the band EDGE production is outside, + a SIGN-DIFFERS flag."""
    f = lambda s: None if s in ('NA', 'NaN') else float(s)
    lo, hi = f(lo), f(hi)
    edge = hi if (hi is not None and prod > hi) else (lo if (lo is not None and prod < lo) else None)
    if edge is None:
        return None, False
    return ('TOO-LARGE' if abs(prod) > abs(edge) else 'TOO-SMALL'), (prod * edge < 0)


def survives(pid, shock, leg, meas, waive_doc=()):
    """Does P-entry `pid` earn this object? naming already true; this is the DIRECTION test."""
    M = P_MECH.get(pid)
    if M is None:
        return False, 'no declared mechanism'
    if M.get('kind') and pid not in waive_doc:
        return False, '%s -- cannot own a band miss' % M['kind']
    if M.get('shock') and M['shock'] != shock:
        return False, 'shock-locked to %s, this object is %s' % (M['shock'], shock)
    cl = LEG_CLASS.get(leg)
    if cl not in M['eff']:
        if M.get('kind'):
            return True, 'direction test WAIVED (counterfactual)'
        return False, 'declares no effect on the %s leg class' % cl
    if M['eff'][cl] != meas:
        return False, 'declares %s on %s, measured %s' % (M['eff'][cl], cl, meas)
    return True, 'declares %s on %s, measured %s' % (M['eff'][cl], cl, meas)


def main():
    band, prod, cls = parse_table()
    P = MS.parse_ptable()
    out, fails = [], []
    p = out.append
    p('dd-twin MISS ADJUDICATION -- ROW 5.3b: the 7 CANDIDATE + 2 UNMAPPED mappings ROW 5.3 left owed')
    p('=' * 94)
    p('')
    p('  INPUT: dd_twin/probes/class_table_report.txt (§1.-351) and the audit §4 P-table, both')
    p('  CONSUMED. The naming classification is miss_split.py\'s, imported, not re-implemented.')
    p('  THE TEST THIS ROW ADDS: a naming match is not an attribution. A P-entry earns an object')
    p('  only if the mechanism IT NAMES pushes THIS leg in the direction MEASURED.')
    p('')
    p('  DECLARED EFFECTS (each a typed claim, so each prints the entry\'s own words):')
    for pid in sorted(P_MECH, key=lambda s: int(s[1:])):
        M = P_MECH[pid]
        eff = M.get('kind') or ', '.join('%s %s' % (k, v) for k, v in sorted(M['eff'].items()))
        lock = (' [shock-locked: %s]' % M['shock']) if M.get('shock') else ''
        p('    %-4s %s%s' % (pid, eff, lock))
        p('         "%s"' % M['quote'])
    p('')

    objs = [k for k, v in sorted(cls.items()) if 'INHERITED' in v]
    p('-' * 94)
    p('THE 12 INHERITED OBJECTS -- naming class, measured direction, and the direction test')
    p('-' * 94)
    p('%-13s %-25s %-9s %-12s %-11s %s' % ('shock', 'leg', 'naming', 'band', 'prod', 'direction'))
    rows = []
    for (sh, lg) in objs:
        if (sh, lg) not in band:
            continue
        lo, hi = band[(sh, lg)]
        pv = prod[(sh, lg)]
        meas, sgn = direction(pv, lo, hi)
        nm, pids = MS.classify(sh, lg, P)
        rows.append((sh, lg, nm, pids, lo, hi, pv, meas, sgn))
        p('%-13s %-25s %-9s %-12s %-11s %s%s' % (sh, lg, nm, '%s..%s' % (lo, hi), '%+.4f' % pv,
                                                 meas, '  ⚠ SIGN-DIFFERS' if sgn else ''))
    p('')

    filed, noticket, rejected, exact_ok = [], [], [], []
    n_c4_hits = n_c4_survivors = 0
    for (sh, lg, nm, pids, lo, hi, pv, meas, sgn) in rows:
        p('-- %s / %s  [%s, measured %s]' % (sh, lg, nm, meas))
        keep, surfaced = [], []
        for pid in sorted(pids, key=lambda s: int(s[1:])):
            ok, why = survives(pid, sh, lg, meas)
            p('     %-4s %-7s %s' % (pid, 'EARNS' if ok else 'REJECT', why))
            (keep if ok else rejected).append(pid)
        if nm == 'UNMAPPED':
            words = IND_WORDS.get(lg, MS.LEG_WORDS.get(lg, []))
            hits = [pid for pid, t in P.items() if any(w.lower() in t.lower() for w in words)]
            p('     C4 SEARCH (INDEPENDENT of miss_split\'s leg words): %s over all %d P-entries '
              '-> %d hit(s)%s' % (words, len(P), len(hits), '' if not hits else ' ' + str(hits)))
            # ⭐ A SURFACED HIT IS A CANDIDATE, NOT A VERDICT. C4's job is to find entries the
            # narrow search missed; each then faces the SAME direction test as any candidate, and
            # only a SURVIVOR falsifies the UNMAPPED verdict. Silencing the hit would put C4 back
            # where the verifier found it -- unable to change anything.
            for pid in hits:
                ok, why = survives(pid, sh, lg, meas)
                surfaced.append(pid)
                n_c4_hits += 1
                p('       C4 %-4s %-7s %s' % (pid, 'EARNS' if ok else 'REJECT', why))
                if ok:
                    n_c4_survivors += 1
                    fails.append('C4: %s/%s is filed NO TICKET but the independent search surfaced '
                                 '%s and it SURVIVES the direction test' % (sh, lg, pid))
        if keep:
            p('     => FILE %s' % ', '.join(keep))
            filed.append((sh, lg, keep, nm))
            if nm == 'EXACT':
                exact_ok.append((sh, lg))
        else:
            if pids:
                why = 'every candidate rejected on the direction test or on its own declared class'
            elif nm == 'UNMAPPED' and surfaced:
                why = ('miss_split found none; the independent search surfaced %s and the direction '
                       'test rejects it too' % ', '.join(surfaced))
            else:
                why = 'no P-entry names this leg at all, under either word set'
            p('     => ⛔ NO TICKET EXISTS -- %s' % why)
            noticket.append((sh, lg, meas, nm))
        p('')

    # ---- the one rejection that needed the model read, not the P-table ------------------------
    p('-' * 94)
    p('NOTE -- eps_s/exports_pct: WHERE THE RER *ENTERS* THE EXPORT BLOCK (read off au_pac.mod).')
    p('⛔ A .mod CAN SAY WHERE A VARIABLE ENTERS. IT CANNOT SAY WHERE AN OVER-RESPONSE LIVES --')
    p('   that needs a decomposition, and this row runs none. Read the list below as the set of')
    p('   terms the owed P-entry must NAME, never as an attribution of the miss to any of them.')
    p('-' * 94)
    for l in [
        'P11 is rejected on DIRECTION: it names b_xres = 0.0 (:1576, "RER (s_gap) elasticity of',
        'resource exports"), w_x_res = 0.515788 (:1574) and psi_qm = 0 (:1533) -- every one of which',
        'makes exports respond LESS, while the miss is MORE (-3.8333 against -3.55..-2.25).',
        '',
        '⛔ WHAT THE REJECTION DOES *NOT* LICENSE, and a first draft of this row claimed:',
        '  (a) "the non-resource half must therefore run at ~-7.4 %". THERE IS NO SUCH OBJECT.',
        '      dln_x_nonres = (dln_x - w_x_res*dln_x_res)/(1 - w_x_res)  (:2973) is a DERIVED',
        '      RESIDUAL -- the .mod says "do not type" -- so causality runs TOTAL -> non-resource,',
        '      and there is no non-resource RER elasticity to attribute anything to.',
        '  (b) "51.6 % of exports cannot respond to an appreciation at all". b_xres = 0 kills only',
        '      the DIRECT leg. dln_x_res = eta_xm*(dln_Q_m - g_qm) + b_xres*s_gap',
        '      - chi_xdd*xdd_absm/(mn_xres_c*w_x*w_x_res)  (:2970) still moves with mining output',
        '      and with domestic absorption, eta_xm = 1.0 (:1573) and chi_xdd = 1.0 (:1618) live.',
        '      A claim about a whole equation cannot be made from one of its terms.',
        '',
        'WHAT IS LICENSED: the terms through which an appreciation reaches AGGREGATE exports are',
        '  DIRECT   b3_x*s_gap in dln_x (:2966), b3_x = 0.10 IMPOSED TO THEORY (:1320, "AU OLS',
        '           wrong-signed/insig"); and ln_x_eq\'s competitiveness term',
        '           gamma_x*((pcm_aud_level - pQ_level_nm_cyc)/100) (:2961), reaching dln_x',
        '           through b0_x*x_gap(-1).',
        '  INDIRECT and UNTESTED HERE: the same equation carries -chi_xdd*xdd_absm/(mn_xres_c*w_x)',
        '           (domestic absorption) and chi_xsup*w_x_res*eta_xm*(q_m_gap - q_m_gap(-1))',
        '           (mining utilisation), both of which an appreciation also moves. Nothing in this',
        '           row measures their share.',
        'NO P-ENTRY NAMES ANY OF THESE. That is the finding; WHICH of them carries the excess is',
        'NOT, and a decomposition -- not this row -- would have to settle it.',
    ]:
        p('  ' + l)
    p('')

    # ---- controls -----------------------------------------------------------------------------
    p('-' * 94)
    p('CONTROLS')
    p('-' * 94)
    n_exact = sum(1 for r in rows if r[2] == 'EXACT')
    p('  C1 direction test REJECTED %d candidate mapping(s) the naming rule accepted: %s'
      % (len(rejected), ', '.join(sorted(set(rejected), key=lambda s: int(s[1:]))) or '(none)'))
    if not rejected:
        fails.append('C1: the direction test rejected NOTHING -- it discriminates nothing')
    p('  C2 EXACT objects already FILED at §1.-352 that SURVIVE the direction test: %d of %d'
      % (len(exact_ok), n_exact))
    if len(exact_ok) != n_exact:
        fails.append('C2: an already-filed EXACT ticket FAILS its own direction test -- this row '
                     'would be overturning §1.-352, not extending it')
    flip = 0
    for (sh, lg, nm, pids, lo, hi, pv, meas, sgn) in rows:
        if any(survives(pid, sh, lg, meas)[0] for pid in pids):
            continue
        if any(survives(pid, sh, lg, meas, waive_doc=('P12',))[0] for pid in pids):
            flip += 1
    p('  C3 counterfactual: treating P12 as behavioural would flip %d object(s) NO-TICKET -> FILED'
      % flip)
    if flip == 0:
        fails.append('C3: the DOC-ONLY exclusion changes nothing -- it is decorative, not load-bearing')
    pos_lg, pos_w = IND_POS
    pos = [pid for pid, t in P.items() if any(w.lower() in t.lower() for w in pos_w)]
    p('  C4 POSITIVE ARM -- the same independent search over %s (a MAPPED leg) -> %d hit(s): %s'
      % (pos_lg, len(pos), ', '.join(sorted(pos, key=lambda s: int(s[1:]))) or '(none)'))
    if not pos:
        fails.append('C4: the independent search returns 0 even on a MAPPED leg -- it cannot fire, '
                     'so the UNMAPPED zeroes are unfalsifiable (the tautology the verifier caught)')
    # ⛔ THIS LINE ONCE READ "all 0 hits" AS HARDCODED TEXT while the body 60 lines above showed
    # a hit -- a guard misreporting its own result, caught at the verifier's second read. Computed.
    n_un = sum(1 for r in rows if r[2] == 'UNMAPPED')
    p('  C4 UNMAPPED searches: %d run under the INDEPENDENT word set, %d hit(s) surfaced in total, '
      '%d surviving the direction test (a survivor would FAIL this control)'
      % (n_un, n_c4_hits, n_c4_survivors))
    p('')
    p('=' * 94)
    p('ADJUDICATION (ROW 5.3b): %d inherited objects -- %d FILED to a production ticket, '
      '%d NO TICKET EXISTS' % (len(rows), len(filed), len(noticket)))
    for (sh, lg, keep, nm) in filed:
        p('   FILE          %-13s %-25s -> %s  (%s)' % (sh, lg, ', '.join(keep), nm))
    for (sh, lg, meas, nm) in noticket:
        p('   NO TICKET     %-13s %-25s    (%s, production %s) -- a NEW P-entry is owed'
          % (sh, lg, nm, meas))
    p('')
    for f in fails:
        p('⛔ CONTROL FAILED -- %s' % f)
    p('MISS ADJUDICATION: %s' % ('PASS' if not fails else 'FAIL'))
    with open(OUT, 'w', encoding='utf-8') as fh:
        fh.write('\n'.join(out) + '\n')
    print('\n'.join(out[-(len(filed) + len(noticket) + 12):]))
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())
