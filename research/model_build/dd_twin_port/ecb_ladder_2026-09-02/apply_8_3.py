#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_8_3.py -- LEDGER ROW 8.3 (2026-09-13, WORKFLOW_dd_twin_THREE_REGIME_PRODUCTION §4 Phase 8).
DERIVED from apply_3_3_rlong.py (kept unchanged as the record), re-based onto HEAD after rows 8.4
(§1.-415) and 8.2 (§1.-416) landed. research/model_build/dd_twin_port/lean/ROW_8.3.md carries the prereg. WHAT CHANGED vs 3.3:
  * R1-R11 UNCHANGED, all fourteen of those anchors dry-run against HEAD and matched exactly once.
    The SPECIFICATION is unchanged too, and was re-checked rather than assumed (the 8.2 lesson):
    AU_PV_I is now the BELIEF-CORE PV (row 8.2) -- which is exactly production's pv_i under
    PVMODE_i == 0 (au_pac.mod:2824) -- so the bracket now reads production's own object more
    faithfully than it did at L35B, not less. Every workspace input the R9 block reads (r31_pi_ss
    :347, AU_PV_I :367, r31_own :413, AU_USTP_GAP :440, AU_PI_US :461, AU_TP_GAP :789) is created
    BEFORE the h7_win anchor (:816), and dyn_ols(AU_S_GAP) runs AFTER it (:900) -- measured by grep.
  * R12 RE-ANCHORED: rows 8.4/8.2 appended to the cherrypick list; this row appends after them.
  * R13 RE-ANCHORED: 8.2's derivation re-wrote the 3.1/3.2 report header this script renamed, and
    the `simulated irf_s(1)` line it inserted after no longer exists. The row-3.3 report block now
    sits after the ROW 3.2 block, before `estimated (dyn_ols):`, and prints au_s_rlong on a value
    line tagged PORTED (L35B: Check V found au_s_rlong UNTAGGED). C16's substring sweep gains it.
  * R14 RE-ANCHORED: fragility_probe.m's ARM_A comment was restated by row 8.2.
  * R15-R19 NEW, prose only: five sites still asserting "alpha_s_rlong NOT PORTED" that 3.3 never
    reached, restated [superseded 2026-09-13, row 8.3] -- never deleted.
  * R20 NEW, dd_twin/model/build_joint_mce.m: in any FIN-ON build (the HY exhibit's), AU_RLONG_DIFF's
    AU half reads the MODEL-CONSISTENT 10-y, not the belief PV. Production's REGIME=2 branch makes
    pv_i forward (au_pac.mod:2827) and alpha_s_rlong reads i_10y_eh = pv_i + tp + cp_gap (:2833), so
    under HY the leg must read Form A's expected-path half. Substitution is EXACT and adds no lead:
    AU_PV_I -> (AU_I10Y_GAP-AU_TP_GAP-res_AU_I10Y) after Form A has rewritten AU_I10Y_GAP. Asserted
    (exactly one AU_RLONG_DIFF law, exactly one AU_PV_I token, AU_PV_I_UIP untouched) rather than
    mis-rewritten; skipped only when the joint model carries no AU_RLONG_DIFF at all (pre-8.3 block).

--- the original 3.3 docstring follows, unchanged ---
apply_3_3_rlong.py -- LADDER ROW 3.3, THE alpha_s_rlong LEG (SCRIPT 2 of
STAGE_SPEC_3_1_3_2_3_3_JOINT_v3.md). Ports production's alpha_s_rlong leg (au_pac.mod:2878, the
identical :2894 forward branch) as AU_RLONG_DIFF, a NAMED, RESIDUAL-FREE, STATIC identity read at
(-1) inside AU_S_GAP -- the AU-MINUS-US real long-rate differential built from AU_PV_I (row 3.1),
AU_TP_GAP, AU_PI_C (row 2.2) on the AU half and AU_IBAR_US/AU_USTP_GAP/AU_PI_US (M6 STAGE 5) on
the US half. cp_gap CANCELS EXACTLY (au_pac.mod:2833) and is never read; eps_10y is DROPPED
(disclosed, no certified shock is eps_10y); the two structural zeros (AU_TP_GAP, AU_USTP_GAP) are
WRITTEN OUT AND ASSERTED, not assumed. The LHS bridge sits in the coefficient (au_s_rlong =
alpha_s_rlong * S_BRIDGE = 2.00), this block's established convention (financial.mod's P65
unit-bridge paragraph), never typed on the variable.

MUST RUN AFTER apply_3_1_3_2_joint.py --apply (SCRIPT 1): every anchor below is verified against
the tree AS SCRIPT 1 LEAVES IT (R1-R4/R5/R6/R7/R8 sit in regions SCRIPT 1 does not touch and are
unchanged from the pre-stage tree; R9-R14 sit downstream of SCRIPT 1's own edits and their exact
text/line only exists once SCRIPT 1 has landed). Running this script against the tree BEFORE
SCRIPT 1 will fail its own anchor assertions loudly (by design -- no silent partial application).

Every anchor asserted EXACTLY ONCE (grep-verified against the current, SCRIPT-1-landed tree, not
assumed from the spec's guide line numbers -- those drift as earlier ladder rows accumulate).
DRY RUN by default; --apply to write. Idempotent (the apply_4a_b4b_b7.py / apply_3_1_3_2_joint.py
idiom): if the REPLACEMENT text is already present, a given edit is a no-op.

Prereg: PREREG_3_1_3_2_3_3_JOINT.md. Spec: STAGE_SPEC_3_1_3_2_3_3_JOINT_v3.md (§1 SCRIPT 2).

R7/R8/R10 RESTATE their superseded comments with `[superseded 2026-09-05, ladder row 3.3]` --
never deleted, per the driver's idiom (apply_1_9.py, PREREG_1_9_T20_TARGET_LAG.md).
"""
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
FMOD = os.path.join(REPO, 'dd_twin', 'blocks', 'financial.mod')
FM   = os.path.join(REPO, 'dd_twin', 'blocks', 'financial.m')
FRGP = os.path.join(REPO, 'dd_twin', 'probes', 'fragility_probe.m')
BJM  = os.path.join(REPO, 'dd_twin', 'model', 'build_joint_mce.m')

APPLY = '--apply' in sys.argv


def sub(s, old, new):
    # idempotent (apply_3_1_3_2_joint.py idiom, itself inherited from apply_4a_b4b_b7.py): a
    # re-run on an already-applied file is a no-op. Idempotency is tested by the ABSENCE of `old`
    # whenever `new` is empty or a strict substring of `old` (the verifier-read guard, §1.-317).
    if new == '' or (new and new in old):
        if old not in s:
            print(f'  NOOP(old absent): {old[:70]!r}')
            return s
        n = s.count(old)
        assert n == 1, f'anchor found {n} times, expected exactly once: {old[:100]!r}'
        print(f'  OK(old=1): {old[:70]!r}')
        return s.replace(old, new)
    if new in s:
        print(f'  NOOP(new present): {old[:70]!r}')
        return s
    n = s.count(old)
    assert n == 1, f'anchor found {n} times, expected exactly once: {old[:100]!r}'
    print(f'  OK(old=1): {old[:70]!r}')
    return s.replace(old, new)


fmod = open(FMOD, encoding='utf-8').read()
fm   = open(FM,   encoding='utf-8').read()
frgp = open(FRGP, encoding='utf-8').read()
bjm  = open(BJM,  encoding='utf-8').read()

n_bjm = 0
n_mod = 0
n_m = 0
n_frgp = 0

# =====================================================================================================
# ---- dd_twin/blocks/financial.mod ----------------------------------------------------------------
# =====================================================================================================

# R1 -- varexo: AU_PI_C, the FOURTH foreign read this block never declared before.
fmod = sub(fmod,
"\nAU_TAU_CIT_GAP\n",
"\nAU_TAU_CIT_GAP\n"
"AU_PI_C   // ROW 3.3: the FOURTH foreign read (prices.mod:1637). trap 35/41 -- a block compiles\n"
"          // against its OWN .mod; PILOT 7c-ii runs financial AFTER prices.\n")
n_mod += 1

# R2 -- var: AU_RLONG_DIFF declared, short comment (the exhaustive derivation sits at R6, by the
# equation itself, the AU_PV_I/AU_PV_I_UIP precedent -- A1's short comment vs A5-A7's long one).
fmod = sub(fmod,
"\nAU_CG_K\n",
"\nAU_CG_K\n"
"// ---- LADDER ROW 3.3 (2026-09-05, STAGE_SPEC_3_1_3_2_3_3_JOINT_v3.md Part F): production's\n"
"// alpha_s_rlong bracket (au_pac.mod:2878, the identical :2894 forward branch), the AU-MINUS-US\n"
"// real long-rate differential. PERCENT/q, RESIDUAL-FREE, STATIC (no own lag) -- read at (-1)\n"
"// inside AU_S_GAP below. Full derivation, the cp_gap cancellation, and the two structural\n"
"// zeros are documented at the equation itself, further down in this file.\n"
"AU_RLONG_DIFF\n")
n_mod += 1

# R3 -- parameters: au_s_rlong declared beside the row 2.4c pair.
fmod = sub(fmod,
"\nau_rho_cg\nau_rkb_cgk\n",
"\nau_rho_cg\nau_rkb_cgk\n"
"au_s_rlong\n")
n_mod += 1

# R4 -- the placeholder VALUE. ⛔ THE DECLARED VALUE MUST EQUAL THE PORTED VALUE (the A4 lesson,
# L34A): financial.m's dyn_ols for AU_S_GAP evaluates this FIXED term BEFORE port_s re-asserts it.
fmod = sub(fmod,
"au_rkb_cgk   = 0.78;      // placeholder; SET inside the OLS fixed point as (1 - ar)*(1 - delta_k)\n",
"au_rkb_cgk   = 0.78;      // placeholder; SET inside the OLS fixed point as (1 - ar)*(1 - delta_k)\n"
"au_s_rlong   = 2.00;      // PORTED = alpha_s_rlong (au_pac.mod:1245) * S_BRIDGE. \u26d4 THE DECLARED\n"
"                          // VALUE MUST EQUAL THE PORTED VALUE: financial.m's dyn_ols for AU_S_GAP\n"
"                          // evaluates this FIXED term BEFORE the port (the A4 lesson, L34A).\n")
n_mod += 1

# R5 -- AU_S_GAP gains the rlong leg, additive (the au_s_pi/au_s_tot precedent: two additive
# regressors sharing one parameter class, not a bracketed difference -- dyn_ols's parser dies on
# the bracketed form, the comment three lines below already records the class).
fmod = sub(fmod,
"  - au_s_tot*(AU_PCOM_L - AU_PCOM_BAR)\n",
"  - au_s_tot*(AU_PCOM_L - AU_PCOM_BAR)\n"
"  - au_s_rlong*AU_RLONG_DIFF(-1)\n")
n_mod += 1

# R6 -- the AU_RLONG_DIFF equation itself, the exhaustive comment (spec §1's stated order) then
# the exact equation text, byte-equal to the spec's §1 block, immediately before [name='AU_S_GAP'].
RLONG_EQ = (
"  // \u2b51\u2b51\u2b51 LADDER ROW 3.3 (2026-09-05, STAGE_SPEC_3_1_3_2_3_3_JOINT_v3.md Part F): production's\n"
"  // alpha_s_rlong leg (au_pac.mod:2878, the identical :2894 forward branch), coefficient\n"
"  // alpha_s_rlong = 0.02 (au_pac.mod:1245):\n"
"  //   - alpha_s_rlong * ( ((i_10y_eh(-1)-cp_gap(-1)-i_ss-tp_ss)-(pi_c(-1)-pi_ss_au))\n"
"  //                     - ((ibar_us(-1)-i_ss_us+ustp_gap(-1))-(pi_us(-1)-pi_ss_us)) )\n"
"  //\n"
"  // cp_gap CANCELS EXACTLY: au_pac.mod:2833's i_10y_eh = pv_i + tp + cp_gap + eps_10y makes the\n"
"  // AU half (pv_i(-1)-i_ss)+(tp(-1)-tp_ss)+eps_10y(-1)-(pi_c(-1)-pi_ss_au) -- the twin needs NO\n"
"  // AU_CP_GAP wiring and this equation MUST NEVER read it (C-R2 greps for its absence).\n"
"  //\n"
"  // eps_10y DROPPED, DISCLOSED: no certified shock in the 145-leg battery is eps_10y, so the\n"
"  // drop is exact in every scored IRF. [superseded 2026-09-13, ledger row 8.3] this said reading\n"
"  // AU_I10Y_GAP instead of AU_PV_I + AU_TP_GAP \"would DOUBLE-COUNT tp\" -- true of the pre-7.6\n"
"  // law, false since rows 7.6/8.2 made it AU_I10Y_GAP = AU_PV_I + AU_TP_GAP + res_AU_I10Y. The\n"
"  // reason that SURVIVES: AU_I10Y_GAP carries res_AU_I10Y, which inverts on history to absorb\n"
"  // what the law omits (cp_gap among it), so AU_PV_I + AU_TP_GAP is production's object EXACTLY.\n"
"  // ROW 8.3: under any FIN-ON build build_joint_mce.m swaps AU_PV_I here for Form A's expected-\n"
"  // path half, production's REGIME=2 pv_i (au_pac.mod:2827) -- see R20 of apply_8_3.py.\n"
"  //\n"
"  // TWO STRUCTURAL ZEROS, WRITTEN OUT AND ASSERTED (C-R3, trap 11 -- both objects exist):\n"
"  // AU_TP_GAP is std < 1e-12 on history (au_beta1_tp = 0) and AU_USTP_GAP is identically 0;\n"
"  // production's tp is frozen on the SAME two zeros (au_pac.mod:2819, beta1_tp = 0) -- the\n"
"  // correspondence is EXACT, not a wedge, and on every DOMESTIC shock the whole US half is\n"
"  // identically 0, so the bracket reduces to AU_PV_I(-1) - (AU_PI_C(-1) - au_pi_ss).\n"
"  //\n"
"  // EVERY TERM PERCENT/q ON BOTH SIDES \u21d2 NO IN-EQUATION BRIDGE, THE ABSENCE IS ASSERTED (C-R4).\n"
"  // The only class gap is the LHS one (AU_S_GAP PERCENT vs production's FRACTION s_gap), and\n"
"  // per this block's established, documented convention (financial.mod's P65 unit-bridge\n"
"  // paragraph: \"the unit bridge is in ONE place and is visible ... every coefficient carries\n"
"  // x100 on the s side\") it sits IN THE COEFFICIENT, computed from S_BRIDGE (financial.m,\n"
"  // hoisted before port_f) and NEVER TYPED: au_s_rlong = pprod('alpha_s_rlong') * S_BRIDGE =\n"
"  // 2.00 (financial.m, port_s). Long-run gain on the bracket: 2.00/(1-0.775) = 8.889.\n"
"  //\n"
"  // RESIDUAL-FREE: production carries no shock on this bracket (Check H reads AU_RLONG_DIFF).\n"
"  //\n"
"  // THE HISTORY BASE, DISCLOSED: au_pi_ss is a model CONSTANT; the twin's AU_PI_C history is\n"
"  // DATA-DRIVEN with a drifting mean, so (AU_PI_C - au_pi_ss) is NOT zero-mean on history where\n"
"  // production's bracket has SS 0. A constant/level shift cancels exactly in every IRF (linear\n"
"  // model, no leg affected); AU_S_GAP's PF terminal path inherits 8.889x AU_PI_C's own PF\n"
"  // terminal deviation from 0.625 -- named as the leading clause-1 risk (P12).\n"
"  [name='AU_RLONG_DIFF']\n"
"  AU_RLONG_DIFF = ( AU_PV_I + AU_TP_GAP - (AU_PI_C - au_pi_ss) )\n"
"                - ( (AU_IBAR_US - au_iss_us) + AU_USTP_GAP - (AU_PI_US - au_piss_us) );\n"
"\n"
)
fmod = sub(fmod,
"  [name='AU_S_GAP']\n",
RLONG_EQ + "  [name='AU_S_GAP']\n")
n_mod += 1

# R7 -- the P65 §5 "alpha_s_rlong NOT PORTED" map lines, [superseded], never deleted.
fmod = sub(fmod,
"  //   alpha_s_rlong 0.02     -> \u26d4 NOT PORTED (S-3). Same class: it multiplies the AU MINUS US\n"
"  //                                         real long rate. P65 pass 2 PRICED the error \u2014 imposing\n"
"  //                                         it on the AU half alone drove the free contemporaneous\n"
"  //                                         rate coefficient to -2.74 at t = -3.34, i.e. the data\n"
"  //                                         rejects the imposition (rule P65 \u00a75). The register\n"
"  //                                         forbids imposing against a significant estimate.\n",
"  //   alpha_s_rlong 0.02     -> au_s_rlong \u2b50\u2b50\u2b50 PORTED, LADDER ROW 3.3 (2026-09-05). [superseded\n"
"  //                                         2026-09-05, ladder row 3.3] the paragraph that stood\n"
"  //                                         here said \"NOT PORTED (S-3)\" and priced imposing it on\n"
"  //                                         the AU half alone at t = -3.34 (P65 pass 2, rule P65\n"
"  //                                         \u00a75). TWO THINGS CHANGED: (1) both halves now exist (M6\n"
"  //                                         STAGE 5's foreign block, exactly the argument that\n"
"  //                                         licensed the alpha_s_pi port above); (2) after row 3.2\n"
"  //                                         the AU_S_GAP equation carries NO free OLS coefficient\n"
"  //                                         -- au_s_uip is PORTED, not estimated, so there is\n"
"  //                                         nothing left for an imposition to distort. The P65 \u00a75\n"
"  //                                         refusal does NOT bind (STAGE_SPEC_3_1_3_2_3_3_JOINT_v3\n"
"  //                                         .md Part F, \"THE P65 \u00a75 REFUSAL DOES NOT BIND\").\n")
n_mod += 1

# R8 -- the "alpha_s_rlong IS STILL NOT PORTED" paragraph, [superseded], never deleted.
fmod = sub(fmod,
"  // \u26d4 alpha_s_rlong IS STILL NOT PORTED, and M6 STAGE 5 did not change that: its AU half\n"
"  // needs i_10y_eh, which is a CLOSED RULING (R-B3 \u00a71.-89, RB3A KILLED at K6 \u00a71.-101 --\n"
"  // option (b), the perceived-AR sum, is the recorded PERMANENT stance), plus cp_gap\n"
"  // (STAGE 7) and pi_c (spine-blocked, \u00a71.-193). See the block report.\n",
"  // [superseded 2026-09-05, ladder row 3.3] this comment said alpha_s_rlong was STILL NOT\n"
"  // PORTED because its AU half needed i_10y_eh (the CLOSED R-B3 ruling), cp_gap, and pi_c.\n"
"  // AU_RLONG_DIFF (below) reads AU_PV_I + AU_TP_GAP instead of AU_I10Y_GAP -- built from\n"
"  // production's OWN pv_i + tp decomposition (au_pac.mod:2833's cp_gap cancels exactly, so\n"
"  // cp_gap is never needed), and pi_c is AU_PI_C (row 2.2, live since \u00a71.-294). The R-B3\n"
"  // ruling is NOT reopened: R-B3 concerns AU_I10Y_GAP itself, which this leg does not read.\n"
"  // See the block report.\n")
n_mod += 1

# =====================================================================================================
# ---- dd_twin/blocks/financial.m --------------------------------------------------------------------
# =====================================================================================================

# R9 -- the AU_RLONG_DIFF HISTORY block, right after h7_win (STEP H has already computed
# h7_tp_std -- shared workspace, not re-derived; C-R3 reuses it). A STATIC identity: no own lag,
# no seed, NaN wherever any of the six inputs is NaN, never flat-filled, never carried.
RLONG_HISTORY = (
"\n"
"% \u2b51\u2b51\u2b51 LADDER ROW 3.3 (2026-09-05, STAGE_SPEC_3_1_3_2_3_3_JOINT_v3.md Part F): AU_RLONG_DIFF,\n"
"% production's alpha_s_rlong bracket (au_pac.mod:2878). STATIC IDENTITY (no own lag, no seed),\n"
"% read at (-1) inside AU_S_GAP. RESIDUAL-FREE. NaN wherever any of the SIX inputs is NaN; never\n"
"% flat-filled, never carried. All six exist by this point in execution order (AU_IBAR_US/\n"
"% AU_USTP_GAP/AU_PI_US: M6 STAGE 5, above; AU_PV_I: row 3.1, above; AU_TP_GAP: STEP H, just\n"
"% above; AU_PI_C: FOREIGN, on the dbase since PILOT 7c-ii runs financial AFTER prices).\n"
"% \u26a0 own-controls ABORT #1 (L35A, 2026-09-05, ADDENDUM A2): dbase is a dseries OBJECT, so\n"
"% isfield(dbase, 'AU_PI_C') is ALWAYS false regardless of content -- the same trap\n"
"% m1_prestage_probe's C0 avoided by testing dbase.name, not isfield. Test membership instead.\n"
"assert(ismember('AU_PI_C', dbase.name), ...\n"
"    'financial ROW 3.3: AU_PI_C absent -- this block runs at PILOT 7c-ii AFTER prices (financial.mod:182)');\n"
"r34_pv_i   = dbase.AU_PV_I.data;\n"
"r34_tp     = dbase.AU_TP_GAP.data;\n"
"r34_pi_c   = dbase.AU_PI_C.data;\n"
"r34_ibarus = dbase.AU_IBAR_US.data;\n"
"r34_ustp   = dbase.AU_USTP_GAP.data;\n"
"r34_pius   = dbase.AU_PI_US.data;\n"
"r34_fin = isfinite(r34_pv_i) & isfinite(r34_tp) & isfinite(r34_pi_c) & ...\n"
"          isfinite(r34_ibarus) & isfinite(r34_ustp) & isfinite(r34_pius);\n"
"r34_diff = NaN(numel(r34_pv_i), 1);\n"
"r34_diff(r34_fin) = (r34_pv_i(r34_fin) + r34_tp(r34_fin) - (r34_pi_c(r34_fin) - r31_pi_ss)) ...\n"
"                  - ((r34_ibarus(r34_fin) - port_f.au_iss_us) + r34_ustp(r34_fin) - (r34_pius(r34_fin) - port_f.au_piss_us));\n"
"dbase.AU_RLONG_DIFF = dseries(r34_diff, dbase.dates(1), 'AU_RLONG_DIFF');\n"
"\n"
"% C-R1: first/last finite date of all six inputs + AU_RLONG_DIFF itself, printed BEFORE anything\n"
"% downstream reads it; whole-series law sweep INDEPENDENT of the generator above; NaN mask\n"
"% asserted equal to the input-intersection mask exactly.\n"
"r34_names = {'AU_PV_I','AU_TP_GAP','AU_PI_C','AU_IBAR_US','AU_USTP_GAP','AU_PI_US'};\n"
"fprintf('financial ROW 3.3 (C-R1): AU_RLONG_DIFF six-input finite ranges:\\n');\n"
"for k34 = 1:numel(r34_names)\n"
"    v34 = dbase.(r34_names{k34}).data;\n"
"    f34 = isfinite(v34);\n"
"    assert(any(f34), 'financial ROW 3.3 (C-R1): %s is never finite', r34_names{k34});\n"
"    fprintf('  %-12s %s .. %s\\n', r34_names{k34}, char(dbase.dates(find(f34,1,'first'))), char(dbase.dates(find(f34,1,'last'))));\n"
"end\n"
"r34_ix = find(r34_fin);\n"
"fprintf('  %-12s %s .. %s\\n', 'AU_RLONG_DIFF', char(dbase.dates(r34_ix(1))), char(dbase.dates(r34_ix(end))));\n"
"r34_hand = (r34_pv_i(r34_ix) + r34_tp(r34_ix) - (r34_pi_c(r34_ix) - r31_pi_ss)) ...\n"
"         - ((r34_ibarus(r34_ix) - port_f.au_iss_us) + r34_ustp(r34_ix) - (r34_pius(r34_ix) - port_f.au_piss_us));\n"
"r34_lawres = r34_hand - r34_diff(r34_ix);\n"
"assert(all(abs(r34_lawres) < 1e-12), ...\n"
"    'financial ROW 3.3 (C-R1): AU_RLONG_DIFF breaks its own law at %d of %d indices (max %.3e)', ...\n"
"    sum(abs(r34_lawres) >= 1e-12), numel(r34_ix), max(abs(r34_lawres)));\n"
"assert(isequal(isnan(r34_diff), ~r34_fin), ...\n"
"    'financial ROW 3.3 (C-R1): the AU_RLONG_DIFF NaN pattern is not exactly the six-input intersection mask');\n"
"r34_sd      = std(r34_diff(r34_fin));\n"
"r34_mean    = mean(r34_diff(r34_fin));\n"
"r34_sd_pv_i = std(dbase.AU_PV_I.data(isfinite(dbase.AU_PV_I.data)));\n"
"r34_sd_pi_c = std(dbase.AU_PI_C.data(isfinite(dbase.AU_PI_C.data)));\n"
"assert(r34_sd > 1e-8, 'financial ROW 3.3 (C-R1): sd(AU_RLONG_DIFF) = %.3e -- a dead bracket is a dead channel', r34_sd);\n"
"fprintf('financial ROW 3.3 (C-R1): mean = %.6f, sd(AU_RLONG_DIFF) = %.6f vs sd(AU_PV_I) = %.6f, sd(AU_PI_C) = %.6f\\n', ...\n"
"        r34_mean, r34_sd, r34_sd_pv_i, r34_sd_pi_c);\n"
"\n"
"% C-R2: the twin bracket does NOT read AU_CP_GAP (word-boundary grep = 0 in the COMPILED\n"
"% equation). au_pac.mod:2833: i_10y_eh = pv_i + tp + cp_gap + eps_10y, so the AU half of\n"
"% alpha_s_rlong's bracket is (pv_i-i_ss)+(tp-tp_ss)+eps_10y-(pi_c-pi_ss_au) -- cp_gap CANCELS\n"
"% EXACTLY against i_10y_eh's own +cp_gap term and must never be read here.\n"
"r34_eq_start = strfind(r31_own, '[name=''AU_RLONG_DIFF'']');\n"
"assert(~isempty(r34_eq_start), 'financial ROW 3.3 (C-R2): could not find the compiled AU_RLONG_DIFF equation');\n"
"r34_semi  = strfind(r31_own(r34_eq_start(1):end), ';');\n"
"r34_eqtxt = r31_own(r34_eq_start(1) : r34_eq_start(1) + r34_semi(1) - 1);\n"
"assert(isempty(regexp(r34_eqtxt, '\\<AU_CP_GAP\\>', 'once')), ...\n"
"    'financial ROW 3.3 (C-R2): AU_RLONG_DIFF reads AU_CP_GAP -- au_pac.mod:2833''s cp_gap cancellation would be double-counted');\n"
"fprintf('financial ROW 3.3 (C-R2): AU_CP_GAP absent from the compiled AU_RLONG_DIFF equation (0 word-boundary hits)\\n');\n"
"\n"
"% C-R3: the two structural zeros ASSERTED LIVE, not assumed. h7_tp_std is ALREADY computed above\n"
"% (STEP H, this file) -- shared workspace, not re-derived.\n"
"assert(h7_tp_std < 1e-12, ...\n"
"    'financial ROW 3.3 (C-R3): std(AU_TP_GAP) = %.3e is not < 1e-12 -- the Part F correspondence claim is false', h7_tp_std);\n"
"r34_ustp_max = max(abs(dbase.AU_USTP_GAP.data(isfinite(dbase.AU_USTP_GAP.data))));\n"
"assert(r34_ustp_max == 0, 'financial ROW 3.3 (C-R3): max|AU_USTP_GAP| = %.3e, not identically 0', r34_ustp_max);\n"
"assert(pprod('beta1_tp') == 0, 'financial ROW 3.3 (C-R3): production''s beta1_tp is no longer 0 -- the tp correspondence claim is false');\n"
"fprintf('financial ROW 3.3 (C-R3): std(AU_TP_GAP) = %.3e < 1e-12; max|AU_USTP_GAP| = 0; pprod(beta1_tp) = 0 -- both structural zeros CONFIRMED\\n', h7_tp_std);\n"
)
fm = sub(fm,
"h7_win = sprintf('%s..%s', char(dbase.dates(h0)), char(dbase.dates(h1)));\n",
"h7_win = sprintf('%s..%s', char(dbase.dates(h0)), char(dbase.dates(h1)));\n" + RLONG_HISTORY)
n_m += 1

# R10 -- the "alpha_s_rlong REMAINS NOT PORTED" paragraph in the M6-STAGE-5-corrected map,
# [superseded], never deleted.
fm = sub(fm,
"%   alpha_s_rlong REMAINS NOT PORTED, but the REASON HAS CHANGED and the change is the\n"
"%                 point: its US half is now EXACT; its AU half needs i_10y_eh, which is a\n"
"%                 CLOSED RULING (R-B3 \u00a71.-89; the RB3A probe was KILLED at K6, \u00a71.-101, and\n"
"%                 option (b), the perceived-AR sum, is the PERMANENT stance), plus cp_gap\n"
"%                 (STAGE 7) and pi_c (spine-blocked, \u00a71.-193). \u2b51 It is carried on the CLOSED\n"
"%                 RULING now, not on P65's statistic.\n",
"%   alpha_s_rlong [superseded 2026-09-05, ladder row 3.3] REMAINS NOT PORTED... this said its AU\n"
"%                 half needed i_10y_eh (CLOSED R-B3 ruling), cp_gap, and pi_c. AU_RLONG_DIFF\n"
"%                 (financial.mod) reads AU_PV_I + AU_TP_GAP instead, production's OWN pv_i + tp\n"
"%                 decomposition (au_pac.mod:2833's cp_gap cancels exactly), and pi_c is AU_PI_C\n"
"%                 (row 2.2, live). alpha_s_rlong is now PORTED == alpha_s_rlong * S_BRIDGE\n"
"%                 (port_s, below). R-B3 is NOT reopened: it concerns AU_I10Y_GAP itself, which\n"
"%                 this leg does not read.\n")
n_m += 1

# R11 -- port_s gains au_s_rlong (the au_s_tot precedent: PORTED, not estimated -- the x100
# S_BRIDGE class bridge is on the coefficient, per this block's established convention).
fm = sub(fm,
"    'au_s_tot',    pprod('beta_s_tot')    * S_BRIDGE * PCOM_BRIDGE);\n",
"    'au_s_tot',    pprod('beta_s_tot')    * S_BRIDGE * PCOM_BRIDGE, ...\n"
"    'au_s_rlong',  pprod('alpha_s_rlong')  * S_BRIDGE);   % LADDER ROW 3.3 (2026-09-05): PORTED,\n"
"                        % not estimated -- the x100 bridge is on the COEFFICIENT (this block's\n"
"                        % established convention), never on AU_RLONG_DIFF itself (C-R4).\n")
n_m += 1

# R12 -- cherrypick: AU_RLONG_DIFF joins the row-8.4/8.2 set. RE-ANCHORED (row 8.3).
fm = sub(fm,
"     'AU_RP_K', 'AU_CG_K', 'AU_PV_I_UIP', 'AU_PV_I'}, false);   % LADDER ROWS 2.4b / 2.4c / 3.2 / 8.2 (RULE 15)\n",
"     'AU_RP_K', 'AU_CG_K', 'AU_PV_I_UIP', 'AU_PV_I', 'AU_RLONG_DIFF'}, false);   % LADDER ROWS 2.4b / 2.4c / 3.2 / 8.2 / 8.3 (RULE 15)\n")
n_m += 1

# R13 -- the report header + the row-3.3 report block (C-R1..C-R6, C-P65, C-Q16). C-R1/C-R2/C-R3
# were already computed and PRINTED (to stdout) inside the R9 HISTORY block above; this block
# re-summarizes into the FILE report (`fid`) and adds C-R4 (the port_s bridge consistency, C-R5
# (history-base before/after, algebraic, no live parameter touched), C-R6 (the AU_S_GAP OLS
# still carries exactly one estimated parameter) and C-P65 (the free-coefficient DISCLOSURE, the
# financial.m dbase_c/backslash idiom used elsewhere in this file for the SAME class of
# comparator -- no dyn_ols call, no M_.params mutation, so no landmine). C-Q16 (the simulated leg
# decomposition on eps_pibar_au/eps_g) is a SHOCK measurement: this file builds HISTORY and PORTS
# parameters, it does not run a shock (the C14 precedent, immediately below) -- it is measured by
# the battery's own IRF/shock probes and printed there, not here.
ROW33_REPORT = (
"fprintf(fid, '\\n=== LEDGER ROW 8.3 = LADDER ROW 3.3 (AU_RLONG_DIFF; built 2026-09-05, re-landed 2026-09-13), PORTED: ===\\n');\n"
"fprintf(fid, '  %-16s = %+.10f   PORTED (row 8.3) == alpha_s_rlong x S_BRIDGE (C-R4)\\n', 'au_s_rlong', pval('au_s_rlong'));\n"
"fprintf(fid, '  au_pac.mod:2878 (the identical :2894 forward branch), alpha_s_rlong READ from model_object.json (au_pac.mod:1245).\\n');\n"
"fprintf(fid, '  AU_RLONG_DIFF = (AU_PV_I + AU_TP_GAP - (AU_PI_C - au_pi_ss)) - ((AU_IBAR_US - au_iss_us) + AU_USTP_GAP - (AU_PI_US - au_piss_us));\\n');\n"
"fprintf(fid, '  STATIC identity, RESIDUAL-FREE, read at (-1) in AU_S_GAP. cp_gap CANCELS EXACTLY (au_pac.mod:2833), never read (C-R2).\\n');\n"
"fprintf(fid, '  C-R1: mean = %.6f, sd(AU_RLONG_DIFF) = %.6f vs sd(AU_PV_I) = %.6f, sd(AU_PI_C) = %.6f; law + NaN-mask PASS\\n', ...\n"
"        r34_mean, r34_sd, r34_sd_pv_i, r34_sd_pi_c);\n"
"fprintf(fid, '  C-R2: AU_CP_GAP absent from the compiled equation (0 word-boundary hits) PASS\\n');\n"
"fprintf(fid, '  C-R3: std(AU_TP_GAP) = %.3e < 1e-12; max|AU_USTP_GAP| = 0; pprod(beta1_tp) = 0 -- both structural zeros CONFIRMED\\n', h7_tp_std);\n"
"% C-R4: the LHS bridge lives in the coefficient (au_s_rlong = alpha_s_rlong * S_BRIDGE), never on\n"
"% the variable -- assert BOTH the value and the visible absence of a bridge next to AU_RLONG_DIFF.\n"
"assert(abs(pval('au_s_rlong') - pprod('alpha_s_rlong')*S_BRIDGE) < 1e-12, ...\n"
"    'financial ROW 3.3 (C-R4): au_s_rlong did not land on alpha_s_rlong*S_BRIDGE');\n"
"r34_sgap_start = strfind(r31_own, '[name=''AU_S_GAP'']');\n"
"assert(~isempty(r34_sgap_start), 'financial ROW 3.3 (C-R4): could not find the compiled AU_S_GAP equation');\n"
"r34_sgap_semi  = strfind(r31_own(r34_sgap_start(end):end), '+ res_AU_S_GAP;');\n"
"r34_sgap_eqtxt = r31_own(r34_sgap_start(end) : r34_sgap_start(end) + r34_sgap_semi(1) - 1);\n"
"assert(~contains(r34_sgap_eqtxt, 'AU_RLONG_DIFF(-1)/100') && ~contains(r34_sgap_eqtxt, '100*AU_RLONG_DIFF(-1)'), ...\n"
"    'financial ROW 3.3 (C-R4): unexpected bridge next to AU_RLONG_DIFF(-1) -- both PERCENT/q, none licensed');\n"
"fprintf(fid, '  C-R4: au_s_rlong = %+.10f == alpha_s_rlong*S_BRIDGE = %+.10f (PASS); no bridge visible on AU_RLONG_DIFF(-1) (PASS)\\n', ...\n"
"        pval('au_s_rlong'), pprod('alpha_s_rlong')*S_BRIDGE);\n"
"% C-R6: the AU_S_GAP OLS still carries EXACTLY ONE estimated parameter (au_s_rho); au_s_rlong is\n"
"% a FIXED regressor exactly like au_s_uip/au_s_tot/au_s_pi (the au_rkb_rpk*(AU_RP_K/100) precedent).\n"
"assert(numel(oo_.ols.AU_S_GAP.param_idxs) == 1, ...\n"
"    'financial ROW 3.3 (C-R6): AU_S_GAP OLS carries %d estimated parameters, expected exactly 1 (au_s_rho)', ...\n"
"    numel(oo_.ols.AU_S_GAP.param_idxs));\n"
"fprintf(fid, '  C-R6: AU_S_GAP OLS carries exactly 1 estimated parameter (au_s_rho); au_s_rlong is FIXED (PASS)\\n');\n"
"% C-R5: the history-base disclosure, before/after. Algebraic, no live parameter touched: the\n"
"% residual CONDITIONAL on every OTHER ported leg (p65_resid_cond) IS the pre-row-3.3 residual\n"
"% (BEFORE, holding au_s_rho at its post-3.3 refit value, a disclosed simplification); adding\n"
"% back au_s_rlong*AU_RLONG_DIFF(-1) gives the actual (AFTER) residual.\n"
"p65_y   = dbase.AU_S_GAP(rangeOLS).data;\n"
"p65_lag = dbase.AU_S_GAP(rangeOLS-1).data;\n"
"p65_fitted_no_rlong = pval('au_s_rho')*p65_lag ...\n"
"                    - pval('au_s_uip')*(100*dbase.AU_PV_I_UIP(rangeOLS).data) ...\n"
"                    - pval('au_s_tot')*(dbase.AU_PCOM_L(rangeOLS).data - dbase.AU_PCOM_BAR(rangeOLS).data) ...\n"
"                    + pval('au_s_pi')*dbase.AU_PI_GAP(rangeOLS).data ...\n"
"                    - pval('au_s_pi')*dbase.AU_PI_US_GAP(rangeOLS).data;\n"
"p65_resid_cond = p65_y - p65_fitted_no_rlong;\n"
"p65_x = dbase.AU_RLONG_DIFF(rangeOLS-1).data;\n"
"p65_g = isfinite(p65_resid_cond) & isfinite(p65_x);\n"
"r34_res_before = p65_resid_cond(p65_g);\n"
"r34_res_after  = p65_resid_cond(p65_g) + pval('au_s_rlong')*p65_x(p65_g);\n"
"r34_pi_c_ols   = dbase.AU_PI_C(rangeOLS).data - pval('au_pi_ss');\n"
"r34_pi_c_ols_g = r34_pi_c_ols(isfinite(r34_pi_c_ols));\n"
"fprintf(fid, '  C-R5 (history-base disclosure): mean/std (AU_PI_C - au_pi_ss) = %.6f / %.6f over rangeOLS\\n', ...\n"
"        mean(r34_pi_c_ols_g), std(r34_pi_c_ols_g));\n"
"fprintf(fid, '  C-R5: mean/std AU_RLONG_DIFF = %.6f / %.6f (whole finite range)\\n', r34_mean, r34_sd);\n"
"fprintf(fid, '  C-R5: res_AU_S_GAP mean/std BEFORE (no rlong term) = %.6f / %.6f, AFTER = %.6f / %.6f (n=%d)\\n', ...\n"
"        mean(r34_res_before), std(r34_res_before), mean(r34_res_after), std(r34_res_after), sum(p65_g));\n"
"% C-P65 (a WARNING, never a wall): the FULL-DIFFERENTIAL free-coefficient re-run, the\n"
"% financial.m dbase_c/backslash idiom used elsewhere in this file for the SAME comparator class\n"
"% -- plain least squares, NO dyn_ols call, NO M_.params mutation, so no landmine (:705 was\n"
"% L34A's biggest). Ground: this ports production's own object with BOTH halves present (the\n"
"% M6-STAGE-5 class), so P65 sec5's half-object statistic does not bound it.\n"
"p65_n    = sum(p65_g);\n"
"p65_X    = p65_x(p65_g); p65_Yc = p65_resid_cond(p65_g);\n"
"p65_beta = p65_X \\ p65_Yc;\n"
"p65_e    = p65_Yc - p65_X*p65_beta;\n"
"p65_s2   = sum(p65_e.^2) / max(p65_n - 1, 1);\n"
"p65_se   = sqrt(p65_s2 / sum(p65_X.^2));\n"
"p65_t    = p65_beta / p65_se;\n"
"fprintf(fid, '  C-P65 (DISCLOSURE ONLY, never a gate): free coefficient on AU_RLONG_DIFF(-1) conditional on\\n');\n"
"fprintf(fid, '    the ported legs = %+.6f (se %.6f, t %+.2f, n=%d); ported -au_s_rlong = %+.6f\\n', ...\n"
"        p65_beta, p65_se, p65_t, p65_n, -pval('au_s_rlong'));\n"
"if abs(p65_t) >= 2 && sign(p65_beta) ~= sign(-pval('au_s_rlong'))\n"
"    fprintf(fid, '  \u26a0 C-P65: |t| >= 2 with the OPPOSITE sign from the ported leg -- DISCLOSED, escalate as R15 (not a block by itself)\\n');\n"
"else\n"
"    fprintf(fid, '  C-P65: no escalation (either |t| < 2, or the sign agrees with the ported leg)\\n');\n"
"end\n"
"% C-Q16: the leg decomposition on eps_pibar_au/eps_g is a SHOCK measurement -- this file builds\n"
"% HISTORY and PORTS parameters, it does not run a shock (the C14 precedent, immediately below).\n"
"% Measured by the battery's own IRF/shock probes and printed there, not here.\n"
"fprintf(fid, '  C-Q16 (the leg decomposition on eps_pibar_au/eps_g): measured by the battery''s own\\n');\n"
"fprintf(fid, '    IRF/shock probes, not here (this file builds HISTORY and PORTS parameters).\\n');\n"
)
# R13 RE-ANCHORED (row 8.3): 8.2 re-wrote the 3.1/3.2 report; the block goes after ROW 3.2's C16
# sweep, which itself gains au_s_rlong (the substring collision check the L35B C16 line printed).
fm = sub(fm,
"r33_names = {'au_s_uip','au_s_pi','au_s_rho','au_s_tot'};\n",
"r33_names = {'au_s_uip','au_s_pi','au_s_rho','au_s_tot','au_s_rlong'};   % + au_s_rlong, row 8.3\n")
n_m += 1

fm = sub(fm,
"fprintf(fid, '\\nestimated (dyn_ols):\\n');\n",
ROW33_REPORT + "fprintf(fid, '\\nestimated (dyn_ols):\\n');\n")
n_m += 1

# =====================================================================================================
# ---- dd_twin/probes/fragility_probe.m ----------------------------------------------------------------
# =====================================================================================================

# R14 -- au_s_rlong joins ARM_A (a ported structural gain, same class as au_s_uip).
frgp = sub(frgp,
"         'au_taylor_u_r','au_phi_lfp','au_rho_lfp','au_rkb_i10y','au_s_uip'};  % the EH-weight parameter RETIRED, row 3.1\n",
"         'au_taylor_u_r','au_phi_lfp','au_rho_lfp','au_rkb_i10y','au_s_uip','au_s_rlong'};  % the EH-weight parameter RETIRED, row 3.1\n"
"           % au_s_rlong ADDED (ledger row 8.3, 2026-09-13) -- a PORTED structural gain, same class as au_s_uip\n")
n_frgp += 1

# =====================================================================================================
# ---- R15-R19 (NEW, row 8.3): prose still asserting "alpha_s_rlong NOT PORTED", restated ----------
# =====================================================================================================
# R15 -- financial.mod, the alpha_s_uip map line's tail.
fmod = sub(fmod,
"  //                                         object alpha_s_rlong's AU half would read (row 3.3,\n"
"  //                                         not yet ported) -- no double-count either way.\n",
"  //                                         object alpha_s_rlong's AU half would read [superseded\n"
"  //                                         2026-09-13: ledger row 8.3 PORTS that leg, and it reads\n"
"  //                                         AU_PV_I + AU_TP_GAP, not AU_I10Y_GAP] -- no double-count.\n")
n_mod += 1

# R16 -- financial.mod, the M6 STAGE 5 "still is a half" sentence.
fmod = sub(fmod,
"  // differential. The alpha_s_rlong leg still is a half, for the reasons in financial.m.\n",
"  // differential. [superseded 2026-09-13, ledger row 8.3] \"The alpha_s_rlong leg still is a\n"
"  // half\" -- it is now ported on BOTH halves as AU_RLONG_DIFF (below).\n")
n_mod += 1

# R17 -- financial.m report, the au_s_uip paragraph's tail.
fm = sub(fm,
"fprintf(fid, '     object alpha_s_rlong''s AU half would read (row 3.3, not yet ported).\\n');\n",
"fprintf(fid, '     object alpha_s_rlong''s AU half would read [superseded 2026-09-13: ledger row 8.3 PORTS it on AU_PV_I + AU_TP_GAP].\\n');\n")
n_m += 1

# R18 -- financial.m report, the P65 NOT-PORTED list's rlong line.
fm = sub(fm,
"fprintf(fid, '     alpha_s_rlong %+.6f  multiplies the AU MINUS US real long rate, a DIFFERENTIAL\\n', pprod('alpha_s_rlong'));\n",
"fprintf(fid, '     alpha_s_rlong %+.6f  multiplies the AU MINUS US real long rate, a DIFFERENTIAL [superseded 2026-09-13: PORTED, ledger row 8.3]\\n', pprod('alpha_s_rlong'));\n")
n_m += 1

# R19 -- financial.m report, the M6 STAGE 5 "REMAINS NOT PORTED" paragraph's first line.
fm = sub(fm,
"fprintf(fid, '  ⛔ alpha_s_rlong REMAINS NOT PORTED and M6 STAGE 5 did NOT change that. Its US\\n');\n",
"fprintf(fid, '  [superseded 2026-09-13: ledger row 8.3 PORTS alpha_s_rlong on BOTH halves] the paragraph below is the M6 STAGE 5 record.\\n');\n"
"fprintf(fid, '  ⛔ alpha_s_rlong REMAINED NOT PORTED and M6 STAGE 5 did NOT change that. Its US\\n');\n")
n_m += 1

# =====================================================================================================
# ---- R20 (NEW, row 8.3): dd_twin/model/build_joint_mce.m -- the rlong leg under FIN-ON ------------
# =====================================================================================================
BJM_OLD = (
"    fin.line = hit;\n"
"    assert(~contains(fin.eq, 'au_i10y_'), 'build_joint_mce: the perceived EH weights survived the rewrite');\n"
"end\n")
BJM_NEW = (
"    fin.line = hit;\n"
"    assert(~contains(fin.eq, 'au_i10y_'), 'build_joint_mce: the perceived EH weights survived the rewrite');\n"
"    % ⭐⭐ LEDGER ROW 8.3 (2026-09-13): THE alpha_s_rlong LEG READS THE SAME 10-y AS THE REGIME.\n"
"    % financial.mod's AU_RLONG_DIFF reads AU_PV_I, the belief-core PV -- production's pv_i under\n"
"    % PVMODE_i == 0 (au_pac.mod:2824). Production's FORWARD branch makes pv_i model-consistent\n"
"    % (:2827) and s_gap's rlong leg reads i_10y_eh = pv_i + tp + cp_gap (:2833), so a FIN-ON build\n"
"    % that left AU_PV_I here would read a BACKWARD 10-y inside a FORWARD one. The substitution is\n"
"    % EXACT and adds no lead: after the rewrite above, AU_I10Y_GAP - AU_TP_GAP - res_AU_I10Y IS Form\n"
"    % A's expected-path half (AU_TP_GAP stays additive in AU_RLONG_DIFF, as in production).\n"
"    % ⛔ ASSERTS rather than mis-rewriting; SKIPS only when the joint model has no AU_RLONG_DIFF at all.\n"
"    % ⇒ the sentence above (\"in any FIN-ON build AU_PV_I loses its only reader\") STAYS TRUE.\n"
"    fin.rlong = false;\n"
"    if any(~cellfun(@isempty, regexp(lines, '(?<![A-Za-z0-9_])AU_RLONG_DIFF(?![A-Za-z0-9_])', 'once')))\n"
"        hitR = find(~cellfun(@isempty, regexp(lines, '^\\s*AU_RLONG_DIFF\\s*=', 'once')));\n"
"        assert(numel(hitR) == 1, 'build_joint_mce ROW 8.3: expected exactly one AU_RLONG_DIFF law, found %d', numel(hitR));\n"
"        nPV = numel(regexp(lines{hitR}, '(?<![A-Za-z0-9_])AU_PV_I(?![A-Za-z0-9_])'));\n"
"        assert(nPV == 1, 'build_joint_mce ROW 8.3: AU_RLONG_DIFF carries %d AU_PV_I tokens, expected exactly 1 -- the block shape has moved', nPV);\n"
"        assert(has_tp, 'build_joint_mce ROW 8.3: AU_RLONG_DIFF is live but AU_I10Y_GAP carries no AU_TP_GAP -- the exact substitution is undefined');\n"
"        nUIP = numel(strfind(lines{hitR}, 'AU_PV_I_UIP'));\n"
"        lines{hitR} = regexprep(lines{hitR}, '(?<![A-Za-z0-9_])AU_PV_I(?![A-Za-z0-9_])', '(AU_I10Y_GAP-AU_TP_GAP-res_AU_I10Y)');\n"
"        assert(isempty(regexp(lines{hitR}, '(?<![A-Za-z0-9_])AU_PV_I(?![A-Za-z0-9_])', 'once')) && ...\n"
"               numel(strfind(lines{hitR}, 'AU_PV_I_UIP')) == nUIP, 'build_joint_mce ROW 8.3: the AU_RLONG_DIFF substitution did not land exactly');\n"
"        fin.rlong = true;\n"
"        fprintf('build_joint_mce ROW 8.3: AU_RLONG_DIFF AU half re-pointed to Form A -> %s\\n', strtrim(lines{hitR}));\n"
"    end\n"
"end\n")
bjm = sub(bjm, BJM_OLD, BJM_NEW)
n_bjm += 1
# the struct initialiser gains the field so fin.rlong exists on the fin-OFF path too (info.fin is returned)
bjm = sub(bjm,
"fin = struct('on', logical(opts.fin), 'H', NaN, 'line', 0, 'eq', '');\n",
"fin = struct('on', logical(opts.fin), 'H', NaN, 'line', 0, 'eq', '', 'rlong', false);   % rlong: row 8.3\n")
n_bjm += 1

# =====================================================================================================
print(f'[financial.mod] {n_mod} anchors; [financial.m] {n_m} anchors; [fragility_probe.m] {n_frgp} anchor; [build_joint_mce.m] {n_bjm} anchors.')
if APPLY:
    open(FMOD, 'w', encoding='utf-8').write(fmod)
    open(FM,   'w', encoding='utf-8').write(fm)
    open(FRGP, 'w', encoding='utf-8').write(frgp)
    open(BJM,  'w', encoding='utf-8').write(bjm)
    print('WRITTEN', FMOD, FM, FRGP, BJM)
else:
    print('DRY RUN -- nothing written. Re-run with --apply.')
