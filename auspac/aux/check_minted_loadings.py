#!/usr/bin/env python3
"""check_minted_loadings.py -- Check MJ, ladder row 4a-B4 (S13), STAGE_SPEC_4A_B1_B4_B5.md E3.

WHY THIS EXISTS. Check J (archive/aux/check_zero_loaded.py) closed the "wired live, weightless
everywhere" blind spot ONE LEVEL UP -- inside PRODUCTION's frozen h_pac_*/pv_* literals. Nothing
asked the same question of the AUSPAC's OWN minted h-vectors (the fourteen `auspac/simulation/
estimation/{consumption,dwelling,business_inv,employment,prices,mining}/parameter-values.inc`
vectors): a state that is wired into a minted vector but weightless in EVERY vector it appears
in is the identical signature, one layer down, and nothing was watching for it.

WHAT IT CHECKS (Check J's pattern, transcribed).
SECTION 1 -- relative magnitude inside the fourteen minted h_pac_* vectors (5 blocks x 2
  components -- `component1`/`component2` ONLY, per the source pattern below -- + mining's
  single `simple` vector). For each state, compare its loading against the largest loading OF
  THE SAME UNIT CLASS in the same vector; report any state weightless (ratio < REL_THRESH)
  in EVERY vector it appears in. Same scope caveat as Check J: a loading ratio is not a variance
  contribution.
SECTION 2 -- exactly-zero minted loadings (a RATCHET, not a threshold), mirroring Check J's
  Section 2 exactly, over the pinned SET in minted_loadings_pin.txt.

SOURCE PATTERN, widened at ladder row 4a-B4b (2026-09-04): `^h_pac_<pac>(_component(\d+))?_var_
<STATE>_lag_1 = <num>;` -- EVERY numbered component is now in scope (consumption's component1..5,
not just 1/2); the component NUMBER is captured, never assumed, and `assert_scope_reconciled`
below ABORTS if any `h_pac_*_lag_1` line matched no vector -- a claim that can fail, replacing the
old skip-and-count.
[superseded 2026-09-04, row 4a-B4b -- the ORIGINAL scope, restated as history, not deleted:
SOURCE PATTERN (spec §0.3, verbatim): `^h_pac_<pac>(_component[12])?_var_<STATE>_lag_1 = <num>;`
-- i.e. consumption's component3/4/5 lines (present in the .inc but out of MJ's scope) were
DELIBERATELY excluded, not silently dropped: a line matching `_component[3-9]` was skipped and
counted, never merged into a bogus catch-all vector (the classic non-greedy-regex backtracking
trap -- verified against it directly).]

UNIT CLASS -- the HARDCODED table below, sourced from the LANDED bridge
(`auspac/blocks/consumption.mod:645-658`, `AU_PV_YH`'s explicit `/100`/`*100` bridges) and
Check J's own CLASS idiom (`archive/aux/check_zero_loaded.py:91-105`). The script ABORTS on any
state found in a vector that is in NEITHER this table NOR the UNCLASSED list -- class
completeness is asserted, never inferred.

USAGE
  python3 auspac/aux/check_minted_loadings.py             # check against the pins
  python3 auspac/aux/check_minted_loadings.py --repin      # accept the current zero-set as pin
  python3 auspac/aux/check_minted_loadings.py --verbose    # print every (vector, state) ratio

Exits 0 on PASS, 1 on FAIL. MATLAB-free.
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
SIM = os.path.join(REPO, 'auspac', 'simulation', 'estimation')
VERDICTS = os.path.join(HERE, 'minted_loadings_verdicts.txt')
PIN = os.path.join(HERE, 'minted_loadings_pin.txt')

REL_THRESH = 1e-3   # copied from archive/aux/check_zero_loaded.py:86, NOT tuned
NEAR_MISS_UPPER = 2e-3   # diagnostic band only -- never used to decide a finding

FILES = {
    'consumption':  'consumption/parameter-values.inc',
    'dwelling':     'dwelling/parameter-values.inc',
    'business_inv': 'business_inv/parameter-values.inc',
    'employment':   'employment/parameter-values.inc',
    'prices':       'prices/parameter-values.inc',
    'mining':       'mining/parameter-values.inc',
}

# ---------------------------------------------------------------------------------------------
# UNIT CLASS. 'p' = percent (%/q or pp); 'f' = fraction (log-deviation, 0.01 = 1pp).
# Source: auspac/blocks/consumption.mod:645-658 (AU_PV_YH's explicit bridges -- states there
# divided by 100 are 'p', states multiplied by 100 are 'f') and the spec's own table (§0.3).
# ---------------------------------------------------------------------------------------------
CLASS = {
    'AU_U_GAP': 'p', 'AU_YHAT_US': 'p', 'AU_S_GAP': 'p', 'AU_S_GAP_LAG': 'p',
    'AU_I_GAP': 'p', 'AU_I_GAP_LAG': 'p', 'AU_PI_GAP': 'p', 'AU_PIBAR': 'p',
    'AU_PI_M': 'p', 'AU_PIW_GAP': 'p', 'AU_TAU_GST_GAP': 'p', 'AU_TAU_PAYG_GAP': 'p',
    'AU_PCOM_BAR': 'p',
    'AU_DPCOM': 'f', 'AU_YHAT_NM': 'f', 'AU_YHAT_NMK_GAP': 'f', 'AU_YHAT_DW_GAP': 'f',
    'AU_QM_GAP': 'f', 'AU_YH_RATIO': 'f', 'AU_HD_GAP': 'f', 'AU_RKB_GAP': 'f',
    'AU_DPOP_BAR': 'f', 'AU_PCOM_GAP': 'f',
    'AU_IH_HAT': 'f', 'AU_IB_NM_HAT': 'f', 'AU_L_HAT': 'f', 'AU_PQ_HAT': 'f', 'AU_IB_M_O': 'f',
}
# UNCLASSED, skipped with a printed note (never a Section-1 candidate):
#   AUX_DIFF_10 -- a Dynare auxiliary variable, not an economic state.
#   AU_G_GAP    -- its unit class is an OPEN QUESTION ABOUT PRODUCTION, confined at
#                  archive/aux/... frozen_states_pin.txt:15 (auspac/aux/frozen_states_pin.txt:15).
#                  MJ must NOT classify it (spec §0.3). See kappa_live_report.txt's P5
#                  diagnostic for its (non-weightless) ratio if it WERE classed fraction.
UNCLASSED = {'AUX_DIFF_10', 'AU_G_GAP'}

LINE_PAT = re.compile(r'^h_pac_([a-z_0-9]+)_var_([A-Z0-9_]+)_lag_1\s*=\s*([-\d.eE+]+);')


def load_vectors(files=FILES):
    """{vector_name: {state: coef}}. E1 (ladder row 4a-B4b, 2026-09-04): a single
    `_component(\d+)$` capture -- EVERY numbered component is in scope, not just 1/2. `n_matched`
    counts every `h_pac_*_lag_1` line the regex matched (component or not); `main()` asserts it
    equals the total number of (vector, state) entries actually recorded, so a line that matched
    LINE_PAT but landed in no vector ABORTS instead of vanishing silently."""
    vectors = {}
    n_matched = 0
    for name, rel in files.items():
        path = os.path.join(SIM, rel)
        for raw in open(path, encoding='utf-8'):
            line = raw.strip()
            m = LINE_PAT.match(line)
            if not m:
                continue
            full, state, val = m.groups()
            val = float(val)
            n_matched += 1
            mc = re.search(r'_component(\d+)$', full)
            comp = mc.group(1) if mc else None
            vec = f"{name}{'_c' + comp if comp else ''}"
            vectors.setdefault(vec, {})[state] = val
    return vectors, n_matched


def assert_class_completeness(vectors):
    allstates = sorted({s for t in vectors.values() for s in t})
    missing = [s for s in allstates if s not in CLASS and s not in UNCLASSED]
    if missing:
        print(f"ABORT: no unit class for {missing} -- add to CLASS or UNCLASSED, "
              f"with a citation, before running MJ again.")
        sys.exit(2)
    return allstates


def section1(vectors, verbose=False):
    """Same-unit-class dominant-loading ratio, Check J's exact idiom. Returns
    (findings, best, all_pairs) where all_pairs is every (vec, state, ratio) triple with a
    unit class, used for the near-miss diagnostic block."""
    best = {}
    all_pairs = []
    for vec, terms in sorted(vectors.items()):
        dom = {}
        for st, c in terms.items():
            cl = CLASS.get(st)
            if cl is None:
                continue
            dom[cl] = max(dom.get(cl, 0.0), abs(c))
        for st, c in sorted(terms.items()):
            cl = CLASS.get(st)
            if cl is None or not dom.get(cl):
                continue
            ratio = abs(c) / dom[cl]
            all_pairs.append((vec, st, ratio, c, dom[cl]))
            if verbose:
                print(f"    {vec:16s} {st:18s} class={cl} coef={c:+.6e} ratio={ratio:.3e}")
            if st not in best or ratio > best[st][0]:
                best[st] = (ratio, vec, c, dom[cl])
    findings = []
    for st, (ratio, vec, c, d) in sorted(best.items(), key=lambda kv: kv[1][0]):
        if ratio < REL_THRESH:
            findings.append((st, ratio, vec, c, d))
    return findings, best, all_pairs


def load_verdicts():
    out = {}
    if not os.path.exists(VERDICTS):
        return out
    for line in open(VERDICTS):
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        parts = line.split(None, 1)
        if len(parts) == 2:
            out[parts[0]] = parts[1]
    return out


def section2(vectors, repin=False):
    zeros = sorted({(vec, st) for vec, terms in vectors.items() for st, c in terms.items() if c == 0.0})
    zero_names = sorted({f"{vec}:{st}" for vec, st in zeros})
    if repin or not os.path.exists(PIN):
        with open(PIN, 'w') as fh:
            fh.write("# minted_loadings_pin.txt -- pinned SET of exactly-zero minted h_pac_* loadings.\n")
            fh.write("# PIN-CLASS: ADJUDICATED\n")
            fh.write("# PIN-CLASS-WHY: bare names, a presence set adjudicated by hand\n")
            fh.write("# Guarded by auspac/aux/check_minted_loadings.py Section 2 (a RATCHET, not a\n")
            fh.write("# threshold, mirroring archive/aux/zero_loaded_pin.txt): the check fails when this\n")
            fh.write("# SET CHANGES. Format: <vector>:<STATE>. No @Qn tokens (Check Q).\n")
            fh.write("# Re-pin with --repin AND say why in the commit.\n")
            for n in zero_names:
                fh.write(n + "\n")
        return [], [], zero_names
    pinned = set()
    for line in open(PIN):
        line = line.strip()
        if line and not line.startswith('#'):
            pinned.add(line)
    new = sorted(set(zero_names) - pinned)
    gone = sorted(pinned - set(zero_names))
    return new, gone, zero_names


def main():
    verbose = '--verbose' in sys.argv
    repin = '--repin' in sys.argv

    vectors, n_matched = load_vectors()
    print(f"CHECK MJ -- auspac minted h-vector zero-loaded guard (Check J's pattern, one level down)")
    print(f"  vectors examined: {len(vectors)} ({sorted(vectors)})")
    # E2 (ladder row 4a-B4b): the widened scope has no more out-of-scope components, so this
    # reconciliation must hold exactly -- a mismatch means a line matched LINE_PAT but landed in
    # no vector, which the old skip-and-count could not have caught.
    n_entries = sum(len(t) for t in vectors.values())
    if n_matched != n_entries:
        print(f"ABORT: {n_matched - n_entries} h_pac_* loading line(s) matched no vector")
        sys.exit(2)
    allstates = assert_class_completeness(vectors)
    print(f"  states classed: {len(allstates)} ({sum(1 for s in allstates if CLASS.get(s)=='p')} percent, "
          f"{sum(1 for s in allstates if CLASS.get(s)=='f')} fraction, "
          f"{sum(1 for s in allstates if s in UNCLASSED)} unclassed)")
    print(f"  component lines out of scope: 0 (scope = _component[0-9]+, row 4a-B4b)")
    unclassed_present = sorted(UNCLASSED & set(allstates))
    if unclassed_present:
        print(f"  [note] states with no unit class, skipped by design: {unclassed_present}")
    print()

    print('--- Section 1: relative magnitude inside the fourteen minted h-vectors ---')
    findings, best, all_pairs = section1(vectors, verbose=verbose)
    verdicts = load_verdicts()
    unexplained = [f for f in findings if f[0] not in verdicts]
    for st, ratio, vec, c, dom in findings:
        v = verdicts.get(st)
        tag = '!' if v is None else ('+' if v.startswith('EXPECTED') else '~')
        print(f"  {tag} weightless everywhere: {st:16s} ratio {ratio:.2e} (best {vec}: {c:+.3e} vs {dom:+.3e})")
        if v is None:
            print(f"      UNEXPLAINED. This state is wired into the minted h-vectors and moves nothing.")
            print(f"      Rule on it, then add a line to {os.path.relpath(VERDICTS, REPO)}.")
        else:
            print(f"      {v}")
        # E3 (ladder row 4a-B4b): every vector this state appears in, with its ratio -- the
        # scope widening leaves nothing "out of scope" left to print, so this is requirement
        # (ii) in its only surviving form.
        pairs_for_st = {pvec: (pratio, pc) for pvec, pst, pratio, pc, pdom in all_pairs if pst == st}
        for pvec, terms in sorted(vectors.items()):
            if st not in terms:
                continue
            if pvec in pairs_for_st:
                pratio, pc = pairs_for_st[pvec]
                print(f"        {pvec:16s} coef {pc:+.6e} ratio {pratio:.3e}")
            else:
                c2 = terms[st]
                print(f"        {pvec:16s} coef {c2:+.6e} ratio n/a (no same-class dominant in this vector)")
    if not findings:
        print(f"  + no state is weightless in every vector it appears in (threshold {REL_THRESH:.0e})")
    stale = sorted(set(verdicts) - {f[0] for f in findings})
    for st in stale:
        print(f"  + {st}: no longer weightless -- verdict line is stale, remove it")
    findings = unexplained

    print()
    print(f"  near-miss block (diagnostic ONLY, {REL_THRESH:.0e} <= ratio < {NEAR_MISS_UPPER:.0e}; "
          f"changes no verdict):")
    near = [(vec, st, ratio) for vec, st, ratio, c, d in all_pairs if REL_THRESH <= ratio < NEAR_MISS_UPPER]
    if near:
        for vec, st, ratio in sorted(near, key=lambda x: x[2]):
            is_global_best = abs(best[st][0] - ratio) < 1e-15 and best[st][1] == vec
            tag = ' (this IS the state\'s global-best ratio -- raising REL_THRESH would add it)' \
                if is_global_best else ' (a local value in this vector only; NOT the global best)'
            print(f"    {vec:16s} {st:16s} ratio {ratio:.6e}{tag}")
    else:
        print('    (none)')

    print()
    print('--- Section 2: exactly-zero minted loadings (ratchet) ---')
    new, gone, zeros = section2(vectors, repin=repin)
    if repin:
        print(f"  + --repin: pinned {len(zeros)} exactly-zero minted loadings to "
              f"{os.path.relpath(PIN, REPO)}")
    else:
        print(f"  pinned set size: {len(zeros)} exactly-zero minted loadings")
        for n in new:
            print(f"  ! NEW zero-valued loading: {n}")
            print(f"      Either justify it in a verdict line and --repin, or wire it up.")
        for n in gone:
            print(f"  + no longer zero (channel switched on?): {n} -- --repin to accept")
        if not new and not gone:
            print('  + set unchanged')

    fail = bool(findings) or bool(new) or bool(gone)
    if repin:
        fail = bool(findings)
    print()
    print(f"CHECK MJ: {'FAIL' if fail else 'PASS'} "
          f"({len(findings)} unexplained finding(s), {len(new)} new zero, {len(gone)} un-zeroed)")
    return 1 if fail else 0


if __name__ == '__main__':
    sys.exit(main())
