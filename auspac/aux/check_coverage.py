#!/usr/bin/env python3
"""check_coverage.py -- CHECK C, the full-fidelity coverage ratchet.

WHY THIS EXISTS (register §1.-170/-171; workflow WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md §4).
AUSPAC's ledger records which DIFFERENCES are excused. Under the charter reset the mandate is to
have none, so the quantity that must be watched is COVERAGE: how many of production's equations the
auspac actually reproduces. Nothing watched it, which is how a model reproducing 26 of production's
377 equations came to be described as a port.

WHAT IT CHECKS
  S1 FRESHNESS   the committed coverage_inventory.csv equals what the generator produces NOW.
                 A stale inventory is the repo's documented dominant failure mode.
  S2 PIN SANITY  every coverage_map_pin.txt line names a production equation that EXISTS in the
                 REGIME=0 build, and a auspac equation that EXISTS. ⭑ This is the guard Check R could
                 not be: R checks names in PROSE, this checks names in the MAPPING.
  S3 RATCHET     COVERAGE (relation=PORT or PORT-EXACT) may not FALL; UNADJUDICATED may not RISE.
  ⭑ PORT-EXACT    a SIXTH relation, R105 (register 1.-625): production's equation and coefficients with ONE named first-order
                 approximation replaced by its exact form (the linearisation programme). COUNTED in COVERAGE.
  ⭑ DDFORM        a FOURTH relation (gate G9, 2026-08-27) for production equations the `ll -> dd`
                 rewrite folds into a named auspac equation. Reported, NEVER added to COVERAGE.
  S4 HONESTY     SUBST and PARTIAL are reported beside COVERAGE and never added to it. An equation
                 whose counterpart is a different object is NOT coverage, and this guard refuses to
                 let the two be summed.

⛔ STATED LIMIT, and it is the important one: this checks that a mapping was ADJUDICATED, not that
the adjudication is RIGHT. `relation = PORT` is a human claim that AUSPAC equation is production's
equation with production's coefficients. Nothing here re-derives that -- the per-block `PORT LANDED
... to 1e-12` assertions and the per-block IRF test are what do. A wrong PORT line would pass.
"""
import csv, os, re, subprocess, sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
AUX  = os.path.join(REPO, 'auspac', 'aux')
CSVF = os.path.join(AUX, 'coverage_inventory.csv')
PIN  = os.path.join(AUX, 'coverage_map_pin.txt')
RAT  = os.path.join(AUX, 'coverage_pin.txt')
GEN  = os.path.join(AUX, 'make_coverage_inventory.py')

def P(s=''): print(s)

def load_ratchet():
    d = {}
    if os.path.isfile(RAT):
        for raw in open(RAT):
            if raw.strip().startswith('#') or '|' not in raw:
                continue
            k, v = [x.strip() for x in raw.split('|')[:2]]
            d[k] = int(v)
    return d

# ⭐ PHASE F ROW F.1 (2026-09-22, ruling R78): the workflow's finished state accepts only a FINAL ground for an absent feature. Two are added --
#   DATA-BLOCKED    the series the equation needs is not in the repo (named in the note)
#   OUT-OF-CHARTER  a ruling puts the object outside the dd-form programme (named in the note)
# -- and DEFERRED ('constructible, not built') stays in the vocabulary but is RATCHETED in coverage_pin.txt (`DEFERRED | n`, monotone downward;
# pinned 0 on 2026-09-22), so 'not yet' can never again stand in for a ground.
ABSENT_GROUNDS = ('RULED', 'DESIGN', 'DEFERRED', 'DATA-BLOCKED', 'OUT-OF-CHARTER')
def absent_ground(note):
    """The ground an ABSENT row's note declares in its first word, or None."""
    m = re.match(r'\s*(RULED|DESIGN|DEFERRED|DATA-BLOCKED|OUT-OF-CHARTER)\s*:', note or '')
    return m.group(1) if m else None

def main():
    fails = []
    P('CHECK C -- the full-fidelity COVERAGE ratchet (production equations AUSPAC reproduces)')

    # ---- S1 freshness ---------------------------------------------------------------------
    before = open(CSVF).read() if os.path.isfile(CSVF) else ''
    r = subprocess.run([sys.executable, GEN], capture_output=True, text=True)
    if r.returncode != 0:
        P('  ✗ S1: the generator FAILED'); P(r.stderr[-800:]); return 1
    after = open(CSVF).read()
    fresh = (before == after)
    P(f'  S1 inventory FRESH (committed == regenerated) : {fresh}')
    if not fresh:
        fails.append('S1: coverage_inventory.csv was STALE and has been regenerated -- commit it')

    rows = list(csv.DictReader(open(CSVF)))
    n = len(rows)
    prod_names = {x['eq_name'] for x in rows}
    auspac_names = set()
    import re
    for raw in open(os.path.join(REPO, 'auspac', 'model', 'consumption_joint.mod')):
        for m in re.finditer(r"\[[^\]]*?\bname='([^']+)'", raw.split('//')[0]):
            auspac_names.add(m.group(1))

    # ---- ⭐⭐⭐ M6 STAGE 8a: THE SECOND NAMESPACE, and it is a DIFFERENT namespace ------------
    # Production's INSULATED BELIEF VAR (au_pac.mod:2075-2109) is reproduced verbatim in
    # auspac/blocks/belief_core_eqns.inc, generated from the compiled production model. But the
    # core is NEVER cherrypicked -- deliberately: the joint model must run its LIVE laws while the
    # mint sees the BELIEF ones (the Zimic split). So those twelve equations could never be
    # resolved by S2 above and sat UNADJUDICATED with no way out.
    # ⛔⛔ AND RESOLVING THEM AGAINST THE JOINT MODEL WOULD BE A CATEGORY ERROR THAT PASSES.
    # Thirteen of the core's fifteen names ALSO exist in consumption_joint.mod -- as the LIVE laws.
    # Joint `AU_YHAT_NM` is au_pac.mod:2278, NOT b_yhat_nm at :2075, and the two differ BY DESIGN.
    # So relation MINT resolves HERE and nowhere else. NC4 below is what keeps the two apart.
    core_names = set()
    core_path = os.path.join(REPO, 'auspac', 'blocks', 'belief_core_eqns.inc')
    for raw in open(core_path):
        for m in re.finditer(r"\[[^\]]*?\bname='([^']+)'", raw.split('//')[0]):
            core_names.add(m.group(1))

    # ---- S2 pin sanity --------------------------------------------------------------------
    bad = 0
    n_mint_rows = 0
    for i, raw in enumerate(open(PIN), 1):
        if raw.strip().startswith('#') or '|' not in raw:
            continue
        p = [x.strip() for x in raw.split('|')]
        if p[0] not in prod_names:
            fails.append(f'S2: {PIN}:{i} maps `{p[0]}`, which is NOT a production equation in the REGIME=0 build')
            bad += 1
        rel = p[2] if len(p) > 2 else ''
        # ⭑ MINT rows resolve against the BELIEF CORE, every other relation against the JOINT model.
        # The two name sets OVERLAP but are not the same set, which is exactly why the routing is
        # by RELATION and never by "try one, fall back to the other" -- a fallback would silently
        # accept the live-law mapping this relation exists to forbid.
        if rel.startswith('MINT'):
            n_mint_rows += 1
            where, wname = core_names, 'the BELIEF CORE (belief_core_eqns.inc)'
        else:
            where, wname = auspac_names, 'the JOINT model (consumption_joint.mod)'
        for t in p[1].replace('+', ' ').split():
            if t not in where:
                fails.append(f'S2: {PIN}:{i} maps to auspac equation `{t}`, which does NOT exist in {wname}')
                bad += 1
    P(f'  S2 every pin line names REAL equations on both sides : {bad == 0}'
      f'   ({n_mint_rows} MINT row(s) resolved against the belief core)')

    # ---- S3/S4 the counts -----------------------------------------------------------------
    port = sum(r['relation'] in ('PORT', 'PORT-EXACT') for r in rows)   # R105 (register 1.-625): PORT-EXACT counts
    pex  = sum(r['relation'] == 'PORT-EXACT' for r in rows)
    sub  = sum(r['relation'].startswith('SUBST') for r in rows)
    par  = sum(r['relation'].startswith('PARTIAL') for r in rows)
    # ⭑⭑⭑ DDFORM (M6 STAGE 2, gate G9). The FOURTH class, and it exists because THIRTEEN of the
    # first twenty-two rows adjudicated were none of the other three: production carries an
    # `ll`-form artefact -- a de-drifted level, a growth identity, or a trend/cycle recomposition
    # -- that the `ll -> dd` REWRITE (the standing workflow's own P3.b, the ONE transformation a
    # port is licensed to make) folds into a named AUSPAC equation. AUSPAC computes production's
    # QUANTITY; it does not carry a separate EQUATION for it.
    # ⛔ IT IS NOT COVERAGE, and that is the whole point of giving it a name: PORT would inflate
    # the number with no equation behind it (§1.-170's failure), SUBST is false (it is not a
    # different object), PARTIAL is false (nothing is missing), and UNADJUDICATED is false
    # because somebody looked. ⭑ It is NOT an escape hatch either: S2 still demands that the
    # named AUSPAC equation EXISTS, which is exactly what refused three rows on 2026-08-27.
    # ⚠ OPEN, and deliberately not decided here (gate G10): whether `COVERAGE = 100 %` in the
    # standing workflow's definition of done should read PORT + DDFORM. Until it is ruled, DDFORM
    # is reported beside coverage and added to nothing.
    ddf  = sum(r['relation'].startswith('DDFORM') for r in rows)
    # ⭑⭑⭑ MINT (M6 STAGE 8a). The FIFTH class. Production's INSULATED BELIEF VAR is reproduced by
    # auspac/blocks/belief_core_eqns.inc, which is GENERATED from the compiled production model and
    # never cherrypicked into the joint. ⛔ NOT COVERAGE, and for a sharper reason than DDFORM's:
    # AUSPAC does carry production's EQUATION here, but it carries it in the BELIEF namespace,
    # feeding the mint rather than the simulated model. Calling that PORT would let the coverage
    # number be raised by equations the joint model never runs. MINT-PARTIAL is the same relation
    # with named legs missing (b_pi_au_gap's piQ leg, DATA-blocked).
    mnt  = sum(r['relation'] == 'MINT' for r in rows)
    mntp = sum(r['relation'].startswith('MINT-') for r in rows)
    una  = sum(r['relation'] == 'UNADJUDICATED' for r in rows)
    # ⭐⭐ LADDER ROW 2.6 (2026-09-03, §1.-300): ABSENT, the SIXTH class. AUSPAC has NO EQUATION for
    # the object, and somebody looked. Until now such a row was either UNADJUDICATED ('nobody
    # looked') or a verdict in a COMMENT no tool reads -- FINDINGS_M6_STAGE1.md §4.2 called that
    # 'honest but wrong-shaped'. The pin's AUSPAC column is EMPTY and the note's first word is the
    # GROUND, which S4 asserts so the class cannot decay into a bare label:
    #   RULED     a written register ruling forbids the faithful build (the § is in the note)
    #   DESIGN    AUSPAC has no such object, or a build would be a second disagreeing copy of
    #             one it already carries (§1.-254(3)'s class: two aggregates in one model)
    #   DEFERRED  constructible, not built; the reason and the recipe are in the note
    # ⛔ NOT COVERAGE AND NOT AN ESCAPE HATCH: it adds to nothing, the UNADJUDICATED ratchet still
    # only falls, COVERAGE still only rises, and the generator still computes an ABSENT row's
    # `blocker` mechanically from its reads (make_coverage_inventory.py:580-625).
    absn = sum(r['relation'] == 'ABSENT' for r in rows)
    abs_ground = {}
    pin_notes = {}
    for raw in open(PIN, encoding='utf-8'):
        if raw.strip().startswith('#') or '|' not in raw:
            continue
        p = [x.strip() for x in raw.split('|')]
        if len(p) > 2 and p[2] == 'ABSENT':
            pin_notes[p[0]] = p[3] if len(p) > 3 else ''
    for name, note in pin_notes.items():
        g = absent_ground(note)
        if g is None:
            fails.append(f'S4: ABSENT row `{name}` carries no ground -- its note must begin RULED: / DESIGN: / DATA-BLOCKED: / OUT-OF-CHARTER: / DEFERRED:')
        else:
            abs_ground[g] = abs_ground.get(g, 0) + 1
    # an ABSENT row must have an EMPTY AUSPAC column: a name there would be a SUBST/PARTIAL claim wearing
    # the wrong label, and S2 would not see it (it only checks names that ARE given)
    for raw in open(PIN, encoding='utf-8'):
        if raw.strip().startswith('#') or '|' not in raw:
            continue
        p = [x.strip() for x in raw.split('|')]
        if len(p) > 2 and p[2] == 'ABSENT' and p[1]:
            fails.append(f'S4: ABSENT row `{p[0]}` names a auspac equation `{p[1]}` -- ABSENT means NO equation; pick SUBST/PARTIAL/DDFORM or empty the column')
    live = sum(r['liveness'] == 'LIVE' for r in rows)
    now  = sum(r['blocker'] == 'NONE' for r in rows)
    P(f'  S4 production equations {n} (LIVE {live}, REPORTING-ONLY {n-live})')
    P(f'  S4 ⭑ COVERAGE = {port}/{n} = {100.0*port/n:.1f} %   (relation=PORT, incl. {pex} PORT-EXACT -- R105 (register 1.-625))')
    P(f'  S4   NOT coverage, reported beside it: SUBST {sub}, PARTIAL {par} -- a counterpart exists')
    P(f'  S4   and the object DIFFERS or is incomplete, so fidelity is NOT achieved')
    P(f'  S4   NOT coverage, reported beside it: DDFORM {ddf} -- the `ll -> dd` rewrite folds')
    P(f'  S4   production\'s equation into a named auspac one; the QUANTITY is reproduced, not the EQUATION')
    P(f'  S4   NOT coverage, reported beside it: MINT {mnt} + MINT-PARTIAL {mntp} -- production\'s')
    P(f'  S4   INSULATED BELIEF VAR, reproduced in the BELIEF namespace (never cherrypicked), so')
    P(f'  S4   the mint sees it and the simulated joint model does not')
    P(f'  S4   NOT coverage, reported beside it: ABSENT {absn} -- AUSPAC has NO EQUATION for the object,')
    P(f'  S4   and somebody looked: ' + ', '.join(f'{k} {v}' for k, v in sorted(abs_ground.items())) + '  (row 2.6, §1.-300)')
    # ⭐ THE SUM CONTROL: every equation is in exactly one bucket. A relation outside the vocabulary
    # (a typo, a new class added without this line) would otherwise vanish from every printed count
    # while UNADJUDICATED fell -- the silent-default failure this whole file exists to prevent.
    tot = port + sub + par + ddf + mnt + mntp + absn + una
    P(f'  S4 ⭑ SUM CONTROL: PORT + SUBST + PARTIAL + DDFORM + MINT(+P) + ABSENT + UNADJUDICATED = {tot} of {n} : {tot == n}')
    if tot != n:
        odd = sorted({r['relation'] for r in rows} - {'PORT','PORT-EXACT','UNADJUDICATED','ABSENT'} - {x for x in {r['relation'] for r in rows} if x.startswith(('SUBST','PARTIAL','DDFORM','MINT'))})
        fails.append(f'S4: the relation buckets sum to {tot}, not {n} -- a relation outside the vocabulary: {odd}')
    P(f'  S4 UNADJUDICATED {una} ; PORTABLE NOW (all reads exist in AUSPAC) {now}')
    P(f'  S4 ⚠ `PORTABLE NOW` is the `blocker == NONE` TEXT column and is documented to fail in BOTH')
    P(f'  S4   directions (§4 of the STAGE 7 driver, six measured cases). A one-hop closure over the')
    P(f'  S4   reference graph returns ~44, not {now}. DO NOT SCOPE FROM THIS NUMBER.')

    rat = load_ratchet()
    if 'COVERAGE' in rat and port < rat['COVERAGE']:
        fails.append(f"S3: COVERAGE FELL {rat['COVERAGE']} -> {port} (the ratchet is monotone upward)")
    ndef = abs_ground.get('DEFERRED', 0)
    if 'DEFERRED' in rat and ndef > rat['DEFERRED']:
        fails.append(f"S3: DEFERRED ROSE {rat['DEFERRED']} -> {ndef} (F.1: an absent feature needs a FINAL ground -- RULED / DESIGN / DATA-BLOCKED / OUT-OF-CHARTER)")
    if 'UNADJUDICATED' in rat and una > rat['UNADJUDICATED']:
        fails.append(f"S3: UNADJUDICATED ROSE {rat['UNADJUDICATED']} -> {una} (the ratchet is monotone downward)")
    if not rat:
        fails.append('S3: coverage_pin.txt is absent -- pin COVERAGE and UNADJUDICATED deliberately')
    else:
        P(f"  S3 ratchet: COVERAGE >= {rat.get('COVERAGE','?')} : {port >= rat.get('COVERAGE', 0)}"
          f" ; UNADJUDICATED <= {rat.get('UNADJUDICATED','?')} : {una <= rat.get('UNADJUDICATED', 10**9)}")

    # ---- negative controls ----------------------------------------------------------------
    nc1 = 'zzz_not_an_equation' not in prod_names        # a bogus name WOULD be caught by S2
    nc2 = 'ln_c_level' in prod_names                     # a real one is present
    P(f'  NEGATIVE CONTROL NC1: a bogus production name is not in the equation set : {nc1}')
    P(f'  NEGATIVE CONTROL NC2: a real production name IS                          : {nc2}')
    if not (nc1 and nc2):
        fails.append('CONTROL: the name set is not behaving -- S2 cannot be trusted')

    # ---- ⭐⭐⭐ M6 STAGE 8a CONTROLS. MINT's whole claim is that the belief namespace is a
    # DIFFERENT namespace from the joint model's. If that ever stops being true, MINT is
    # meaningless and these two controls are what say so.
    nc3 = 'AU_NOT_A_CORE_EQUATION' not in core_names     # MINT resolution discriminates at all
    # ⭐ NC4 IS THE ONE THAT MATTERS AND IT FIRES ON THE REAL FAILURE MODE. The belief core must
    # contain at least one named equation the JOINT model does not, and the joint must contain at
    # least one the core does not. If someone "simplifies" S2 to resolve MINT against the joint
    # model -- or cherrypicks the core into it -- the two sets collapse and the category error this
    # relation exists to forbid becomes silently available again.
    # ⭑ MEASURED 2026-08-29: 13 of the core's 15 names ALSO exist in the joint, as the LIVE laws.
    # Only AU_G_GAP and AU_PI_M are core-only. So the sets overlap heavily and NC4 is genuinely
    # load-bearing rather than trivially true.
    # ⛔⛔ AND THE TEST IS SET INEQUALITY, NOT "core_only IS NON-EMPTY". The obvious form --
    # demand that the core names at least one equation the joint lacks -- is TRUE TODAY only
    # because AU_G_GAP and AU_PI_M are Check F's FROZEN pair, and THIS PROGRAMME INTENDS TO PAY
    # THEM. The moment they gain joint laws, core_only empties and that form would fire on a
    # SUCCESS. `core_names != auspac_names` survives it: the joint carries ~199 equations the core
    # never will, so the sets stay distinct for a reason that cannot be paid off.
    # ⚠ STATED LIMIT, honestly: with core_only empty the control still catches a full collapse
    # (someone assigning core_names = auspac_names) but no longer catches a partial one.
    core_only  = core_names - auspac_names
    joint_only = auspac_names - core_names
    nc4 = bool(core_names) and core_names != auspac_names
    P(f'  NEGATIVE CONTROL NC3: a bogus core name does not resolve for MINT             : {nc3}')
    P(f'  NEGATIVE CONTROL NC4: belief and joint namespaces are DISTINCT sets           : {nc4}'
      f'  (core-only {sorted(core_only)}, {len(joint_only)} joint-only)')
    if not nc3:
        fails.append('CONTROL NC3: the belief-core name set accepts anything -- MINT cannot be trusted')
    # ⭐ NC5 (row 2.6): the ABSENT ground classifier must REFUSE a note with no ground and ACCEPT each
    # of the three -- a guard that cannot be seen failing proves nothing (§1.-56).
    nc5 = (absent_ground('AUSPAC has no such object') is None
           and absent_ground('DEFERRED: constructible') == 'DEFERRED'
           and absent_ground('RULED: §1.-254(3)') == 'RULED'
           and absent_ground('DESIGN: one host') == 'DESIGN'
           and absent_ground('DATA-BLOCKED: no volume series') == 'DATA-BLOCKED'
           and absent_ground('OUT-OF-CHARTER: alpha_c_r = 0') == 'OUT-OF-CHARTER'
           and absent_ground('EXPENSIVE: too much work') is None)
    P(f'  NEGATIVE CONTROL NC5: an ABSENT note without a ground is REFUSED, each ground ACCEPTED   : {nc5}')
    if not nc5:
        fails.append('CONTROL NC5: the ABSENT ground classifier does not discriminate -- ABSENT cannot be trusted')
    if not nc4:
        fails.append('CONTROL NC4: the belief core and the joint model no longer name DIFFERENT '
                     'equation sets -- MINT resolution has collapsed into the joint namespace, '
                     'which is the category error the relation exists to forbid')

    P()
    for f in fails:
        P(f'  ✗ {f}')
    P(f"\nCHECK C: {'PASS' if not fails else 'FAIL (%d finding(s))' % len(fails)}")
    return 1 if fails else 0

if __name__ == '__main__':
    sys.exit(main())
