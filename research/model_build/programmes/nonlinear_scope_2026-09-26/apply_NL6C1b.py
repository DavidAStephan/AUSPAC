#!/usr/bin/env python3
"""apply_NL6C1b.py -- ROW NL6-C1b: the EXACT target-relative trade balance (specs/SPEC_NL6-C.md
§1 C1b, precedence: §6 the verifier read AMENDS §1 and is authoritative where the two differ).

AU_TB_GAP (financial.mod, [H5]) moves off the LINEAR form
    100*(-au_w_x*AU_X_GAP + au_w_m*(AU_M_O - log(AU_M))) + au_w_x_res*au_w_x*100*(AU_PCOM_L - AU_PCOM_BAR)
onto the EXACT form
    100*(AU_SHE_X*(1 - exp(AU_X_GAP)) - AU_SHE_M*(1 - exp(AU_M_O - log(AU_M))))
    + 100*au_w_x_res*AU_SHE_X*exp(AU_X_GAP)*(1 - exp(AU_PCOM_BAR - AU_PCOM_L))
built on AU_SHE_X / AU_SHE_M, the nominal export/import shares of GDP.

⚠ CORRECTED (verifier read, after the first cut of this script): AU_SHE_X/AU_SHE_M are declared `varexo`
("foreign read") in financial.mod because financial.mod compiles STANDALONE and has no equation for them
itself -- but that is a BLOCK-LOCAL fact, not a joint-model one. At the JOINT-MODEL level BOTH already have
a real law today, identities/model.inc: `AU_SHE_X = AU_EN_X/AU_YEN`, `AU_SHE_M = AU_EN_M/AU_YEN` (cherrypicked
from simulation/identities), and AU_YEN itself has its own identity there too (`AU_YEN = (AU_EN_C+...+AU_EN_X
-AU_EN_M)*AU_YER/(...)`). Dynare's own `aggregate.m` (the function build_joint.m calls to merge cherrypicked
blocks) makes any name that is the LHS of an equation ANYWHERE in the merged model ENDOGENOUS, overriding any
individual block's local varexo declaration of the same name (aggregate.m ~line 236-252: build the union of
declared endogenous across all blocks, move any that are not an equation's LHS into the exogenous list, THEN
remove from the exogenous list every name that IS an equation's LHS somewhere -- so a block-local varexo for a
name the identities layer defines is silently promoted). This is the SAME PRE-FISCAL-layer-pass object class as
AU_YEN's own varexo declaration in fiscal.mod:204 -- a NECESSARY block-local fiction, not a claim that the joint
model treats them as exogenous data. Not previously true within financial.mod itself (SPEC_NL6-C.md §6.4/C-NL6-8:
"the FIRST such foreign read inside financial.mod", still correct as a BLOCK-LOCAL statement; C-NL6-8's cold-dbase
pilot is still the right test, since financial.m's own MATLAB code must never need their HISTORY -- verified, see
below). It linearises to the old form at zero gaps (SHE_X=w_x, SHE_M=w_m) and stays target-relative (SS 0), so
NFA stays bounded. res_AU_TB_GAP is UNCHANGED (still the third line of the equation, untouched by this row's two
edited lines) -- CONTROL C-NL6-6 (TB_GAP residual identically zero on the forward projection) is unaffected by
construction.

DISCLOSED (SPEC_NL6-C.md §1 C1b, §6.4): au_w_x_res = 0.515788 (a volume share) against the export deflator's
0.68 commodity weight (AU_P_X_STAR_L, prices.mod); AU_SHE_X/AU_SHE_M at launch (0.248496/0.228673) against
au_w_x/au_w_m (0.25/0.23) is a -0.6% share rescale, not an exact linearisation; AU_X_GAP at launch is 0.01816
(history is not gap-zero -- ruling R36 zeroes AU_TB_GAP itself, by fiat, not AU_X_GAP), so the second-order
launch difference from the old law is ~0.004 pp.

NO PARAMETER-VALUE CHANGE (SPEC_NL6-C.md §1 C1b: "No parameter change"), but au_w_m the DECLARATION is removed:
au_w_x and au_w_x_res keep their declarations, placeholders and VALUES untouched, and stay read in financial.mod
(au_w_x in AU_GNI_GAP, unchanged by this row; au_w_x_res in the new TB_GAP law). au_w_m does not: its only
equation-level use in financial.mod was the OLD linear TB_GAP law this row replaces, and nothing else in this
file reads it. ⚠ CORRECTED (verifier read): the first cut of this script relied on
auspac/aux/check_auspac_structure.py's CHECK X-S2 (per-block-file, Dynare's question -- does an EQUATION read
it?) reporting UNREAD unchanged at 0 after the edit, and left au_w_m declared. That reliance was WRONG: X-S2
strips `var`/`varexo`/`parameters` declaration-LIST blocks only, not a parameter's own placeholder-assignment
line ("au_w_m = 0.23;"), so that line's own left-hand side counts as a "use" under its regex -- the guard
cannot in practice see a parameter whose ONLY remaining reference is its own placeholder. Checked, not assumed:
supply.mod DOES declare and value its own independent au_w_m (supply.mod:334/401, `au_w_m = 0.23`), read live
by three of its own equations (AU_Q_DIV_L family, supply.mod:855/1203/1342), and nothing in supply.m ever
overwrites it via set_param_value -- so it is a genuinely separate parameter object from financial's, the
au_pcom_norm multi-block declaration pattern this codebase already uses three times over (au_pcom_norm itself,
au_i_ss, au_g_y). Its calibrated value (0.23) is bit-identical to production's own w_m (model_object.json) and
to financial's former cherrypicked value, and Dynare's aggregate.m REQUIRES same-named cross-block parameter
values to match (errors otherwise: aggregate.m's pArray dedup, "More than one assigment for parameter %s with
different values"), so removing financial's now-genuinely-dead copy changes NOTHING the joint model compiles
to. au_w_m's declaration and placeholder are therefore REMOVED from financial.mod (not left dead), and
financial.m's C-37a (ROW 3.7) r37map is amended in the same edit to stop porting it (it would otherwise call
set_param_value/pval on a name no longer declared in the compiled standalone financial model, which errors).
au_w_x and au_w_x_res were checked the SAME way and are genuinely still read in financial.mod (above), so
neither is touched; both also have independent copies elsewhere (supply.mod: au_w_x/au_w_x_res; exports.mod:
au_w_x_res) which is unaffected either way.

coverage_map_pin.txt:788 (tb_gap): relation STAYS PARTIAL -- the import-gap composite leg that row already
named (production splits w_m_ne*m_ne_gap + w_m_e*m_e_gap; the auspac reads one composite AU_M_O - log(AU_M)) is
UNCHANGED by this row -- and gains an NL6 note (the NL1-A1 / R105 precedent: prepend, mark the superseded
clause inline, never delete). NOTE: SPEC_NL6-C.md's own §1 C1b text says "keep PORT and add an NL6 note" but
the LIVE entry at :788 is PARTIAL, not PORT (verified: `grep -n '^tb_gap ' auspac/aux/coverage_map_pin.txt`)
-- read as the author's shorthand for "keep [the existing relation] and add a note" (C1c's own :789-790 rows
really are PORT), not as a licence to reclassify tb_gap; the reason for PARTIAL is untouched by this row, so
reclassifying it would be an unjustified edit. Flagged for the principal in the BUILD REPORT.

probes/w37_nfa_probe.m gets a [superseded, ROW NL6-C1b/C1c] header line (SPEC_NL6-C.md §6.3(i)): its part (A)
CONTROL C2 re-derives the OLD linear AU_TB_GAP/AU_INC_OUT_GAP/AU_NFA_GDP laws in deviation form and checks them
against the compiled paths to 1e-10; since this row the compiled AU_TB_GAP is the EXACT form and C2's algebra
is not updated (the probe is in no runner -- SPEC_NL6-C.md's own finding). Header only; the algebra at line
~68 is left as a dated historical record, per this repo's own [superseded] convention (restate, never delete).

Usage: python3 apply_NL6C1b.py [--root <auspac dir>]"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'auspac'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW NL6-C1b'


def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_NL6C1b: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_NL6C1b: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_NL6C1b: edited {rel} ({len(pairs)} anchors)')


# ==================================================================================================
# F1-F5: auspac/blocks/financial.mod -- the [H5] prose supersession, the AU_SHE_X/AU_SHE_M varexo
# declarations, the AU_TB_GAP law itself (two of its three lines; res_AU_TB_GAP, the third line, is
# untouched), and au_w_m's declaration + placeholder REMOVAL (verifier read: genuinely dead here).
# ==================================================================================================
H5_OLD = (
    "  // [H5] ⭑⭑⭑ LADDER ROW 3.7 (2026-09-12; rulings R32/R36): PRODUCTION'S NFA BLOCK, au_pac.mod:2934-2938, the stock\n"
    "  // the FEER leg of AU_S_GAP reads. Every bridge visible:\n"
    "  //   x_gap, m_gap, q_m_gap FRACTION both sides. AU_X_GAP = AU_X_O - log(AU_X) is production's ln_x_eq - ln_x_level;\n"
    "  //   the auspac's ONE import equation's gap AU_M_O - log(AU_M) stands for production's w_m_ne*m_ne_gap +\n"
    "  //   w_m_e*m_e_gap (w_m_ne + w_m_e = 1, asserted in financial.m) -- an AGGREGATION, disclosed.\n"
    "  //   pcom PERCENT in production, a raw log level here: x100 and the au_pcom_norm normalisation ([H4]'s class).\n"
    "  //   s_gap FRACTION in production, AU_S_GAP PERCENT here: production's 100*(s_gap - s_gap(-1)) IS\n"
    "  //   AU_S_GAP - AU_S_GAP(-1), so no bridge is left to write on the revaluation term.\n"
    "  //   nfa_gdp_ss = 0 (asserted), so production's -theta_nfa*(nfa_gdp(-1) - nfa_gdp_ss) is -au_theta_nfa*AU_NFA_GDP(-1).\n"
    "  // One residual per law (production has none): the histories are the gap-zero construction of ruling R36, so each\n"
    "  // residual is solved by calibrateresiduals on history and is zero on every forward path.\n"
)
H5_NEW = (
    "  // [H5] ⭑⭑⭑ LADDER ROW 3.7 (2026-09-12; rulings R32/R36) [superseded in part, " + SENT + " (2026-09-26,\n"
    "  // SPEC_NL6-C.md): AU_TB_GAP's bridge description two paragraphs down described the OLD LINEAR form\n"
    "  // (-au_w_x*AU_X_GAP + au_w_m*(...)) + au_w_x_res*au_w_x*100*(AU_PCOM_L - AU_PCOM_BAR). See the new\n"
    "  // paragraph below for the EXACT form that replaces it. AU_INC_OUT_GAP and AU_NFA_GDP two equations down\n"
    "  // are UNCHANGED by this row and this header still describes them.]: PRODUCTION'S NFA BLOCK, au_pac.mod:2934-2938, the stock\n"
    "  // the FEER leg of AU_S_GAP reads. Every bridge visible:\n"
    "  //   x_gap, m_gap, q_m_gap FRACTION both sides. AU_X_GAP = AU_X_O - log(AU_X) is production's ln_x_eq - ln_x_level;\n"
    "  //   the auspac's ONE import equation's gap AU_M_O - log(AU_M) stands for production's w_m_ne*m_ne_gap +\n"
    "  //   w_m_e*m_e_gap (w_m_ne + w_m_e = 1, asserted in financial.m) -- an AGGREGATION, disclosed.\n"
    "  //   pcom PERCENT in production, a raw log level here: x100 and the au_pcom_norm normalisation ([H4]'s class).\n"
    "  //   s_gap FRACTION in production, AU_S_GAP PERCENT here: production's 100*(s_gap - s_gap(-1)) IS\n"
    "  //   AU_S_GAP - AU_S_GAP(-1), so no bridge is left to write on the revaluation term.\n"
    "  //   nfa_gdp_ss = 0 (asserted), so production's -theta_nfa*(nfa_gdp(-1) - nfa_gdp_ss) is -au_theta_nfa*AU_NFA_GDP(-1).\n"
    "  // One residual per law (production has none): the histories are the gap-zero construction of ruling R36, so each\n"
    "  // residual is solved by calibrateresiduals on history and is zero on every forward path.\n"
    "  //\n"
    "  // ⭐ " + SENT + " (2026-09-26, SPEC_NL6-C.md): AU_TB_GAP moves onto the EXACT target-relative form built on\n"
    "  // AU_SHE_X/AU_SHE_M, declared varexo below because financial.mod's OWN equations never define them (a BLOCK-\n"
    "  // LOCAL fact only -- the AU_YEN precedent, fiscal.mod:204, but the FIRST such read INSIDE financial.mod: no\n"
    "  // in-file precedent, SPEC_NL6-C.md sec6.4/C-NL6-8 names this and the cold-dbase pilot is the test). AT THE\n"
    "  // JOINT-MODEL LEVEL both are ALREADY endogenous today via identities/model.inc (AU_SHE_X=AU_EN_X/AU_YEN,\n"
    "  // AU_SHE_M=AU_EN_M/AU_YEN, AU_YEN its own identity there too) -- Dynare's aggregate.m promotes any name\n"
    "  // that is an equation's LHS anywhere in the merged model to endogenous, overriding a block-local varexo of\n"
    "  // the same name. So this row reads GENUINELY LIVE, model-determined objects, not static data. It linearises\n"
    "  // to the OLD form above at zero gaps (SHE_X=au_w_x, SHE_M=au_w_m) and stays target-relative (SS 0), so NFA\n"
    "  // stays bounded. DISCLOSED: (i) AU_SHE_X/AU_SHE_M at launch are 0.248496/0.228673 against au_w_x/au_w_m's\n"
    "  // 0.25/0.23 -- a -0.6% share rescale, not an exact linearisation; (ii) AU_X_GAP at launch is 0.01816\n"
    "  // (history is not gap-zero; ruling R36 zeroes AU_TB_GAP itself, by fiat), so the second-order launch\n"
    "  // difference from the old law is ~0.004 pp; (iii) au_w_x_res = 0.515788 (a volume share) is disclosed\n"
    "  // against the export deflator's 0.68 commodity weight (AU_P_X_STAR_L, prices.mod) -- UNCHANGED from the\n"
    "  // old law. au_w_x (still read below, AU_GNI_GAP) and au_w_x_res (read in the new law) stay declared and\n"
    "  // live here. au_w_m does NOT: its only equation in THIS file was the old law above, and it is REMOVED\n"
    "  // (declaration and placeholder both, below) rather than left dead -- supply.mod carries its OWN\n"
    "  // independently-declared au_w_m (CALIBRATED 0.23, identical to production's w_m and to financial's own\n"
    "  // former cherrypicked value, so removing this copy changes nothing the joint model compiles to; the\n"
    "  // au_pcom_norm multi-block declaration pattern, one name declared and valued separately in two blocks).\n"
    "  // financial.m's C-37a (ROW 3.7) r37map is amended in the same edit to stop porting it.\n"
)
edit('blocks/financial.mod', [
    (H5_OLD, H5_NEW, 1, '[H5] prose supersession'),
    ("AU_QM_GAP\nres_AU_TB_GAP\n",
     "AU_QM_GAP\n"
     "AU_SHE_X               // " + SENT + ": nominal export share of GDP -- varexo HERE only because financial.mod's\n"
     "                       // OWN equations never define it (the AU_YEN precedent, fiscal.mod:204); identities/model.inc\n"
     "                       // ALREADY carries AU_SHE_X=AU_EN_X/AU_YEN, so aggregate.m makes it ENDOGENOUS at the\n"
     "                       // joint-model level regardless of this declaration. The FIRST such block-local read\n"
     "                       // inside financial.mod itself (SPEC_NL6-C.md sec6.4/C-NL6-8)\n"
     "AU_SHE_M               // " + SENT + ": nominal import share of GDP -- ditto (identities/model.inc's own\n"
     "                       // AU_SHE_M=AU_EN_M/AU_YEN)\n"
     "res_AU_TB_GAP\n",
     1, 'AU_SHE_X/AU_SHE_M varexo declarations (block-local; both already endogenous at the joint-model level)'),
    ("  AU_TB_GAP = 100*(-au_w_x*AU_X_GAP + au_w_m*(AU_M_O - log(AU_M)))\n"
     "            + au_w_x_res*au_w_x*100*(AU_PCOM_L - AU_PCOM_BAR)\n",
     "  AU_TB_GAP = 100*(AU_SHE_X*(1 - exp(AU_X_GAP)) - AU_SHE_M*(1 - exp(AU_M_O - log(AU_M))))   // " + SENT + ": EXACT form\n"
     "            + 100*au_w_x_res*AU_SHE_X*exp(AU_X_GAP)*(1 - exp(AU_PCOM_BAR - AU_PCOM_L))\n",
     1, 'AU_TB_GAP law (res_AU_TB_GAP, the third line, is untouched)'),
    # ---- F3: au_w_m is now genuinely dead in THIS file (verifier read, after check_auspac_structure.py's X-S2
    # blind spot was named): its only equation-level use was the OLD TB_GAP law just replaced, and nothing else
    # in financial.mod reads it. REMOVED (declaration + placeholder), not left dead, the REVISION-1/apply_NL5D3.py
    # precedent (four names removed there rather than zeroed). Checked, not assumed: supply.mod declares its OWN
    # independent au_w_m (supply.mod:334/401, CALIBRATED 0.23, read live at supply.mod:855/1203/1342) and NOTHING
    # in supply.m ever calls set_param_value on it, so it is untouched by this row; that value is bit-identical to
    # production's own w_m (model_object.json: 0.23) and to financial's former cherrypicked value, and Dynare's
    # own aggregate.m REQUIRES same-named cross-block parameter values to match (errors otherwise) -- so the
    # compiled joint model's au_w_m is completely unaffected by removing financial's copy.
    ("au_s_nfa au_nfa_reval au_w_x au_w_m au_w_x_res\n",
     "au_s_nfa au_nfa_reval au_w_x au_w_x_res   // " + SENT + ": au_w_m REMOVED here -- no equation in this file\n"
     "                                          // reads it any more (the old TB_GAP law, just replaced); supply.mod\n"
     "                                          // keeps its own independent copy (CALIBRATED 0.23), untouched\n",
     1, 'au_w_m declaration removal'),
    ("au_s_nfa = 0.0001899; au_nfa_reval = 0.45; au_w_x = 0.25; au_w_m = 0.23; au_w_x_res = 0.515788;\n",
     "au_s_nfa = 0.0001899; au_nfa_reval = 0.45; au_w_x = 0.25; au_w_x_res = 0.515788;   // " + SENT + ": au_w_m\n"
     "  // placeholder REMOVED here (declaration removed above)\n",
     1, 'au_w_m placeholder removal'),
])

# ==================================================================================================
# F6: auspac/blocks/financial.m -- C-37a (ROW 3.7) r37map stops porting au_w_m, which no longer
# exists as a declared parameter of financial.mod after the edit above (set_param_value/pval on a
# name absent from the compiled standalone financial model would error).
# ==================================================================================================
edit('blocks/financial.m', [
    ("r37map = {'w_x','au_w_x'; 'w_m','au_w_m'; 'w_x_res','au_w_x_res'; 'nfa_reval','au_nfa_reval'};\n",
     "r37map = {'w_x','au_w_x'; 'w_x_res','au_w_x_res'; 'nfa_reval','au_nfa_reval'};   % " + SENT + ": the\n"
     "    % 'w_m','au_w_m' row is REMOVED -- au_w_m no longer exists as a declared parameter of financial.mod\n"
     "    % (this row's TB_GAP law reads AU_SHE_X/AU_SHE_M, not au_w_m/au_w_x). supply.mod carries its OWN\n"
     "    % independent au_w_m (CALIBRATED 0.23, matching production's w_m exactly), untouched by this row.\n",
     1, 'C-37a r37map: stop porting au_w_m'),
])

# ==================================================================================================
# F7: auspac/aux/coverage_map_pin.txt:788 (tb_gap) -- NL6 note, relation STAYS PARTIAL (see the
# module docstring above for why "keep PORT" in SPEC_NL6-C.md's own text is read as shorthand here).
# ==================================================================================================
edit('aux/coverage_map_pin.txt', [
    ("tb_gap | AU_TB_GAP | PARTIAL | au_pac.mod:2934. ⭐ BUILT by dd-form ROW N2.1 (2026-09-19, register §1.-472); "
     "this row read ABSENT/DEFERRED until 2026-09-21 (§1.-507). Same form and weights: "
     "100*(-w_x*x_gap + w_m*m_gap) + w_x_res*w_x*pcom_gap. ⛔ PARTIAL, leg named: production splits the import gap "
     "w_m_ne*m_ne_gap + w_m_e*m_e_gap; the auspac reads the COMPOSITE AU_M_O - log(AU_M), because it has no "
     "energy-import VOLUME (the m_e rows below, DATA).\n",
     "tb_gap | AU_TB_GAP | PARTIAL | au_pac.mod:2934. ⭐ BUILT by dd-form ROW N2.1 (2026-09-19, register §1.-472); "
     "this row read ABSENT/DEFERRED until 2026-09-21 (§1.-507). " + SENT + " (2026-09-26, SPEC_NL6-C.md, the "
     "NL1-A1 precedent): AU_TB_GAP moved off the linear form onto the EXACT target-relative form "
     "100*(SHE_X*(1-exp(x_gap)) - SHE_M*(1-exp(m_gap))) + 100*w_x_res*SHE_X*exp(x_gap)*(1-exp(pcom_bar-pcom_level)), "
     "which linearises to the form below at zero gaps (SHE_X=w_x, SHE_M=w_m); relation STAYS PARTIAL, unaffected "
     "by this row -- the leg named below is untouched. [superseded, " + SENT + ": the compiled equation is no "
     "longer this form] Same form and weights: "
     "100*(-w_x*x_gap + w_m*m_gap) + w_x_res*w_x*pcom_gap. ⛔ PARTIAL, leg named: production splits the import gap "
     "w_m_ne*m_ne_gap + w_m_e*m_e_gap; the auspac reads the COMPOSITE AU_M_O - log(AU_M), because it has no "
     "energy-import VOLUME (the m_e rows below, DATA).\n",
     1, 'tb_gap NL6 note'),
])

# ==================================================================================================
# F8: auspac/probes/w37_nfa_probe.m -- [superseded] header line (SPEC_NL6-C.md §6.3(i)). Header
# only; the algebra at line ~68 is left as a dated historical record, per this repo's own
# [superseded] convention.
# ==================================================================================================
edit('probes/w37_nfa_probe.m', [
    ("% w37_nfa_probe -- ladder row 3.7 (research/model_build/dd_twin_port/lean/ROW_3.7.md; rulings R32, R35, R36): production's NFA block and its\n",
     "% w37_nfa_probe -- ladder row 3.7 (research/model_build/dd_twin_port/lean/ROW_3.7.md; rulings R32, R35, R36): production's NFA block and its\n"
     "% [superseded, " + SENT + "/NL6-C1c (2026-09-26, SPEC_NL6-C.md sec6.3(i))]: part (A)'s CONTROL C2 below (line\n"
     "% ~68) re-derives AU_TB_GAP/AU_INC_OUT_GAP/AU_NFA_GDP's OLD LINEAR laws in deviation form and checks them\n"
     "% against the compiled paths to 1e-10. Since this row the compiled AU_TB_GAP is the EXACT SHE_X/SHE_M form;\n"
     "% C2's algebra is NOT updated here -- this probe is in no runner (SPEC_NL6-C.md's own finding). Re-derive\n"
     "% before trusting C2's number again.\n",
     1, 'w37_nfa_probe.m header supersession'),
])

print('apply_NL6C1b: done')
print('apply_NL6C1b: au_w_m REMOVED from financial.mod (declaration + placeholder) and from financial.m''s C-37a')
print('  r37map -- verifier read: genuinely dead in this file after the edit, check_auspac_structure.py X-S2 misses')
print('  it (a blind spot, disclosed, not relied on). supply.mod keeps its own independent, CALIBRATED copy.')
print('apply_NL6C1b: NOT BUILT HERE: C1c (exact NFA/GDP dilution), C2 (reconciliation instrument), C1a (R103 (C):')
print('  not built). The C-NL6-4 joint-side counts (AU_YEN(-1)/AU_YEN, AU_NFA_GDP(-1)*au_theta_nfa) are C1c-only')
print('  and are NOT tested by this row -- see research/model_build/programmes/nonlinear_scope_2026-09-26/nl6_c1b_controls.m for the')
print('  C1b-scoped block-side count and the TB_GAP residual/no-shock checks.')
