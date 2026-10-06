#!/usr/bin/env python3
"""apply_NL4E1.py -- ROW NL4-E1: the household income aggregate AU_YH_INC_AGG as the exact log of
a levels sum (specs/SPEC_NL4-E1.md sec1 E1-E6, AS AMENDED by its "Amendment 1" verifier read at the
end of the spec -- Amendment 1 resolved four verifier STOPs BEFORE any build and changed nothing in
sec1's edit text itself, so E1-E6 below are taken from sec1 verbatim, read against the CURRENT file
text rather than the spec's own line numbers, per the spec's own instruction).

D1 (base shares): OPTION A -- production's normalised au_w_sav_l/au_w_sav_t/au_w_sav_p, no new data,
the recommended option (spec sec5 D1). D2: YES -- AU_YH_DIS_REP (E2) is converted in the SAME row
(recommended, spec sec5 D2). D3 (sequencing) and D4 are not this script's concern (principal acts).

AU_YH_INC_AGG moves off the linear (weighted-average) form onto the EXACT log of the share-weighted
LEVELS sum, log(Sum_i sigma_i*exp(x_i)); AU_YH_DIS_REP (a reporting sink, E2) moves onto the matching
exact form so it keeps an exact base plus a linear add-back only if E2 is skipped -- it is not skipped
here (D2 = yes). The equation is host-only (no belief companion, h-vector, PV literal or Tier-3
obligation reads it -- spec sec0 "Readers"), so no h-vector, no dyn_ols and no cherrypick-list edit is
needed: AU_YH_INC_AGG/AU_YH_DIS_REP are ALREADY named in fiscal.m's f7names cherrypick table (no new
equation name is introduced by this row). No parameter is added, changed or removed -- au_w_sav_l/t/p
keep their PORT provenance and values untouched.

T0 (research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e1_t0.m / .txt, already run on this session, blob
ebd983ad09be) read BUILD: K-J/K-C/K-NEG all pass; the no-shock max 0.7265*J (3.745e-4) exceeds the
spec's PRE-FIXED bar (1e-4) so the BUILD branch of the rule governs (Amendment 1 disclosure -- the
rule, not the P0 guess, decides). Amendment 1's second point recalibrates the CONTROL C-E1 arm-L bar
(> 1e-3) against a MEASURED history max of 1.255e-2 (12.5x margin), not inventory prose -- the bar
below is unchanged (1e-3) since the spec's own text (sec1 E6) already carries that number; only the
DOCUMENTED expectation moves (P1, see the spec's Amendment 1 point 2), which this script does not
encode (P1 is a pilot-log reading, not a static assertion).

Controls implemented (fiscal.m, CONTROL C-E1, inserted before f7_win): the NaN-outside/finite-inside
history mask, the Jensen inequality (>= -1e-15, fails only on a sign/share error), arm L (history max
> 1e-3, fires on an unpatched E4 where the .m recursion was left on the old linear law while .mod
moved to the exact form), and the common-move homogeneity check (log Sum sigma*exp(c) == c to 1e-14).
The same summary line is ALSO written into fiscal_block_report.txt (the fid this file already opens
at STEP E for its other report lines), next to the existing STEP F "Window .../Worst |diff|" report
line -- fid is opened well after C-E1 runs (STEP F precedes it in the file), so C-E1's own numbers
(e1J, e1r, q0, f7t1, wsum) are read again there rather than re-computed.

E3 restates the [H13] header comment (a supersession note, not a deletion) directly under the
existing "component (production's Ricardian netting). IDENTITY." line; it names no Check-T claim
phrase (this script also scans every NEW string literal it writes for the CLASS_D-style absence/
reader/exogeneity phrases dd_twin/aux/check_twin_claims.py polices, and refuses to write if one
appears -- belt-and-braces, since none of E1-E6's text is a structural claim of that kind).

CHECK C-LIVE-SRC (post-edit, MATLAB-free): a static substitute for the spec's full C-LIVE (sec3
item 5, which reads Dynare's re-serialised consumption_joint.mod and needs build_joint.m/aggregate.m
-- MATLAB, not run by this script per instruction). This script instead re-reads the EDITED
fiscal.mod block source directly and asserts the AU_YH_INC_AGG equation contains `log(` and each of
`exp(AU_WT_H_REAL_GAP)`, `exp(AU_TR_H_REAL_GAP - AU_TR_H_FISC)`, `exp(AU_PROP_H_REAL_GAP)` exactly
once. The joint-model-level C-LIVE (order-independent token counts on the compiled
consumption_joint.mod, Amendment 1 point 1) still needs its own MATLAB build/compile pass and is NOT
performed here.

NOT BUILT HERE: E0 (Tier 0) already exists and has already been run this session (nl4_e1_t0.m/.txt,
BUILD verdict) -- this script does not regenerate it. Option B (sec5 D1, launch-quarter data shares)
is explicitly not built (D1 = A). The pre-pilot evidence snapshot (spec sec1, "Evidence": every
simulation/estimation/*/parameter-values.inc and the block reports into evidence_E1/pre/, plus
nl_baseline_snap) and make_coverage_inventory.py's regeneration (Check C S1 will fail after the build
until this hand act runs, Amendment 1's third disclosure) are both battery-time hand acts, not part
of this apply script, on the apply_NL5D1.py/apply_NL6C1b.py precedent (those scripts do not run
evidence snapshots or coverage regeneration either).

Usage: python3 apply_NL4E1.py [--root <dd_twin dir>]"""
import pathlib, re, sys

R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
if '--root' in sys.argv:
    R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW NL4-E1'

# ⚠ Check-T-style claim phrases (dd_twin/aux/check_twin_claims.py CLASS_D_PHRASES and neighbours):
# refuse to write any NEW text that contains one of these. Applied to every `new` string below.
CLAIM_PHRASE_RE = re.compile(
    r'\bhas\s+no\b|\bhad\s+no\b|\bno\s+reader\b|\bnothing\s+(?:reads|drives|feeds)\b|'
    r'\bnot\s+wired\b|\bis\s+absent\b|\bcannot\s+reach\b|\bnever\s+moves\b|'
    r'\bis\s+exogenous\b|\bown\s+residual\b|\bresidual\s+alone\b|\bthere\s+is\s+no\b',
    re.I)


def scan_claims(text, where):
    m = CLAIM_PHRASE_RE.search(text)
    if m:
        sys.exit(f"apply_NL4E1: {where}: new text carries a Check-T claim phrase ({m.group(0)!r}) -- refused")


def edit(rel, pairs):
    p = R / rel
    t = p.read_text()
    if SENT in t:
        sys.exit(f'apply_NL4E1: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        scan_claims(new, f'{rel} ({what})')
        n = t.count(old)
        if n != n_exp:
            sys.exit(f'apply_NL4E1: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t)
    print(f'apply_NL4E1: edited {rel} ({len(pairs)} anchors)')


# ==================================================================================================
# E1-E3: dd_twin/blocks/fiscal.mod -- AU_YH_INC_AGG's exact form (E1), AU_YH_DIS_REP's matching exact
# form (E2, D2 = yes), and the [H13] header supersession note (E3).
# ==================================================================================================
E1_OLD = (
    "  AU_YH_INC_AGG = (au_w_sav_l*AU_WT_H_REAL_GAP\n"
    "                 + au_w_sav_t*(AU_TR_H_REAL_GAP - AU_TR_H_FISC)\n"
    "                 + au_w_sav_p*AU_PROP_H_REAL_GAP)/(au_w_sav_l + au_w_sav_t + au_w_sav_p);\n"
)
E1_NEW = (
    "  AU_YH_INC_AGG = log((au_w_sav_l*exp(AU_WT_H_REAL_GAP)\n"
    "                     + au_w_sav_t*exp(AU_TR_H_REAL_GAP - AU_TR_H_FISC)\n"
    "                     + au_w_sav_p*exp(AU_PROP_H_REAL_GAP))/(au_w_sav_l + au_w_sav_t + au_w_sav_p));\n"
)
E2_OLD = (
    "  AU_YH_DIS_REP = AU_YH_INC_AGG\n"
    "                + au_w_sav_t*AU_TR_H_FISC/(au_w_sav_l + au_w_sav_t + au_w_sav_p)\n"
    "                - AU_TAU_PAYG_GAP;\n"
)
E2_NEW = (
    "  AU_YH_DIS_REP = log(exp(AU_YH_INC_AGG) + au_w_sav_t*(exp(AU_TR_H_REAL_GAP) - exp(AU_TR_H_REAL_GAP - AU_TR_H_FISC))\n"
    "                      /(au_w_sav_l + au_w_sav_t + au_w_sav_p))\n"
    "                - AU_TAU_PAYG_GAP;\n"
)
E3_OLD = "  // component (production's Ricardian netting). IDENTITY.\n"
E3_NEW = (
    "  // component (production's Ricardian netting). IDENTITY.\n"
    "  // " + SENT + ": the EXACT log of the share-weighted levels sum; production's weighted average\n"
    "  // is its first-order form. A common move passes 1:1 in both.\n"
)
edit('blocks/fiscal.mod', [
    (E1_OLD, E1_NEW, 1, 'AU_YH_INC_AGG exact-levels-sum law'),
    (E2_OLD, E2_NEW, 1, 'AU_YH_DIS_REP matching exact form (D2 = yes)'),
    (E3_OLD, E3_NEW, 1, '[H13] header supersession note'),
])

# ==================================================================================================
# E4-E6: dd_twin/blocks/fiscal.m -- yhi(t)'s exact law (E4, must equal E1's law -- CONTROL C-E1's
# "history" check), yhd(t)'s matching exact law (E5, must equal E2), and CONTROL C-E1 itself (E6),
# inserted before the anchor that follows STEP F's household chain loop.
# ==================================================================================================
E4_OLD = (
    "    yhi(t)  = (pval('au_w_sav_l')*wth(t) + pval('au_w_sav_t')*(trh(t) - trH(t)) ...\n"
    "             + pval('au_w_sav_p')*prh(t))/wsum;\n"
)
E4_NEW = (
    "    yhi(t)  = log((pval('au_w_sav_l')*exp(wth(t)) + pval('au_w_sav_t')*exp(trh(t) - trH(t)) ...\n"
    "             + pval('au_w_sav_p')*exp(prh(t)))/wsum);   % " + SENT + ": law = history\n"
)
E5_OLD = "    yhd(t)  = yhi(t) + pval('au_w_sav_t')*trH(t)/wsum - E2.AU_TAU_PAYG_GAP(t);\n"
E5_NEW = (
    "    yhd(t)  = log(exp(yhi(t)) + pval('au_w_sav_t')*(exp(trh(t)) - exp(trh(t) - trH(t)))/wsum) - E2.AU_TAU_PAYG_GAP(t);   % "
    + SENT + "\n"
)
C_E1_BLOCK = (
    "% " + SENT + " CONTROL C-E1 -- the exact aggregate against its retired first-order law, WHOLE series.\n"
    "e1w = [pval('au_w_sav_l') pval('au_w_sav_t') pval('au_w_sav_p')]/wsum;\n"
    "e1x = [wth, trh - trH, prh]; e1lin = e1x*e1w';          % retired linear law: controls only, never saved\n"
    "e1J = yhi - e1lin; e1r = (q0+1:f7t1)';\n"
    "assert(all(isnan(yhi([1:q0-1, f7t1+1:nT]))) && all(isfinite(yhi(q0:f7t1))), 'fiscal NL4-E1 C-E1: history not NaN outside its window / finite inside');\n"
    "assert(all(e1J(e1r) >= -1e-15), 'fiscal NL4-E1 C-E1: Jensen violated -- a share or sign is wrong');\n"
    "assert(max(e1J(e1r)) > 1e-3, 'fiscal NL4-E1 C-E1 arm L: the history equals the retired linear law -- the exact form did not land');\n"
    "assert(abs(log(exp([0.1 0.1 0.1])*e1w') - 0.1) < 1e-14, 'fiscal NL4-E1 C-E1: common move not 1:1');\n"
    "fprintf('fiscal NL4-E1 C-E1: exact-minus-linear on history max %.4e at %s, launch %.4e\\n', max(e1J(e1r)), ...\n"
    "    char(dbase.dates(q0 + find(e1J(e1r) == max(e1J(e1r)), 1))), e1J(f7t1));\n"
)
E6_OLD = "f7_win = sprintf('%s..%s', char(dbase.dates(f7t0)), char(dbase.dates(f7t1)));\n"
E6_NEW = C_E1_BLOCK + E6_OLD

# The same C-E1 summary line, written into fiscal_block_report.txt via the fid this file already
# opens (STEP E's fid, line ~1016) -- next to STEP F's existing "Window .../Worst |diff|" report
# line, which fid-writes AFTER C-E1 has already run (C-E1 sits inside STEP F, well before fid opens).
FID_OLD = "fprintf(fid, 'Window %s. Worst |diff| on %d ported values: %.3e on %s\\n', f7_win, size(f7map,1), f7worst, f7worstname);\n"
FID_NEW = (
    FID_OLD +
    "fprintf(fid, '" + SENT + " CONTROL C-E1: exact-minus-linear on history max %.4e at %s, launch %.4e\\n', "
    "max(e1J(e1r)), char(dbase.dates(q0 + find(e1J(e1r) == max(e1J(e1r)), 1))), e1J(f7t1));\n"
)

edit('blocks/fiscal.m', [
    (E4_OLD, E4_NEW, 1, 'yhi(t) exact-levels-sum law'),
    (E5_OLD, E5_NEW, 1, 'yhd(t) matching exact law (D2 = yes)'),
    (E6_OLD, E6_NEW, 1, 'CONTROL C-E1 insertion'),
    (FID_OLD, FID_NEW, 1, 'CONTROL C-E1 line into fiscal_block_report.txt'),
])


# ==================================================================================================
# CHECK C-LIVE-SRC (post-edit, MATLAB-free): the AU_YH_INC_AGG equation in the just-edited
# fiscal.mod carries log( and each of the three exp(...) legs exactly once. A static substitute for
# the spec's joint-model-level C-LIVE (which needs a MATLAB build/compile pass, not run here).
# ==================================================================================================
def check_live_src():
    text = (R / 'blocks/fiscal.mod').read_text()
    m = re.search(r"\[name='AU_YH_INC_AGG'\](.*?;)", text, re.S)
    if not m:
        sys.exit('apply_NL4E1: C-LIVE-SRC: AU_YH_INC_AGG equation not found in fiscal.mod')
    eq = m.group(1)
    for tok in ('log(', 'exp(AU_WT_H_REAL_GAP)', 'exp(AU_TR_H_REAL_GAP - AU_TR_H_FISC)', 'exp(AU_PROP_H_REAL_GAP)'):
        n = eq.count(tok)
        if n != 1:
            sys.exit(f'apply_NL4E1: C-LIVE-SRC FAILED: {tok!r} occurs {n} times in the AU_YH_INC_AGG '
                      f'equation (fiscal.mod), expected exactly 1')
    print('apply_NL4E1: C-LIVE-SRC PASSED: fiscal.mod AU_YH_INC_AGG equation carries log(/exp(...) exactly once each')


check_live_src()

print('apply_NL4E1: done')
print('apply_NL4E1: NOT BUILT HERE: E0 (already run, nl4_e1_t0.m/.txt, BUILD verdict on blob ebd983ad09be);')
print('  Option B (sec5 D1, launch-quarter data shares -- D1 = A, production''s normalised w_sav); the')
print('  pre-pilot evidence_E1/pre/ snapshot + nl_baseline_snap; make_coverage_inventory.py regeneration')
print('  (Check C S1 will fail after this build until that hand act runs, Amendment 1 point 3) -- all')
print('  battery-time hand acts, not this script''s concern.')
