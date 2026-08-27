#!/usr/bin/env python3
"""check_coverage.py -- CHECK C, the full-fidelity coverage ratchet.

WHY THIS EXISTS (register §1.-170/-171; workflow WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md §4).
The twin's ledger records which DIFFERENCES are excused. Under the charter reset the mandate is to
have none, so the quantity that must be watched is COVERAGE: how many of production's equations the
twin actually reproduces. Nothing watched it, which is how a model reproducing 26 of production's
377 equations came to be described as a port.

WHAT IT CHECKS
  S1 FRESHNESS   the committed coverage_inventory.csv equals what the generator produces NOW.
                 A stale inventory is the repo's documented dominant failure mode.
  S2 PIN SANITY  every coverage_map_pin.txt line names a production equation that EXISTS in the
                 REGIME=0 build, and a twin equation that EXISTS. ⭑ This is the guard Check R could
                 not be: R checks names in PROSE, this checks names in the MAPPING.
  S3 RATCHET     COVERAGE (relation=PORT) may not FALL; UNADJUDICATED may not RISE.
  ⭑ DDFORM        a FOURTH relation (gate G9, 2026-08-27) for production equations the `ll -> dd`
                 rewrite folds into a named twin equation. Reported, NEVER added to COVERAGE.
  S4 HONESTY     SUBST and PARTIAL are reported beside COVERAGE and never added to it. An equation
                 whose counterpart is a different object is NOT coverage, and this guard refuses to
                 let the two be summed.

⛔ STATED LIMIT, and it is the important one: this checks that a mapping was ADJUDICATED, not that
the adjudication is RIGHT. `relation = PORT` is a human claim that the twin equation is production's
equation with production's coefficients. Nothing here re-derives that -- the per-block `PORT LANDED
... to 1e-12` assertions and the per-block IRF test are what do. A wrong PORT line would pass.
"""
import csv, os, subprocess, sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
AUX  = os.path.join(REPO, 'dd_twin', 'aux')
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

def main():
    fails = []
    P('CHECK C -- the full-fidelity COVERAGE ratchet (production equations the twin reproduces)')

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
    twin_names = set()
    import re
    for raw in open(os.path.join(REPO, 'dd_twin', 'model', 'consumption_joint.mod')):
        for m in re.finditer(r"\[[^\]]*?\bname='([^']+)'", raw.split('//')[0]):
            twin_names.add(m.group(1))

    # ---- S2 pin sanity --------------------------------------------------------------------
    bad = 0
    for i, raw in enumerate(open(PIN), 1):
        if raw.strip().startswith('#') or '|' not in raw:
            continue
        p = [x.strip() for x in raw.split('|')]
        if p[0] not in prod_names:
            fails.append(f'S2: {PIN}:{i} maps `{p[0]}`, which is NOT a production equation in the REGIME=0 build')
            bad += 1
        for t in p[1].replace('+', ' ').split():
            if t not in twin_names:
                fails.append(f'S2: {PIN}:{i} maps to twin equation `{t}`, which does NOT exist')
                bad += 1
    P(f'  S2 every pin line names REAL equations on both sides : {bad == 0}')

    # ---- S3/S4 the counts -----------------------------------------------------------------
    port = sum(r['relation'] == 'PORT' for r in rows)
    sub  = sum(r['relation'].startswith('SUBST') for r in rows)
    par  = sum(r['relation'].startswith('PARTIAL') for r in rows)
    # ⭑⭑⭑ DDFORM (M6 STAGE 2, gate G9). The FOURTH class, and it exists because THIRTEEN of the
    # first twenty-two rows adjudicated were none of the other three: production carries an
    # `ll`-form artefact -- a de-drifted level, a growth identity, or a trend/cycle recomposition
    # -- that the `ll -> dd` REWRITE (the standing workflow's own P3.b, the ONE transformation a
    # port is licensed to make) folds into a named twin equation. The twin computes production's
    # QUANTITY; it does not carry a separate EQUATION for it.
    # ⛔ IT IS NOT COVERAGE, and that is the whole point of giving it a name: PORT would inflate
    # the number with no equation behind it (§1.-170's failure), SUBST is false (it is not a
    # different object), PARTIAL is false (nothing is missing), and UNADJUDICATED is false
    # because somebody looked. ⭑ It is NOT an escape hatch either: S2 still demands that the
    # named twin equation EXISTS, which is exactly what refused three rows on 2026-08-27.
    # ⚠ OPEN, and deliberately not decided here (gate G10): whether `COVERAGE = 100 %` in the
    # standing workflow's definition of done should read PORT + DDFORM. Until it is ruled, DDFORM
    # is reported beside coverage and added to nothing.
    ddf  = sum(r['relation'].startswith('DDFORM') for r in rows)
    una  = sum(r['relation'] == 'UNADJUDICATED' for r in rows)
    live = sum(r['liveness'] == 'LIVE' for r in rows)
    now  = sum(r['blocker'] == 'NONE' for r in rows)
    P(f'  S4 production equations {n} (LIVE {live}, REPORTING-ONLY {n-live})')
    P(f'  S4 ⭑ COVERAGE = {port}/{n} = {100.0*port/n:.1f} %   (relation=PORT ONLY)')
    P(f'  S4   NOT coverage, reported beside it: SUBST {sub}, PARTIAL {par} -- a counterpart exists')
    P(f'  S4   and the object DIFFERS or is incomplete, so fidelity is NOT achieved')
    P(f'  S4   NOT coverage, reported beside it: DDFORM {ddf} -- the `ll -> dd` rewrite folds')
    P(f'  S4   production\'s equation into a named twin one; the QUANTITY is reproduced, not the EQUATION')
    P(f'  S4 UNADJUDICATED {una} ; PORTABLE NOW (all reads exist in the twin) {now}')

    rat = load_ratchet()
    if 'COVERAGE' in rat and port < rat['COVERAGE']:
        fails.append(f"S3: COVERAGE FELL {rat['COVERAGE']} -> {port} (the ratchet is monotone upward)")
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

    P()
    for f in fails:
        P(f'  ✗ {f}')
    P(f"\nCHECK C: {'PASS' if not fails else 'FAIL (%d finding(s))' % len(fails)}")
    return 1 if fails else 0

if __name__ == '__main__':
    sys.exit(main())
