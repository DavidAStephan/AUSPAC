#!/usr/bin/env python3
"""check_zero_lock.py -- CHECK A, AUSPAC's ADJUDICATED-VALUE guard.

Production's Check J (archive/aux/check_zero_loaded.py) ratchets the set of exactly-zero COMPILED
parameters so that a newly-zeroed one must be justified when it is introduced. This is AUSPAC's
mirror image, and it asks the question Check J does not: a parameter whose value is a RULING
rather than an estimate must not quietly LEAVE that value.

WHY THIS EXISTS (principal's instruction, 2026-08-31)
The principal asked whether `theta_dem` -- production's demand->potential error-correction speed --
had reached AUSPAC. It had, as `au_theta_dem = 0`: a faithful port of a zero that production set
by instruction on 2026-08-08. Measured contribution to AUSPAC's history: EXACTLY 0.000000.

The defect was not the value. It was that NOTHING GUARDED IT. `blocks/supply.m:108` reads

    assert(pprod('theta_dem') == 0, 'supply: theta_dem is no longer 0 ...')

and `pprod` reads PRODUCTION's parameter. Three sibling asserts on the same lines have the same
shape. So AUSPAC asserted production's zeros and never its own: a session could have written
`au_theta_dem = 0.05` into blocks/supply.mod and no check in AUSPAC would have fired.

⛔ AND THE TEMPTATION WAS LIVE AND NAMED. The open job (NEW_SESSION_PROMPT.md §2A) is
"MAKE AU_YHAT_NM_DEM STATIONARY", and `theta_dem` is the model's own built-in lever for exactly
that -- it forces the gap stationary by PULLING realised demand back onto potential. That is a
patch for demand and supply components that do not add up. Production REJECTED that patch and made
the adding-up hold BY CONSTRUCTION instead: au_pac.mod:1610 derives

    g_qnm = (g_y - w_qn_m*g_qm - (w_qn_nmk + w_qn_dw + w_qn_ag)*g_y) / w_qn_nm

as an adding-up RESIDUAL, over five sector weights that sum to exactly 1.0000. AUSPAC must be
fixed the same way -- by ALIGNMENT. A non-zero au_theta_dem would MASK the defect while adding a
feedback production does not have. See research/model_build/dd_twin_port/theta_dem_lock_2026-08-31/.

WHAT IT CHECKS, per entry in the LOCK list below
  S1 LIVE VALUE      AUSPAC's live value -- read from simulation/estimation/<block>/
                     parameter-values.inc, the authoritative "what is live" per Check V, never a
                     block .mod placeholder and never prose -- equals the locked value.
  S2 NO DIVERGENCE   every .mod that ASSIGNS the name assigns the same locked value, so
                     blocks/*.mod and the three model/*.mod cannot drift apart.
  S3 PRODUCTION      production's counterpart still holds its own value, read from
                     auspac/ported/model_object.json. This generalises supply.m's pprod asserts and
                     is MATLAB-free, so if production ever un-zeroes theta_dem AUSPAC is TOLD
                     rather than silently carrying a stale port.

STATED LIMITS, because a guard that oversells itself is worse than none:
  * A LOCK LIST IS NOT A RATCHET OVER ALL ZEROS. This guards the named entries only. A parameter
    ruled to a value and not added here is unguarded. EXTEND THE LIST when a value becomes a
    ruling; do not pretend the class is closed.
  * S2 sees ASSIGNMENTS, not USES. A parameter locked at 0 that some equation multiplies by a
    live coefficient is still inert and still passes -- that is Check J's question, not this one.
  * S3 compares VALUES, not SPECIFICATIONS. Production holding theta_dem = 0 says nothing about
    whether AUSPAC's equation is production's equation; that is Check B / Check N's question.

⛔ TRAP 22 / trap 42 ARE LIVE IN THIS FILE'S OWN INPUT. blocks/supply.mod discusses au_theta_dem
and au_theta_dem_nmk IN COMMENTS at :734-735 and :789-791. The scanner strips // comments and
matches an assignment with a WORD-BOUNDARY regex, never `contains`. `\bau_theta_dem\s*=` correctly
does NOT match `au_theta_dem_nmk =` because `_` is not a word boundary -- Check D's shadowing class,
handled by construction rather than by luck.

Usage:  python3 auspac/aux/check_zero_lock.py [--controls]
Judge by the FINAL TOKEN. Exit code is NOT the verdict.
"""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
AUSPAC = os.path.dirname(HERE)                       # auspac/
REPO = os.path.dirname(AUSPAC)                       # repo root
MODEL_OBJECT = os.path.join(REPO, 'auspac', 'ported', 'model_object.json')

GRN, RED, YEL, RST = "\033[32m", "\033[31m", "\033[33m", "\033[0m"

# ---------------------------------------------------------------------------------------------
# THE LOCK LIST. Each entry is a RULING, and each carries the citation that makes it one.
#   AUSPAC  : the au_* name, or None when AUSPAC legitimately does not carry the parameter
#   block : which simulation/estimation/<block>/parameter-values.inc is authoritative for it
#   prod  : production's counterpart name, or None
#   value : the ruled value, asserted on BOTH sides
# ---------------------------------------------------------------------------------------------
LOCK = [
    dict(auspac='au_theta_dem', block='supply', prod='theta_dem', value=0.0,
         why='demand->potential EC speed. Production set it to 0 by principal instruction '
             '(au_pac.mod:1367, 2026-08-08) and made the adding-up hold by construction instead '
             '(g_qnm derived, au_pac.mod:1610). ⛔ RULED 2026-08-31: MAY NOT BE UN-ZEROED TO SOLVE '
             '§2A -- it would mask a demand/supply alignment defect, not remove it.'),
    dict(auspac=None, block=None, prod='theta_dem_nmk', value=0.0,
         why='the non-market sibling. AUSPAC does not carry it: the leg is DROPPED from '
             'AU_Q_NMK_DEM_L, now the exact LEVEL of the IO-content sum (ROW NL2-A3), which has no increment to carry it; see fiscal.m C-D4. Guarded on '
             'production alone, so the drop stays a zero-content drop.'),
    dict(auspac='au_kappa_mqc', block='supply', prod='kappa_mqc', value=0.0, live=False,
         why='mining-capacity absorption into the market gap. RETIRED in production '
             '(au_pac.mod:1364); makes AU_QNM_ABS inert in AU_YHAT_NM_DEM. ROW IG2 (register 1.-539): live=False -- the '
             'joint model derives the gap from market GVA and no longer compiles the accumulator form that reads it, so S1 is N/A; '
             'S2 still asserts every .mod assignment (supply.mod keeps it at 0 in the history law).'),
    dict(auspac='au_food_omega', block='prices', prod=None, value=0.0,
         why='ROW DP3 (R140, register 1.-682): the oil-into-food CPI leg of AU_P_FOOD_STAR_L, REMOVED by the principal\'s ruling -- ABS '
             'CPI food on AUD fuel import prices t 0.93 (dh5/passthrough.txt), not identified. Production keeps omega_food; AUSPAC may '
             'not re-open it without a significant AU estimate and a register entry.'),
    dict(auspac='au_b_xres', block='supply', prod='b_xres', value=0.0,
         why='the AU_S_GAP leg of AU_X_RES_USE. supply.m:111 asserts production\'s side only.'),
    dict(auspac='au_chi_wdrcap', block='supply', prod='chi_wdrcap', value=1.0,
         why='NOT a zero -- a ruled ONE. It makes the (1-chi)*AU_WDR_DD leg of AU_QN_NM_L '
             'weightless. supply.m:71 asserts production\'s side only.'),
    dict(auspac=None, block=None, prod='psi_dw', value=0.0,
         why='decouples the realized dwelling gap from ph_gap, breaking a near-unit-root chain '
             '(au_pac.mod:1603). AUSPAC carries no au_psi_dw; guarded on production so the '
             'absence stays a zero-content absence.'),
]

TOL = 1e-12


def strip_mod_comments(src):
    """Dynare // line comments. ⛔ A COMMENT IS NOT CODE -- this repo's own guard-writing lesson,
    and supply.mod:734/789 are exactly why: they name au_theta_dem in prose."""
    out = []
    for ln in src.split('\n'):
        i = ln.find('//')
        out.append(ln if i < 0 else ln[:i])
    return '\n'.join(out)


def assignments(src, name):
    """Every `name = <number>;` assignment on a CODE line. Word-boundary anchored, so
    au_theta_dem does not match au_theta_dem_nmk."""
    pat = re.compile(r'(?<![A-Za-z0-9_])' + re.escape(name) + r'\s*=\s*([-+0-9.eE]+)\s*;')
    return [float(m) for m in pat.findall(strip_mod_comments(src))]


def all_mods():
    found = []
    for sub in ('blocks', 'model'):
        d = os.path.join(AUSPAC, sub)
        if not os.path.isdir(d):
            continue
        for fn in sorted(os.listdir(d)):
            if fn.endswith('.mod'):
                found.append(os.path.join(d, fn))
    return found


def live_value(block, name):
    """The AUTHORITATIVE live value. ⛔ K1: a missing/unparsable .inc FAILS LOUDLY, never skips."""
    inc = os.path.join(AUSPAC, 'simulation', 'estimation', block, 'parameter-values.inc')
    if not os.path.isfile(inc):
        return None, 'parameter-values.inc NOT FOUND at %s' % os.path.relpath(inc, REPO)
    vals = assignments(open(inc, encoding='utf-8', errors='replace').read(), name)
    if not vals:
        return None, '%s is not assigned in %s/parameter-values.inc' % (name, block)
    if len(set(vals)) > 1:
        return None, '%s assigned %d DIFFERENT values in one .inc: %s' % (name, len(vals), vals)
    return vals[0], None


def prod_values():
    if not os.path.isfile(MODEL_OBJECT):
        return None
    M = json.load(open(MODEL_OBJECT, encoding='utf-8'))
    return {r['name']: r['value'] for r in M['param']}


def main():
    controls = '--controls' in sys.argv
    fails, notes = [], []
    print('CHECK A -- AUSPAC\'s RULED-VALUE guard')
    print('  %d locked entries | tolerance %.0e' % (len(LOCK), TOL))
    print()

    mods = all_mods()
    P = prod_values()
    if P is None:
        fails.append('model_object.json not found -- S3 cannot run (K1: FAIL, never skip)')
        P = {}

    print('S1 LIVE VALUE (simulation/estimation/<block>/parameter-values.inc)')
    for e in LOCK:
        if e['auspac'] is not None and not e.get('live', True):
            print('  %-16s %s' % (e['auspac'], '-- not compiled into the joint model (ROW IG2), S1 N/A; S2 below still binds'))
            continue
        if e['auspac'] is None:
            print('  %-16s %s' % (e['auspac'] or '(absent)', '-- auspac carries no counterpart, S1 N/A'))
            continue
        v, err = live_value(e['block'], e['auspac'])
        if err:
            fails.append('S1 %s: %s' % (e['auspac'], err))
            print('  %s%-16s FAIL  %s%s' % (RED, e['auspac'], err, RST))
        elif abs(v - e['value']) > TOL:
            fails.append('S1 %s: live %.12g != locked %.12g' % (e['auspac'], v, e['value']))
            print('  %s%-16s FAIL  live %.12g != locked %.12g%s' % (RED, e['auspac'], v, e['value'], RST))
        else:
            print('  %s%-16s ok%s    %.12g  (%s)' % (GRN, e['auspac'], RST, v, e['block']))
    print()

    print('S2 NO DIVERGENCE (every .mod that ASSIGNS the name)')
    for e in LOCK:
        if e['auspac'] is None:
            continue
        hits = []
        for m in mods:
            vals = assignments(open(m, encoding='utf-8', errors='replace').read(), e['auspac'])
            for v in vals:
                hits.append((os.path.relpath(m, REPO), v))
        bad = [(f, v) for f, v in hits if abs(v - e['value']) > TOL]
        if not hits:
            fails.append('S2 %s: assigned in NO .mod -- the lock has no subject' % e['auspac'])
            print('  %s%-16s FAIL  assigned in NO .mod%s' % (RED, e['auspac'], RST))
        elif bad:
            for f, v in bad:
                fails.append('S2 %s: %s assigns %.12g != locked %.12g' % (e['auspac'], f, v, e['value']))
            print('  %s%-16s FAIL  %d of %d .mod files diverge:%s' % (RED, e['auspac'], len(bad), len(hits), RST))
            for f, v in bad:
                print('      %s%s -> %.12g%s' % (RED, f, v, RST))
        else:
            print('  %s%-16s ok%s    %d .mod files, all %.12g' % (GRN, e['auspac'], RST, len(hits), e['value']))
    print()

    print('S3 PRODUCTION STILL AGREES (auspac/ported/model_object.json)')
    for e in LOCK:
        if e['prod'] is None:
            continue
        if e['prod'] not in P:
            fails.append('S3 %s: not a compiled production parameter' % e['prod'])
            print('  %s%-16s FAIL  not in model_object.json%s' % (RED, e['prod'], RST))
        elif abs(P[e['prod']] - e['value']) > TOL:
            fails.append('S3 %s: production %.12g != locked %.12g' % (e['prod'], P[e['prod']], e['value']))
            print('  %s%-16s FAIL  production %.12g != locked %.12g%s'
                  % (RED, e['prod'], P[e['prod']], e['value'], RST))
        else:
            print('  %s%-16s ok%s    %.12g' % (GRN, e['prod'], RST, P[e['prod']]))
    print()

    if controls:
        print('NEGATIVE CONTROLS (must all FIRE)')
        # C1 the comment-blindness control: supply.mod names au_theta_dem in prose. A `contains`
        # detector would count those. Stripping must leave the ASSIGNMENT count unchanged and the
        # COMMENT mentions uncounted.
        sm = open(os.path.join(AUSPAC, 'blocks', 'supply.mod'), encoding='utf-8').read()
        raw_mentions = len(re.findall(r'(?<![A-Za-z0-9_])au_theta_dem(?![A-Za-z0-9_])', sm))
        code_assigns = len(assignments(sm, 'au_theta_dem'))
        ok1 = raw_mentions > code_assigns
        print('  %sC1 comment-blindness: %d mentions vs %d code assignments in supply.mod -- %s%s'
              % (GRN if ok1 else RED, raw_mentions, code_assigns,
                 'FIRES (comments are excluded)' if ok1 else 'DID NOT FIRE', RST))
        if not ok1:
            fails.append('C1 did not fire')
        # C2 the shadowing control: the word-boundary regex must NOT match au_theta_dem_nmk.
        probe = 'au_theta_dem_nmk = 0.05;\nau_theta_dem = 0;\n'
        got = assignments(probe, 'au_theta_dem')
        ok2 = got == [0.0]
        print('  %sC2 shadowing: au_theta_dem matched %s against a probe holding both names -- %s%s'
              % (GRN if ok2 else RED, got, 'FIRES (0.05 not matched)' if ok2 else 'DID NOT FIRE', RST))
        if not ok2:
            fails.append('C2 did not fire')
        print()

    if fails:
        print('%s%d FAILURE(S):%s' % (RED, len(fails), RST))
        for f in fails:
            print('  - %s' % f)
        print()
        print('CHECK A: %sRED%s' % (RED, RST))
        return 1
    print('CHECK A: %sGREEN%s' % (GRN, RST))
    return 0


if __name__ == '__main__':
    sys.exit(main())
