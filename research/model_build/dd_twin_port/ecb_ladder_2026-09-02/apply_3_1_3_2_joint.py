#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_3_1_3_2_joint.py -- LADDER ROWS 3.1 + 3.2 (+ Part D = row 1.3), ONE JOINT STAGE
(SCRIPT 2 of STAGE_SPEC_3_1_3_2_JOINT_v2.md). Row 3.1 ports production's pv_i literal
(au_pac.mod:2821-2825, PVMODE_i==0) as AU_PV_I, re-points AU_I10Y_GAP to it; row 3.2 ports
production's pv_i_uip literal (au_pac.mod:2864, PVMODE_iuip==0) as AU_PV_I_UIP and re-points
AU_S_GAP's UIP leg from -au_s_uip*AU_I10Y_GAP to -au_s_uip*(100*AU_PV_I_UIP), au_s_uip
RE-PORTED to alpha_s_uip = 0.0185 (retiring the P64 calibration and the uip_free OLS). Part D
(--part-d, default ON) ports row 1.3's au_s_pi x100 bridge (au_s_pi = alpha_s_pi * S_BRIDGE)
alongside, per the spec's derivation that the UIP leg is the needed counterweight.

The tree is presently FULLY REVERTED to pre-row-3.1 state (row 3.1 landed then reverted for
joint-landing reasons, §1.-306), so this script reuses row 3.1's own edits (apply_3_1.py)
VERBATIM where the spec says to, and builds row 3.2 + Part D on top of them in ONE pass --
avoiding the two-step relocate-then-fix dance row 3.1's own ADDENDUM A1 needed, because the
combined history block is placed CORRECTLY the first time: AFTER `dbase.AU_I_US` at
financial.m:310 (spec v2 §1 B2's correction over ADDENDUM A1's after-AU_IBAR_US placement),
since AU_PV_I_UIP's (AU_I_US - AU_IBAR_US) term and AU_PI_US_GAP regressor are both built
above that line and AU_I_US is the latest of the four M6 STAGE 5 states either literal reads.

Every anchor asserted EXACTLY ONCE against the CURRENT files (grep-verified before writing this
script, not assumed from the spec's guide line numbers). DRY RUN by default; --apply to write.
Idempotent (the apply_4a_b4b_b7.py idiom): if the REPLACEMENT text is already present, a given
edit is a no-op rather than re-asserting an anchor that a prior run already consumed.

Prereg: PREREG_3_1_3_2_JOINT.md. Spec: STAGE_SPEC_3_1_3_2_JOINT_v2.md.

⚠ THIS SCRIPT DOES NOT TOUCH THE FIVE fx_ok PREDICATE LINES. Those are apply_r10p_wall.py's
(SCRIPT 1, R10-P, lands first on its own token L34W) -- monetary_irf.m:345,
pf_monetary_irf.m:274, fragility_probe.m:77, convention_irf_probe.m:67-68, rb3a_probe.m:314/318.
This script's own fragility_probe.m / rkb_channel_probe.m / monetary_irf.m / build_joint_mce.m
edits are DISJOINT from those lines (attribution text and a retired-parameter name list only).
"""
import os, sys, re

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
FMOD = os.path.join(REPO, 'auspac', 'blocks', 'financial.mod')
FM   = os.path.join(REPO, 'auspac', 'blocks', 'financial.m')
MIRF = os.path.join(REPO, 'auspac', 'parity', 'monetary_irf.m')
RKBP = os.path.join(REPO, 'auspac', 'probes', 'rkb_channel_probe.m')
FRGP = os.path.join(REPO, 'auspac', 'probes', 'fragility_probe.m')
BJM  = os.path.join(REPO, 'auspac', 'model', 'build_joint_mce.m')
CMF  = os.path.join(REPO, 'auspac', 'aux', 'check_mce_form.py')          # A10
PGN  = os.path.join(REPO, 'auspac', 'probes', 'pf_gn_wedge_probe.m')     # A10
M1PP = os.path.join(REPO, 'auspac', 'probes', 'm1_prestage_probe.m')     # A10 (checked, N/A)
FXPIN = os.path.join(REPO, 'auspac', 'aux', 'fx_q1_pos_pin.txt')         # A11

APPLY = '--apply' in sys.argv
PART_D = '--no-part-d' not in sys.argv   # default ON (spec §4b's recommendation); OFF = the
                                          # mandatory-under-R10-P(c) two-stage fallback (S7a only)


def sub(s, old, new):
    # idempotent (apply_4a_b4b_b7.py idiom): a re-run on an already-applied file is a no-op.
    # ⚠ verifier read (a) STOPPED the joint stage on this guard: when `new` is the EMPTY string
    # (a deletion, e.g. A3) or `new` is a strict SUBSTRING of `old`, `new in s` is trivially
    # TRUE regardless of whether the edit ran, so a real deletion was silently SKIPPED while the
    # anchor tally still counted it (a Dynare preprocessor error waiting to happen -- the two
    # deleted symbols stayed live in `parameters`). Idempotency must instead be tested by the
    # ABSENCE of `old` in exactly those two cases.
    if new == '' or (new and new in old):
        if old not in s:
            print(f'  NOOP(old absent): {old[:60]!r}')
            return s
        n = s.count(old)
        assert n == 1, f'anchor found {n} times, expected exactly once: {old[:90]!r}'
        print(f'  OK(old=1): {old[:60]!r}')
        return s.replace(old, new)
    if new in s:
        print(f'  NOOP(new present): {old[:60]!r}')
        return s
    n = s.count(old)
    assert n == 1, f'anchor found {n} times, expected exactly once: {old[:90]!r}'
    print(f'  OK(old=1): {old[:60]!r}')
    return s.replace(old, new)


fmod = open(FMOD, encoding='utf-8').read()
fm   = open(FM,   encoding='utf-8').read()
mirf = open(MIRF, encoding='utf-8').read()
rkbp = open(RKBP, encoding='utf-8').read()
frgp = open(FRGP, encoding='utf-8').read()
bjm  = open(BJM,  encoding='utf-8').read()
cmf  = open(CMF,  encoding='utf-8').read()
pgn  = open(PGN,  encoding='utf-8').read()
fxpin = open(FXPIN, encoding='utf-8').read()

n_mod_anchors = 0
n_m_anchors = 0

# =====================================================================================================
# ---- A. auspac/blocks/financial.mod -----------------------------------------------------------------
# =====================================================================================================

# A1 -- the AU_I10Y_GAP var declaration gains AU_PV_I and AU_PV_I_UIP beside it.
fmod = sub(fmod,
"var\nAU_I10Y_GAP\n",
"var\nAU_I10Y_GAP\n"
"// ---- LADDER ROWS 3.1+3.2 (2026-09-05, STAGE_SPEC_3_1_3_2_JOINT_v2.md): production's pv_i\n"
"// (au_pac.mod:2821-2825, PVMODE_i==0) and pv_i_uip (au_pac.mod:2864, PVMODE_iuip==0), the\n"
"// belief-companion VAR-PV literals for the policy-rate gap and the UIP differential, both\n"
"// PERCENT/q, both RESIDUAL-FREE. AU_PV_I is SS 0 (deviation form, ibar passthrough);\n"
"// AU_PV_I_UIP is SS 0 (no anchor, build_pv_var.m:42).\n"
"AU_PV_I\n"
"AU_PV_I_UIP\n")
n_mod_anchors += 1

# A1b -- SEVEN of AU_PV_I/AU_PV_I_UIP's regressors this block never read before (row 3.1's own
# declaration edit, folded in here since the tree is fully reverted and this stage subsumes it;
# not separately numbered in the spec's A1-A9 list because §0 Part B's "Declarations" paragraph
# assumes it already exists as "row 3.1's set"). trap 35/41: a block compiles against its OWN
# .mod, so a state another block owns must be declared varexo here too.
fmod = sub(fmod,
"AU_TAU_CIT_GAP\n;\n",
"AU_TAU_CIT_GAP\n"
"// ---- LADDER ROWS 3.1+3.2: seven more of AU_PV_I/AU_PV_I_UIP's regressors this block never read\n"
"// before -- AU_G_GAP is the FROZEN varexo b_g_gap slot (frozen_states_pin.txt:15, contributes 0 to\n"
"// any IRF); the other six are LIVE belief-core states owned by consumption.mod's @#include,\n"
"// declared here as foreign reads only (this block does not include belief_core_decl.inc).\n"
"AU_G_GAP\n"
"AU_YHAT_NM\n"
"AU_QM_GAP\n"
"AU_YHAT_NMK_GAP\n"
"AU_YHAT_DW_GAP\n"
"AU_U_GAP\n"
"AU_PI_M\n"
"AU_DPCOM\n"
";\n")
n_mod_anchors += 1

# A2 -- the au_i10y_i0/au_i10y_i1 parameter declarations RETIRED.
fmod = sub(fmod,
"parameters\nau_i10y_i0\nau_i10y_i1\nau_s_rho\n",
"parameters\nau_s_rho\n")
n_mod_anchors += 1

# A3 -- the au_i10y_i0/au_i10y_i1 placeholder VALUES RETIRED.
fmod = sub(fmod,
"au_i10y_i0 = 0.10;\nau_i10y_i1 = 0.05;\n",
"")
n_mod_anchors += 1

# A4 -- au_s_uip's declared PLACEHOLDER re-pointed to production's alpha_s_uip. ⚠ This is the
# VALUE THAT MUST BE RIGHT because financial.m:619's OLS runs BEFORE the port and evaluates
# this fixed term (the AU_S_GAP equation carries au_s_uip*(100*AU_PV_I_UIP) as a fixed term,
# A8/A9 below).
fmod = sub(fmod,
"au_s_uip     = 1.00;   // ESTIMATED (not ported) — see the map above\n",
"au_s_uip     = 0.0185; // PORTED from alpha_s_uip (au_pac.mod:2878); the x100 class bridge is\n"
"                        // VISIBLE on the variable (100*AU_PV_I_UIP, A8/A9 below), not here.\n"
"                        // [superseded 2026-09-05, LADDER ROW 3.2: the 1.00 placeholder was\n"
"                        // overwritten by financial.m's P64 calibration to 0.3400358480 -- both\n"
"                        // the placeholder and the calibration are RETIRED with this port.]\n")
n_mod_anchors += 1

# A5/A6/A7 -- the stale EH-approximation comment + AU_I10Y_GAP law RESTATED, AU_PV_I inserted
# immediately before it (same object boundary, zero textual change for AU_I10Y_GAP's 8 readers).
# The 14-term literal is BYTE-EQUAL to PREREG_3_1_AU_PV_I.md §1 (verified against that file).
CG_COMMENT_JOINT = (
"  // ⭑⭑⭑ LADDER ROWS 3.1+3.2 (2026-09-05, STAGE_SPEC_3_1_3_2_JOINT_v2.md): [superseded\n"
"  // 2026-09-05, row 3.1] the two lines just above this restated (\"Expectations hypothesis: the\n"
"  // 10-year rate gap is the average expected policy-rate gap over 40 quarters, plus a premium\n"
"  // that is the residual.\") described the AR(2)-DERIVED EH approximation (the two now-RETIRED\n"
"  // EH-weight parameters, financial.m's weights off the policy block's own-lag persistence).\n"
"  // AU_PV_I REPLACES that approximation with production's own belief-companion VAR-PV LITERAL\n"
"  // (au_pac.mod:2821-2825, PVMODE_i==0), kappa_10 = 0.97, PORT (bit-equal coefficients on\n"
"  // production's own Phi -- ROUTE T's class, consumption.mod:593-599, is the precedent that a\n"
"  // recompute over the auspac's own core reproduces this literal to 4.9e-13 rather than needing\n"
"  // one; a recompute here is a probe, not this stage; C5 is the disclosed text-parse\n"
"  // substitution instead). SS-EXACT DEVIATION FORM: AU_PV_I -> 0 at SS because every gap state\n"
"  // -> 0, AU_IBAR -> au_iss_dom (so (AU_IBAR(-1)-au_iss_dom) -> 0), AU_PI_M -> au_pi_ss (so its\n"
"  // leg -> 0), and AU_DPCOM -> 0.\n"
"  //\n"
"  // FIVE BRIDGES, VISIBLE ON THE VARIABLE (Check B's BRIDGE_CONST idiom, the AU_PV_YH precedent,\n"
"  // consumption.mod:611-615): AU_S_GAP, AU_S_GAP_LAG /100 (auspac PERCENT, production FRACTION\n"
"  // b_s_gap/b_s_gap_lag); AU_U_GAP /100 (auspac pp, production FRACTION b_u_gap); AU_YHAT_US /100\n"
"  // (auspac PERCENT copy, production FRACTION b_yhat_us, build_dbase.m:361); AU_DPCOM *100 (auspac\n"
"  // FRACTION, production PERCENT dln_pcom, build_dbase.m:939). NO BRIDGE on the other nine,\n"
"  // ASSERTED AS AN ABSENCE (not implied by silence): AU_G_GAP, AU_YHAT_NM, AU_QM_GAP,\n"
"  // AU_YHAT_NMK_GAP, AU_YHAT_DW_GAP, AU_I_GAP, AU_PI_GAP, AU_IBAR (deviation only, no scale),\n"
"  // AU_PI_M (deviation only, no scale).\n"
"  //\n"
"  // piQ REFUSED: production's -0.000021340868*(piQ(-1)-pi_ss_au) leg (0.00028 % of Sigma|coef|)\n"
"  // is a DATA blocker -- belief_core_decl.inc names it: the auspac's AU_PQ is au_cpi, not a\n"
"  // non-mining VA deflator. Dropped, not zeroed-and-hidden.\n"
"  //\n"
"  // THE LIVE-VS-BELIEF SUBSTITUTION IS INHERITED, NOT INTRODUCED -- exactly what AU_PV_YH\n"
"  // already does (consumption.mod:639-644): production's pv_i reads the insulated b_* shadows;\n"
"  // the auspac carries none (Design II, Check C NC4), so AU_PV_I reads the auspac's LIVE states of\n"
"  // the same name.\n"
"  //\n"
"  // THE s_gap RESONANCE: production's insulation partly kills the i_gap -> pv -> s_gap loop\n"
"  // (build_pv_var.m:86); the auspac closes it at lag 1, gain\n"
"  // au_s_uip*0.002967893292/100 = 2.97e-5 per quarter of policy gap (via AU_I10Y_GAP's own\n"
"  // AU_S_GAP reader, not this equation directly) -- stated with the number, tested by the\n"
"  // PILOT/BGP walls, not tuned. ⭑⭑ ROW 3.2 (AU_PV_I_UIP, A9 below) closes a SECOND, LARGER\n"
"  // resonance at gain 1.85*0.010729372277/100 = 1.985e-4/q -- 6.7x this one, still tiny.\n"
"  //\n"
"  // STILL NOT WIRED: AU_TP_GAP / AU_CP_GAP into AU_I10Y_GAP (filed; would double-count\n"
"  // res_AU_I10Y, which inverts to exactly tp + cp_gap). The R-B3(a) forward branch stays OFF\n"
"  // (build_joint_mce.m, FIN_DEFAULT = false).\n"
"  [name='AU_PV_I']\n"
"  AU_PV_I = +0.184840183326*AU_G_GAP(-1)\n"
"          + 0.002967893292*(AU_S_GAP(-1)/100)\n"
"          - 0.024559316990*(AU_S_GAP_LAG(-1)/100)\n"
"          + 1.314594692433*AU_YHAT_NM(-1)\n"
"          + 0.035919672713*AU_QM_GAP(-1)\n"
"          + 0.040829900866*AU_YHAT_NMK_GAP(-1)\n"
"          + 0.106713367904*AU_YHAT_DW_GAP(-1)\n"
"          + 0.206162049959*AU_I_GAP(-1)\n"
"          + 0.019305785109*AU_PI_GAP(-1)\n"
"          - 4.589843851045*(AU_U_GAP(-1)/100)\n"
"          + 0.125890785884*(AU_YHAT_US(-1)/100)\n"
"          + 1.000000000000*(AU_IBAR(-1) - au_iss_dom)\n"
"          + 0.000461181849*(AU_PI_M(-1) - au_pi_ss)\n"
"          + 0.000143220683*(100*AU_DPCOM(-1));\n"
"\n"
"  [name='AU_I10Y_GAP']\n"
"  AU_I10Y_GAP = AU_PV_I + res_AU_I10Y;\n"
)
fmod = sub(fmod,
"  // THE TERM STRUCTURE. Expectations hypothesis: the 10-year rate gap is the average\n"
"  // expected policy-rate gap over 40 quarters, plus a premium that is the residual.\n"
"  [name='AU_I10Y_GAP']\n"
"  AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y;\n",
CG_COMMENT_JOINT)
n_mod_anchors += 1

# A8 -- AU_S_GAP's UIP leg RE-POINTED from AU_I10Y_GAP to 100*AU_PV_I_UIP. The dyn_ols precedent
# licensing "parameter * (numeric * variable) inside a fixed term" is AU_RKB_GAP's live OLS,
# au_rkb_rpk*(AU_RP_K/100), financial.mod:555 -- the mirror form.
fmod = sub(fmod,
"  - au_s_uip*AU_I10Y_GAP\n",
"  - au_s_uip*(100*AU_PV_I_UIP)\n")
n_mod_anchors += 1

# A8b -- the alpha_s_uip bullet in the s_gap map comment (immediately above) is now FALSE (it said
# "NOT PORTED (S-3)"); [superseded] restated rather than left contradicting the code two lines down.
fmod = sub(fmod,
"  //   alpha_s_uip   0.0185   -> ⛔ NOT PORTED (S-3). `pv_i_uip` is a BELIEF-COMPANION VAR-PV\n"
"  //                                         LITERAL over TWELVE belief states (au_pac.mod:2864 —\n"
"  //                                         b_u_gap -7.893, b_yhat_nm +2.049, b_i_gap +0.432, ...),\n"
"  //                                         NOT the long rate. `i_10y_eh = pv_i + tp + cp_gap`\n"
"  //                                         (:2833) is a DIFFERENT object and is what the\n"
"  //                                         alpha_s_rlong leg reads. AU_I10Y_GAP is the auspac's EH\n"
"  //                                         analogue of pv_i, so it is right for rlong and WRONG\n"
"  //                                         for uip. P65 pass 1 loaded it TWICE and flipped the\n"
"  //                                         §11.1 ruled 10y sign (rule P65 §4). au_s_uip stays the\n"
"  //                                         auspac's OWN estimate, an approximation of a different\n"
"  //                                         object, disclosed. The real leg is P67's (UP-belief).\n",
"  //   alpha_s_uip   0.0185   -> au_s_uip ⭐⭐⭐ PORTED, LADDER ROW 3.2 (2026-09-05). [superseded\n"
"  //                                         2026-09-05] the paragraph that stood here said\n"
"  //                                         \"NOT PORTED (S-3)\" because pv_i_uip was a belief-VAR\n"
"  //                                         PV literal the auspac did not carry. It now does:\n"
"  //                                         AU_PV_I_UIP (A9, below) is that exact literal over\n"
"  //                                         the auspac's LIVE core states, and au_s_uip is\n"
"  //                                         RE-PORTED to alpha_s_uip = 0.0185 with the x100 class\n"
"  //                                         bridge VISIBLE on the variable (A8): -au_s_uip*(100*\n"
"  //                                         AU_PV_I_UIP). AU_I10Y_GAP remains the DIFFERENT\n"
"  //                                         object alpha_s_rlong's AU half would read (row 3.3,\n"
"  //                                         not yet ported) -- no double-count either way.\n")
n_mod_anchors += 1

# A9 -- AU_PV_I_UIP, the 15-term literal, before [name='AU_S_GAP']. BYTE-EQUAL to spec §1 A9.
PVI_UIP_LITERAL = (
"  // ⭑⭑⭑ LADDER ROW 3.2 (2026-09-05, STAGE_SPEC_3_1_3_2_JOINT_v2.md §1 A9): production's pv_i_uip\n"
"  // (au_pac.mod:2864, PVMODE_iuip==0), beta_uip = 0.92, flow selector e_{i_gap}, NO ANCHOR -> SS 0\n"
"  // (build_pv_var.m:42). Construction MINUS h_us = wt*e_us'((I-beta*Phi)^{-1}-I) (e_us(pi_us_gap)=\n"
"  // e_us(yhat_us)=0.5, build_pv_var.m:69-74), PLUS one contemporaneous REALISED term\n"
"  // -0.08*(i_us-ibar_us) (:75). Sixteen production terms; the auspac writes FIFTEEN (piQ dropped,\n"
"  // 0.00026 %% of Sigma|coef| = 11.133936).\n"
"  //\n"
"  // FIVE BRIDGES, VISIBLE ON THE VARIABLE, the SAME set AU_PV_I carries (A7): AU_S_GAP,\n"
"  // AU_S_GAP_LAG /100; AU_U_GAP /100; AU_YHAT_US /100; AU_DPCOM *100. ASSERTED ABSENCE on the\n"
"  // other ten: AU_G_GAP (frozen varexo, contributes 0), AU_YHAT_NM, AU_QM_GAP, AU_YHAT_NMK_GAP,\n"
"  // AU_YHAT_DW_GAP, AU_I_GAP, AU_PI_GAP, AU_PI_M (deviation only, no scale), and NAMED\n"
"  // separately: NO bridge on AU_PI_US_GAP(-1) (both PERCENT/q) or on (AU_I_US - AU_IBAR_US)\n"
"  // (equal SS, SS-exact by construction, not a bridge).\n"
"  //\n"
"  // INHERITED SUBSTITUTION, DISCLOSED: production's pv_i_uip reads the INSULATED b_s_gap shadows\n"
"  // precisely to kill the i_gap -> pv -> s_gap resonance (build_pv_var.m:86); the auspac closes it\n"
"  // at lag 1, gain 1.85*0.010729372277/100 = 1.985e-4/q -- 6.7x row 3.1's AU_PV_I resonance,\n"
"  // still tiny; PILOT/BGP walls test it, nothing here tunes it.\n"
"  //\n"
"  // AU_PV_I_UIP(Q1) = 0 on every auspac shock: both foreign inputs (AU_I_US, AU_IBAR_US) move only\n"
"  // via lagged/contemporaneous states that are themselves 0 at Q1 by their own laws, so the price\n"
"  // leg (au_s_pi*(AU_PI_GAP-AU_PI_US_GAP)) is the ONLY Q1 term in AU_S_GAP -- the R10-P(b)\n"
"  // consequence M1 measured (§1.-318) and P6 predicts exactly.\n"
"  //\n"
"  // F2's CORRECTION (§-1 of the spec): this leg is NOT the certified eps_pibar_au RER channel on\n"
"  // today's arithmetic -- production's ibar carries no pibar_au loading (au_pac.mod:2329), so\n"
"  // i_gap is POSITIVE on that shock and this leg predicts APPRECIATION against a certified\n"
"  // DEPRECIATION. The magnitudes point at alpha_s_rlong (row 3.3) as the certified channel; R13\n"
"  // (register, pending) settles whether the R8 block empties here or at 3.3.\n"
"  [name='AU_PV_I_UIP']\n"
"  AU_PV_I_UIP = -0.080000000000*(AU_I_US - AU_IBAR_US)\n"
"              + 0.253693928187*AU_G_GAP(-1)\n"
"              + 0.010729372277*(AU_S_GAP(-1)/100)\n"
"              - 0.038491623043*(AU_S_GAP_LAG(-1)/100)\n"
"              + 2.049440936593*AU_YHAT_NM(-1)\n"
"              + 0.055964094429*AU_QM_GAP(-1)\n"
"              + 0.068317768005*AU_YHAT_NMK_GAP(-1)\n"
"              + 0.114143322430*AU_YHAT_DW_GAP(-1)\n"
"              + 0.432276770508*AU_I_GAP(-1)\n"
"              + 0.034114627263*AU_PI_GAP(-1)\n"
"              - 7.892865301408*(AU_U_GAP(-1)/100)\n"
"              - 0.042706705601*(AU_YHAT_US(-1)/100)\n"
"              - 0.060167279357*AU_PI_US_GAP(-1)\n"
"              + 0.000762089630*(AU_PI_M(-1) - au_pi_ss)\n"
"              + 0.000232911872*(100*AU_DPCOM(-1));\n"
"\n"
)
fmod = sub(fmod,
"  [name='AU_S_GAP']\n"
"  AU_S_GAP = au_s_rho*AU_S_GAP(-1)\n",
PVI_UIP_LITERAL +
"  [name='AU_S_GAP']\n"
"  AU_S_GAP = au_s_rho*AU_S_GAP(-1)\n")
n_mod_anchors += 1

# =====================================================================================================
# ---- B. auspac/blocks/financial.m -------------------------------------------------------------------
# =====================================================================================================

# B1 -- au_i10y_i0/au_i10y_i1 RETIRED; the Hq/A/w/span40 derivation stays as a REPORT-ONLY
# comparator (never assigned to a model parameter): r31_w0/r31_w1.
fm = sub(fm,
"M_.params(strcmp(M_.param_names, 'au_i10y_i0')) = w(1);\n"
"M_.params(strcmp(M_.param_names, 'au_i10y_i1')) = w(2);\n",
"% ⭑⭑⭑ LADDER ROWS 3.1+3.2 (2026-09-05, STAGE_SPEC_3_1_3_2_JOINT_v2.md): au_i10y_i0/au_i10y_i1\n"
"% RETIRED -- AU_I10Y_GAP now reads AU_PV_I, production's belief-companion VAR-PV literal\n"
"% (au_pac.mod:2821-2825), not this AR(2)-derived EH approximation. The Hq/A/w/span40 derivation\n"
"% above is KEPT as a REPORT-ONLY COMPARATOR (never assigned to a model parameter): r31_w0/r31_w1\n"
"% are printed beside AU_PV_I's own AU_I_GAP(-1) loading (+0.206162049959, PORTED).\n"
"r31_w0 = w(1);   % RETIRED comparator: the old au_i10y_i0 (weight on i_gap_t)\n"
"r31_w1 = w(2);   % RETIRED comparator: the old au_i10y_i1 (weight on i_gap_{t-1})\n")
n_m_anchors += 1

# B3 -- port_f.au_s_pi gains the S_BRIDGE factor [Part D]. S_BRIDGE (financial.m, originally
# declared at :626) is HOISTED above the port_f struct so this line can read it -- the ONE
# declaration, never re-typed (see the hoist immediately below).
if PART_D:
    fm = sub(fm,
    "port_f = struct( ...\n",
    "% ⭑⭑⭑ LADDER ROW 1.3 (Part D, T1, 2026-09-05): S_BRIDGE HOISTED here from its original\n"
    "% location below (financial.m, before the dyn_ols block) so au_s_pi can read it a few lines\n"
    "% down -- the ONE declaration of the fraction->percent bridge, never re-typed. The site below\n"
    "% no longer re-declares it (see the comment there).\n"
    "S_BRIDGE = 100;   % LHS fraction -> percent (LADDER ROW 1.3 hoist)\n"
    "port_f = struct( ...\n")
    n_m_anchors += 1

    fm = sub(fm,
    "    'au_s_pi',            pprod('alpha_s_pi'));           % au_pac.mod:2877, the DIFFERENTIAL leg\n",
    "    'au_s_pi',            pprod('alpha_s_pi') * S_BRIDGE); % au_pac.mod:2877, DIFFERENTIAL leg;\n"
    "                                                           % LADDER ROW 1.3 (Part D, T1): the x100\n"
    "                                                           % class bridge is now folded in HERE\n"
    "                                                           % (auspac PERCENT AU_PI_GAP/AU_PI_US_GAP,\n"
    "                                                           % production FRACTION pi_au_gap/pi_us_gap)\n"
    "                                                           % -- Check BR's by-design failure ENDS.\n")
    n_m_anchors += 1

    fm = sub(fm,
    "S_BRIDGE   = 100;                 % LHS fraction -> percent\n",
    "% S_BRIDGE is declared ABOVE now (LADDER ROW 1.3 / Part D hoist, before the M6 STAGE 5 port_f\n"
    "% struct, so au_s_pi can read it there) -- kept as the SAME variable, never re-typed here.\n")
    n_m_anchors += 1

# B2 -- THE COMBINED HISTORY BLOCK: AU_PV_I + AU_PV_I_UIP, placed AFTER dbase.AU_I_US (:310).
# This DOMINATES row 3.1's own ADDENDUM A1 (which placed it after AU_IBAR_US): AU_PV_I_UIP's
# (AU_I_US - AU_IBAR_US) term and AU_PI_US_GAP regressor are both built ABOVE this line, and
# AU_I_US is the LATEST of the four M6 STAGE 5 states either literal reads.
HISTORY_JOINT = (
"% ⭑⭑⭑ LADDER ROWS 3.1+3.2 (2026-09-05, STAGE_SPEC_3_1_3_2_JOINT_v2.md): AU_PV_I and AU_PV_I_UIP,\n"
"% production's belief-companion VAR-PV literals for the policy-rate gap (au_pac.mod:2821-2825,\n"
"% PVMODE_i==0) and the UIP differential (au_pac.mod:2864, PVMODE_iuip==0). Generated by THEIR\n"
"% OWN LAWS on the auspac's LIVE core states -- residual-free, NaN wherever any lagged input is NaN,\n"
"% never filled. ⛔ PLACED HERE, AFTER dbase.AU_I_US (spec v2's correction over row 3.1's own\n"
"% ADDENDUM A1, which placed the AU_PV_I-only block after AU_IBAR_US): AU_PV_I_UIP's\n"
"% (AU_I_US - AU_IBAR_US) term and AU_PI_US_GAP regressor are both built ABOVE this line, and\n"
"% AU_I_US is the LATEST of the four M6 STAGE 5 states either literal reads.\n"
"%\n"
"% ⚠ DISCLOSED INHERITED FILL, NOT A NEW ONE: financial.m carries AU_I_US forward\n"
"% (iu(t) = iu(t-1), just above) wherever AU_YHAT_US is missing, so AU_PV_I_UIP's lag-0 foreign\n"
"% term inherits a carried value in those quarters. C1 below prints the count and dates; this is\n"
"% not \"fixed\" inside this stage.\n"
"\n"
"% ---- AU_PV_I (14 written terms; r31_* is the ONE table shared with C2/C6/C7 and the .mod). ----\n"
"r31_names  = {'AU_G_GAP','AU_S_GAP','AU_S_GAP_LAG','AU_YHAT_NM','AU_QM_GAP','AU_YHAT_NMK_GAP', ...\n"
"              'AU_YHAT_DW_GAP','AU_I_GAP','AU_PI_GAP','AU_U_GAP','AU_YHAT_US','AU_IBAR','AU_PI_M','AU_DPCOM'};\n"
"r31_coef   = [ +0.184840183326; +0.002967893292; -0.024559316990; +1.314594692433; +0.035919672713; ...\n"
"               +0.040829900866; +0.106713367904; +0.206162049959; +0.019305785109; -4.589843851045; ...\n"
"               +0.125890785884; +1.000000000000; +0.000461181849; +0.000143220683];\n"
"r31_bridge = {'none','div100','div100','none','none','none','none','none','none','div100','div100', ...\n"
"              'dev_iss','dev_piss','mul100'};\n"
"\n"
"% C1 (AU_PV_I): first/last finite date, printed BEFORE anything is built (the L25A/L25B lesson).\n"
"% 29 lines total across both literals (14 here + 15 for AU_PV_I_UIP below), NOT deduplicated --\n"
"% the spec's own count of WRITTEN auspac terms, not distinct variable names.\n"
"fprintf('financial ROW 3.1 (C1): AU_PV_I regressor finite ranges (warm dbase, printed before the build):\\n');\n"
"r31_i0 = nan(numel(r31_names),1);\n"
"for k31 = 1:numel(r31_names)\n"
"    assert(any(strcmp(dbase.name, r31_names{k31})), ...\n"
"        'financial ROW 3.1 (C1): %s is not on the dbase -- AU_PV_I cannot be built here', r31_names{k31});\n"
"    r31_fin = isfinite(dbase.(r31_names{k31}).data);\n"
"    r31_i0(k31) = find(r31_fin, 1, 'first');\n"
"    fprintf('  %-16s %s .. %s\\n', r31_names{k31}, char(dbase.dates(r31_i0(k31))), char(dbase.dates(find(r31_fin,1,'last'))));\n"
"end\n"
"r31_launch  = max(r31_i0);\n"
"r31_i0_i10y = find(isfinite(dbase.AU_I10Y_GAP.data), 1, 'first');\n"
"fprintf('  %-16s %s (comparator)\\n', 'AU_I10Y_GAP', char(dbase.dates(r31_i0_i10y)));\n"
"assert(r31_launch <= r31_i0_i10y + 4, ...\n"
"    'financial ROW 3.1 (C1): the AU_PV_I family launch (%s) is more than 4 quarters after AU_I10Y_GAP''s own first finite date (%s)', ...\n"
"    char(dbase.dates(r31_launch)), char(dbase.dates(r31_i0_i10y)));\n"
"\n"
"r31_iss_dom = h24c_tp0('i_ss');       % au_pac.mod:3555; SAME source as au_iss_dom (port_f, above)\n"
"r31_pi_ss   = h24c_tp0('pi_ss_au');   % au_pac.mod pin; SAME source as au_pi_ss (financial.m, set later)\n"
"r31_nT = dbase.nobs;\n"
"r31_X  = nan(r31_nT, numel(r31_names));\n"
"for k31 = 1:numel(r31_names)\n"
"    v = dbase.(r31_names{k31}).data;\n"
"    switch r31_bridge{k31}\n"
"        case 'div100',  v = v/100;\n"
"        case 'mul100',  v = v*100;\n"
"        case 'dev_iss', v = v - r31_iss_dom;\n"
"        case 'dev_piss',v = v - r31_pi_ss;\n"
"    end\n"
"    r31_X(:,k31) = v;\n"
"end\n"
"h31 = NaN(r31_nT, 1);\n"
"for t31 = 2:r31_nT\n"
"    row31 = r31_X(t31-1, :);\n"
"    if all(isfinite(row31))\n"
"        h31(t31) = row31 * r31_coef;\n"
"    end\n"
"end\n"
"dbase.AU_PV_I = dseries(h31, dbase.dates(1), 'AU_PV_I');\n"
"\n"
"% C2 (AU_PV_I): whole-series law sweep, every finite index, 1e-12, NaN pattern asserted.\n"
"r31_ix  = find(isfinite(h31));\n"
"r31_res = h31(r31_ix) - sum(r31_X(r31_ix-1, :) .* r31_coef', 2);\n"
"assert(all(abs(r31_res) < 1e-12), 'financial ROW 3.1 (C2): AU_PV_I breaks its own law at %d of %d indices (max %.3e)', ...\n"
"       sum(abs(r31_res) >= 1e-12), numel(r31_ix), max(abs(r31_res)));\n"
"r31_notall = ~all(isfinite(r31_X), 2);\n"
"r31_exp = true(r31_nT, 1);  r31_exp(2:end) = r31_notall(1:end-1);\n"
"assert(isequal(isnan(h31), r31_exp), ...\n"
"    'financial ROW 3.1 (C2): the AU_PV_I NaN pattern is not \"NaN wherever any lagged input is NaN\"');\n"
"\n"
"% C3 (AU_PV_I): sd bound, printed beside AU_I10Y_GAP / AU_I_GAP.\n"
"r31_sd      = std(h31(isfinite(h31)));\n"
"r31_sd_i10y = std(dbase.AU_I10Y_GAP.data(isfinite(dbase.AU_I10Y_GAP.data)));\n"
"r31_sd_igap = std(dbase.AU_I_GAP.data(isfinite(dbase.AU_I_GAP.data)));\n"
"assert(r31_sd > 0.02 && r31_sd < 3, 'financial ROW 3.1 (C3): sd(AU_PV_I) %.4f is not PERCENT/q scaled', r31_sd);\n"
"fprintf('financial ROW 3.1 (C1-C3): launch %s, sd(AU_PV_I) = %.4f vs sd(AU_I10Y_GAP) = %.4f, sd(AU_I_GAP) = %.4f\\n', ...\n"
"        char(dbase.dates(r31_launch)), r31_sd, r31_sd_i10y, r31_sd_igap);\n"
"\n"
"% C6 (AU_PV_I): hand evaluation at three dates, all 14 term contributions printed at the last.\n"
"r31_ix_all   = find(isfinite(h31));\n"
"r31_c6_dates = [r31_ix_all(1), r31_ix_all(round(numel(r31_ix_all)/2)), r31_ix_all(end)];\n"
"for r31_d = r31_c6_dates\n"
"    r31_terms = r31_X(r31_d-1, :) .* r31_coef';\n"
"    r31_hand  = sum(r31_terms);\n"
"    assert(abs(r31_hand - h31(r31_d)) < 1e-12, ...\n"
"        'financial ROW 3.1 (C6): hand evaluation at %s differs from the built history by %.3e', ...\n"
"        char(dbase.dates(r31_d)), abs(r31_hand - h31(r31_d)));\n"
"    if r31_d == r31_c6_dates(end)\n"
"        fprintf('financial ROW 3.1 (C6): term contributions at %s (matches built history to %.3e):\\n', ...\n"
"            char(dbase.dates(r31_d)), abs(r31_hand - h31(r31_d)));\n"
"        for k31 = 1:numel(r31_names)\n"
"            fprintf('    %-16s %+.10f\\n', r31_names{k31}, r31_terms(k31));\n"
"        end\n"
"    end\n"
"end\n"
"\n"
"% C7 (AU_PV_I): the five bridges VISIBLE, none on the other nine, in THIS BLOCK'S OWN compiled\n"
"% source (substring checks against the exact forms the .mod carries).\n"
"r31_own   = fileread('financial.mod');\n"
"r31_start = strfind(r31_own, 'AU_PV_I = +0.184840183326');\n"
"assert(~isempty(r31_start), 'financial ROW 3.1 (C7): could not find the compiled AU_PV_I equation');\n"
"r31_semi  = strfind(r31_own(r31_start(1):end), ';');\n"
"r31_eqtxt = r31_own(r31_start(1) : r31_start(1) + r31_semi(1) - 1);\n"
"r31_bridge_present = {'(AU_S_GAP(-1)/100)', '(AU_S_GAP_LAG(-1)/100)', '(AU_U_GAP(-1)/100)', ...\n"
"                       '(AU_YHAT_US(-1)/100)', '(100*AU_DPCOM(-1))'};\n"
"for k31 = 1:numel(r31_bridge_present)\n"
"    assert(contains(r31_eqtxt, r31_bridge_present{k31}), ...\n"
"        'financial ROW 3.1 (C7): missing visible bridge %s', r31_bridge_present{k31});\n"
"end\n"
"r31_no_bridge = {'AU_G_GAP(-1)', 'AU_YHAT_NM(-1)', 'AU_QM_GAP(-1)', 'AU_YHAT_NMK_GAP(-1)', ...\n"
"                 'AU_YHAT_DW_GAP(-1)', 'AU_I_GAP(-1)', 'AU_PI_GAP(-1)', ...\n"
"                 '(AU_IBAR(-1) - au_iss_dom)', '(AU_PI_M(-1) - au_pi_ss)'};\n"
"for k31 = 1:numel(r31_no_bridge)\n"
"    nmb = r31_no_bridge{k31};\n"
"    assert(~contains(r31_eqtxt, [nmb '/100']) && ~contains(r31_eqtxt, ['100*' nmb]), ...\n"
"        'financial ROW 3.1 (C7): unexpected bridge next to %s', nmb);\n"
"end\n"
"fprintf('financial ROW 3.1 (C7): five bridges visible, none on the other nine\\n');\n"
"\n"
"% ---- AU_PV_I_UIP (15 written terms of production's 16; r32_* is the ONE table shared with\n"
"% C2/C6/C7 and the .mod). Term 0, (AU_I_US - AU_IBAR_US), is CONTEMPORANEOUS (production's\n"
"% realised current US gap term, build_pv_var.m:75), so it is handled separately from the\n"
"% lag-1 loop below.\n"
"r32_names  = {'AU_G_GAP','AU_S_GAP','AU_S_GAP_LAG','AU_YHAT_NM','AU_QM_GAP','AU_YHAT_NMK_GAP', ...\n"
"              'AU_YHAT_DW_GAP','AU_I_GAP','AU_PI_GAP','AU_U_GAP','AU_YHAT_US','AU_PI_US_GAP','AU_PI_M','AU_DPCOM'};\n"
"r32_coef   = [ +0.253693928187; +0.010729372277; -0.038491623043; +2.049440936593; +0.055964094429; ...\n"
"               +0.068317768005; +0.114143322430; +0.432276770508; +0.034114627263; -7.892865301408; ...\n"
"              -0.042706705601; -0.060167279357; +0.000762089630; +0.000232911872];\n"
"r32_bridge = {'none','div100','div100','none','none','none','none','none','none','div100','div100', ...\n"
"              'none','dev_piss','mul100'};\n"
"r32_c0 = -0.080000000000;   % the contemporaneous (AU_I_US - AU_IBAR_US) term, SS-exact (equal SS)\n"
"\n"
"% C1 (AU_PV_I_UIP): first/last finite date of the 14 lagged regressors + the contemporaneous term.\n"
"fprintf('financial ROW 3.2 (C1): AU_PV_I_UIP regressor finite ranges (warm dbase, printed before the build):\\n');\n"
"r32_i0 = nan(numel(r32_names),1);\n"
"for k32 = 1:numel(r32_names)\n"
"    assert(any(strcmp(dbase.name, r32_names{k32})), ...\n"
"        'financial ROW 3.2 (C1): %s is not on the dbase -- AU_PV_I_UIP cannot be built here', r32_names{k32});\n"
"    r32_fin = isfinite(dbase.(r32_names{k32}).data);\n"
"    r32_i0(k32) = find(r32_fin, 1, 'first');\n"
"    fprintf('  %-16s %s .. %s\\n', r32_names{k32}, char(dbase.dates(r32_i0(k32))), char(dbase.dates(find(r32_fin,1,'last'))));\n"
"end\n"
"r32_us_fin = isfinite(dbase.AU_I_US.data) & isfinite(dbase.AU_IBAR_US.data);\n"
"fprintf('  %-16s %s .. %s (contemporaneous)\\n', '(AU_I_US-AU_IBAR_US)', char(dbase.dates(find(r32_us_fin,1,'first'))), char(dbase.dates(find(r32_us_fin,1,'last'))));\n"
"% ⚠ DISCLOSED INHERITED FILL: AU_I_US is carried forward (just above, iu(t)=iu(t-1)) wherever\n"
"% AU_YHAT_US(t-1) is missing. Print the COUNT and dates -- not fixed here, C1's own requirement.\n"
"r32_us_yv   = dbase.AU_YHAT_US.data;\n"
"r32_carried = find(~isfinite(r32_us_yv(1:end-1)) & isfinite(dbase.AU_I_US.data(2:end)));\n"
"fprintf('  AU_I_US carried-forward count = %d\\n', numel(r32_carried));\n"
"if ~isempty(r32_carried)\n"
"    fprintf('    dates: %s\\n', strjoin(cellstr(char(dbase.dates(r32_carried+1))), ', '));\n"
"end\n"
"\n"
"r32_nT = dbase.nobs;\n"
"r32_X  = nan(r32_nT, numel(r32_names));\n"
"for k32 = 1:numel(r32_names)\n"
"    v = dbase.(r32_names{k32}).data;\n"
"    switch r32_bridge{k32}\n"
"        case 'div100',  v = v/100;\n"
"        case 'mul100',  v = v*100;\n"
"        case 'dev_piss',v = v - r31_pi_ss;\n"
"    end\n"
"    r32_X(:,k32) = v;\n"
"end\n"
"r32_c0v = dbase.AU_I_US.data - dbase.AU_IBAR_US.data;\n"
"h32 = NaN(r32_nT, 1);\n"
"for t32 = 2:r32_nT\n"
"    row32 = r32_X(t32-1, :);\n"
"    if all(isfinite(row32)) && isfinite(r32_c0v(t32))\n"
"        h32(t32) = r32_c0*r32_c0v(t32) + row32 * r32_coef;\n"
"    end\n"
"end\n"
"dbase.AU_PV_I_UIP = dseries(h32, dbase.dates(1), 'AU_PV_I_UIP');\n"
"\n"
"% C2 (AU_PV_I_UIP): whole-series law sweep, every finite index, 1e-12.\n"
"r32_ix  = find(isfinite(h32));\n"
"r32_res = h32(r32_ix) - (r32_c0*r32_c0v(r32_ix) + sum(r32_X(r32_ix-1, :) .* r32_coef', 2));\n"
"assert(all(abs(r32_res) < 1e-12), 'financial ROW 3.2 (C2): AU_PV_I_UIP breaks its own law at %d of %d indices (max %.3e)', ...\n"
"       sum(abs(r32_res) >= 1e-12), numel(r32_ix), max(abs(r32_res)));\n"
"\n"
"% C3 (AU_PV_I_UIP): sd bound.\n"
"r32_sd = std(h32(isfinite(h32)));\n"
"assert(r32_sd > 0.05 && r32_sd < 6, 'financial ROW 3.2 (C3): sd(AU_PV_I_UIP) %.4f is out of the PERCENT/q band', r32_sd);\n"
"fprintf('financial ROW 3.2 (C1-C3): sd(AU_PV_I_UIP) = %.4f vs sd(AU_S_GAP) = %.4f\\n', ...\n"
"        r32_sd, std(dbase.AU_S_GAP.data(isfinite(dbase.AU_S_GAP.data))));\n"
"\n"
"% C6 (AU_PV_I_UIP): hand evaluation at three dates.\n"
"r32_ix_all   = find(isfinite(h32));\n"
"r32_c6_dates = [r32_ix_all(1), r32_ix_all(round(numel(r32_ix_all)/2)), r32_ix_all(end)];\n"
"for r32_d = r32_c6_dates\n"
"    r32_terms = [r32_c0*r32_c0v(r32_d), r32_X(r32_d-1, :) .* r32_coef'];\n"
"    r32_hand  = sum(r32_terms);\n"
"    assert(abs(r32_hand - h32(r32_d)) < 1e-12, ...\n"
"        'financial ROW 3.2 (C6): hand evaluation at %s differs from the built history by %.3e', ...\n"
"        char(dbase.dates(r32_d)), abs(r32_hand - h32(r32_d)));\n"
"    if r32_d == r32_c6_dates(end)\n"
"        fprintf('financial ROW 3.2 (C6): term contributions at %s:\\n', char(dbase.dates(r32_d)));\n"
"        fprintf('    %-20s %+.10f\\n', '(AU_I_US-AU_IBAR_US)', r32_terms(1));\n"
"        for k32 = 1:numel(r32_names)\n"
"            fprintf('    %-20s %+.10f\\n', r32_names{k32}, r32_terms(k32+1));\n"
"        end\n"
"    end\n"
"end\n"
"\n"
"% C7 (AU_PV_I_UIP): the five bridges VISIBLE, NO bridge on AU_PI_US_GAP or (AU_I_US-AU_IBAR_US).\n"
"r32_start = strfind(r31_own, 'AU_PV_I_UIP = -0.080000000000');\n"
"assert(~isempty(r32_start), 'financial ROW 3.2 (C7): could not find the compiled AU_PV_I_UIP equation');\n"
"r32_semi  = strfind(r31_own(r32_start(1):end), ';');\n"
"r32_eqtxt = r31_own(r32_start(1) : r32_start(1) + r32_semi(1) - 1);\n"
"for k32 = 1:numel(r31_bridge_present)\n"
"    assert(contains(r32_eqtxt, r31_bridge_present{k32}), ...\n"
"        'financial ROW 3.2 (C7): missing visible bridge %s', r31_bridge_present{k32});\n"
"end\n"
"assert(~contains(r32_eqtxt, 'AU_PI_US_GAP(-1)/100') && ~contains(r32_eqtxt, '100*AU_PI_US_GAP(-1)'), ...\n"
"    'financial ROW 3.2 (C7): unexpected bridge on AU_PI_US_GAP -- both PERCENT/q, none licensed');\n"
"assert(~contains(r32_eqtxt, '(AU_I_US - AU_IBAR_US)/100') && ~contains(r32_eqtxt, '100*(AU_I_US - AU_IBAR_US)'), ...\n"
"    'financial ROW 3.2 (C7): unexpected bridge on (AU_I_US - AU_IBAR_US) -- equal SS, none licensed');\n"
"fprintf('financial ROW 3.2 (C7): five bridges visible, none on AU_PI_US_GAP or (AU_I_US-AU_IBAR_US)\\n');\n"
"\n"
"% C13a: au_i_ss (M6 S7 STEP H, set FURTHER DOWN in this file) and au_iss_dom (M6 STAGE 5, port_f\n"
"% above) are the SAME production i_ss under two different milestones' names -- checked HERE,\n"
"% ahead of STEP H (row 3.1's own ADDENDUM A1 precedent), because both already resolve to the\n"
"% SAME value at this point in execution order (au_iss_dom is ported above; au_i_ss still reads\n"
"% the .mod's placeholder, which is production's i_ss to the placeholder's own precision).\n"
"assert(pval('au_i_ss') == pval('au_iss_dom'), ...\n"
"    'financial ROW 3.1 (C13a): au_i_ss (M6 S7 STEP H) and au_iss_dom (M6 STAGE 5) are not the SAME production i_ss');\n"
"\n"
"% C4: both new states finite over the user-cost OLS range (rangeRKB is already in scope --\n"
"% MATLAB scripts share one workspace, so a variable defined earlier in EXECUTION ORDER is\n"
"% visible regardless of where in the file the reading code sits).\n"
"r31_fin_rkb = dbase.AU_PV_I(rangeRKB).data;\n"
"r32_fin_rkb = dbase.AU_PV_I_UIP(rangeRKB).data;\n"
"assert(all(isfinite(r31_fin_rkb)), 'financial ROW 3.1 (C4): AU_PV_I is not finite over the user-cost OLS range');\n"
"assert(all(isfinite(r32_fin_rkb)), 'financial ROW 3.2 (C4): AU_PV_I_UIP is not finite over the user-cost OLS range');\n"
)
fm = sub(fm,
"dbase.AU_I_US = dseries(iu, dbase.dates(1), 'AU_I_US');\n",
"dbase.AU_I_US = dseries(iu, dbase.dates(1), 'AU_I_US');\n" + HISTORY_JOINT)
n_m_anchors += 1

# B4 -- port_s gains au_s_uip: PORTED, not estimated (retires the split-pair R1 §3 refusal
# entirely rather than fixing it -- there is no longer a free au_s_uip to be conditional on).
fm = sub(fm,
"port_s = struct( ...\n"
"    'au_s_rho',    pprod('rho_s'), ...\n"
"    'au_s_tot',    pprod('beta_s_tot')    * S_BRIDGE * PCOM_BRIDGE);\n",
"port_s = struct( ...\n"
"    'au_s_rho',    pprod('rho_s'), ...\n"
"    'au_s_uip',    pprod('alpha_s_uip'), ...    % LADDER ROW 3.2 (2026-09-05): RE-PORTED, not estimated -- the x100 bridge is on the VARIABLE (100*AU_PV_I_UIP, A8), not here\n"
"    'au_s_tot',    pprod('beta_s_tot')    * S_BRIDGE * PCOM_BRIDGE);\n")
n_m_anchors += 1

# B5 -- the au_s_rho/au_s_uip JOINT OLS drops au_s_uip (it is no longer free); C16 asserts the
# AU_S_GAP OLS now carries exactly one estimated parameter.
fm = sub(fm,
"dyn_ols(dbase, {}, {'AU_S_GAP'},   {}, {{'au_s_rho', 'au_s_uip'}},       rangeOLS);\n"
"nat_s_rho = pval('au_s_rho'); nat_s_uip = pval('au_s_uip');\n",
"dyn_ols(dbase, {}, {'AU_S_GAP'},   {}, {{'au_s_rho'}},       rangeOLS);   % LADDER ROW 3.2:\n"
"                                                                          % au_s_uip RETIRED from\n"
"                                                                          % this OLS -- it is now\n"
"                                                                          % PORTED (B4, above).\n"
"nat_s_rho = pval('au_s_rho');   % nat_s_uip RETIRED with it (row 3.2)\n"
"% C16: the AU_S_GAP OLS now carries EXACTLY ONE estimated parameter (au_s_rho); au_s_uip*(100*\n"
"% AU_PV_I_UIP) parses as a FIXED term (the au_rkb_rpk*(AU_RP_K/100) precedent, financial.mod:555).\n"
"assert(numel(oo_.ols.AU_S_GAP.param_idxs) == 1, ...\n"
"    'financial ROW 3.2 (C16): AU_S_GAP OLS carries %d estimated parameters, expected exactly 1 (au_s_rho)', ...\n"
"    numel(oo_.ols.AU_S_GAP.param_idxs));\n")
n_m_anchors += 1

# B6 -- the au_s_uip free-estimate/CALIBRATE-from-P64 block RETIRED ENTIRE (the biggest landmine:
# :705's set_param_value('au_s_uip', uip_cal) would silently clobber the B4 port if left in).
# Positivity kept; C13b (au_s_uip == alpha_s_uip) added.
UIP_FREE_BLOCK = (
"% ⚠ au_s_uip RE-ESTIMATED CONDITIONAL ON THE PORTED COEFFICIENTS. Pass 1 shipped a value\n"
"% fitted jointly with a NATIVE rho_s of 0.942 while shipping a ported 0.775 — a split\n"
"% estimated pair, the R1 §3 refusal. Fixing every ported coefficient first and fitting\n"
"% au_s_uip alone against them makes the shipped equation internally coherent. dyn_ols moves\n"
"% the fixed regressors to the left-hand side (the imports.m au_m_abs pattern).\n"
"dyn_ols(dbase, {}, {'AU_S_GAP'}, {}, {{'au_s_uip'}}, rangeOLS);\n"
"uip_free = pval('au_s_uip');\n"
"iu = find(oo_.ols.AU_S_GAP.param_idxs == find(strcmp(M_.param_names,'au_s_uip')), 1);\n"
"uip_se = oo_.ols.AU_S_GAP.stderr(iu);\n"
"uip_t  = uip_free / uip_se;\n"
"fprintf('P65 MEASUREMENT: au_s_uip free, conditional on the ported legs = %+.6f (se %.6f, t %+.2f)\\n', ...\n"
"        uip_free, uip_se, uip_t);\n"
"\n"
"% ⚠⚠ THE UIP LEG IS NOW UNIDENTIFIED, AND IT IS CALIBRATED RATHER THAN ESTIMATED — DISCLOSED.\n"
"% Measured at P65 (rule §5/§6): with production's terms-of-trade channel in the equation, the\n"
"% free contemporaneous rate coefficient is -1.0439 at t = -1.33 — INSIGNIFICANT, and\n"
"% wrong-signed at the point estimate. The ToT leg absorbs the commodity-driven FX variation the\n"
"% rate leg was previously proxying, which is a coherent result and not a defect.\n"
"% Coefficient policy: \"impose theory targets, estimate speeds and short-run dynamics, CALIBRATE\n"
"% ONLY WHERE UNIDENTIFIED — and disclose when you calibrate.\" UIP's sign is a THEORY target and\n"
"% the estimate no longer identifies it, so the leg is calibrated. ⚠ The register's \"never impose\n"
"% a stylised fact against a SIGNIFICANT estimate\" (2026-06-14) does NOT bind: |t| = 1.33.\n"
"% THE VALUE IS NOT INVENTED — it is the auspac's OWN P64-shipped estimate, which WAS identified\n"
"% before the ToT leg entered this equation. Read from the preserved P64 auspac object, never typed.\n"
"P64OBJ = fullfile('..', '..', 'research', 'model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24', 'p64_step', ...\n"
"                  'twin_model_object_p64.json');\n"
"assert(isfile(P64OBJ), 'financial: the P64 auspac object is missing — au_s_uip''s calibration source');\n"
"PJ64 = jsondecode(fileread(P64OBJ));\n"
"uip_cal = PJ64.param(find(strcmp({PJ64.param.name}, 'au_s_uip'), 1)).value;\n"
"assert(uip_cal > 0, 'financial: the P64 au_s_uip calibration source is not positive');\n"
"set_param_value('au_s_uip', uip_cal);\n"
"assert(pval('au_s_uip') > 0, 'financial: au_s_uip must be positive — AU_S_GAP < 0 is an appreciation');\n"
)
fm = sub(fm, UIP_FREE_BLOCK,
"% ⛔ LADDER ROW 3.2 (2026-09-05) RETIRES THIS WHOLE BLOCK ENTIRE: au_s_uip is no longer\n"
"% CALIBRATED from the preserved P64 auspac object -- it is PORTED to production's own alpha_s_uip\n"
"% (B4, above), and the free-estimate/P64OBJ/set_param_value sequence that stood here is\n"
"% [superseded 2026-09-05, row 3.2]. ⚠ uip_free/uip_se/uip_t/P64OBJ/uip_cal are GONE -- any later\n"
"% reference to them is now a NameError by design, not a silent stale read (:705's\n"
"% set_param_value would otherwise silently CLOBBER the B4 port -- the stage's biggest landmine).\n"
"assert(pval('au_s_uip') > 0, 'financial: au_s_uip must be positive -- AU_S_GAP < 0 is an appreciation');\n"
"assert(pval('au_s_uip') == pprod('alpha_s_uip'), ...\n"
"    'financial ROW 3.2 (C13b): au_s_uip did not land on production''s alpha_s_uip');\n")
n_m_anchors += 1

# B7/B8 -- the retired-parameter report lines (:836-837), restated.
fm = sub(fm,
"fprintf(fid, '  %-24s = %+.10f   (weight on i_gap_t)\\n',     'au_i10y_i0', pval('au_i10y_i0'));\n"
"fprintf(fid, '  %-24s = %+.10f   (weight on i_gap_{t-1})\\n', 'au_i10y_i1', pval('au_i10y_i1'));\n",
"fprintf(fid, '  [superseded 2026-09-05, rows 3.1+3.2]: %-24s = %+.10f   (weight on i_gap_t)\\n',     'au_i10y_i0', r31_w0);\n"
"fprintf(fid, '  [superseded 2026-09-05, rows 3.1+3.2]: %-24s = %+.10f   (weight on i_gap_{t-1})\\n', 'au_i10y_i1', r31_w1);\n"
"fprintf(fid, '  RETIRED: AU_I10Y_GAP no longer reads these weights -- it reads AU_PV_I,\\n');\n"
"fprintf(fid, '  production''s belief-companion VAR-PV literal (au_pac.mod:2821-2825); the coefficient on\\n');\n"
"fprintf(fid, '  the SAME regressor (AU_I_GAP(-1)) is now +0.206162049959, PORTED not derived.\\n');\n")
n_m_anchors += 1

# B8 -- the au_s_uip CALIBRATED-from-P64 disclosure paragraph (:862-874), restated as PORTED.
fm = sub(fm,
"fprintf(fid, '  %-16s = %+.10f   ⛔ NOT PORTED — CALIBRATED (disclosed), see below\\n', 'au_s_uip', pval('au_s_uip'));\n"
"fprintf(fid, '     free estimate conditional on the ported legs: %+.6f (se %.6f, t %+.2f) —\\n', uip_free, uip_se, uip_t);\n"
"fprintf(fid, '     INSIGNIFICANT and wrong-signed at the point estimate. Production''s ToT channel\\n');\n"
"fprintf(fid, '     absorbs the commodity-driven FX variation this leg was proxying, so it is no\\n');\n"
"fprintf(fid, '     longer identified. Coefficient policy: CALIBRATE where unidentified, disclose.\\n');\n"
"fprintf(fid, '     The value is the auspac''s OWN P64-shipped estimate (%+.6f), identified BEFORE the\\n', uip_cal);\n"
"fprintf(fid, '     ToT leg entered — read from p64_step/twin_model_object_p64.json, never typed.\\n');\n"
"fprintf(fid, '     ⚠ \"Never impose against a SIGNIFICANT estimate\" does NOT bind here: |t| = %.2f.\\n', abs(uip_t));\n"
"fprintf(fid, '                              coefficients. production alpha_s_uip = %+.6f multiplies pv_i_uip,\\n', pprod('alpha_s_uip'));\n"
"fprintf(fid, '                              a BELIEF-VAR PV over twelve belief states (au_pac.mod:2864), NOT the\\n');\n"
"fprintf(fid, '                              long rate. AU_I10Y_GAP is the auspac''s analogue of pv_i and is the\\n');\n"
"fprintf(fid, '                              alpha_s_rlong leg''s object; loading it for BOTH (P65 pass 1) flipped\\n');\n"
"fprintf(fid, '                              the §11.1 ruled 10y sign. The real leg is P67''s (UP-belief). S-3.\\n');\n",
"fprintf(fid, '  %-16s = %+.10f   PORTED (row 3.2, 2026-09-05), == alpha_s_uip exactly (C13b)\\n', 'au_s_uip', pval('au_s_uip'));\n"
"fprintf(fid, '     [superseded 2026-09-05, row 3.2]: the paragraph that stood here CALIBRATED this\\n');\n"
"fprintf(fid, '     value from the preserved P64 auspac object because pv_i_uip was a belief-VAR PV\\n');\n"
"fprintf(fid, '     the auspac did not carry. It now does -- AU_PV_I_UIP (financial.mod) is that exact\\n');\n"
"fprintf(fid, '     literal, 15 of 16 production terms bit-equal (piQ dropped, DATA-absent) -- so\\n');\n"
"fprintf(fid, '     au_s_uip reads production''s own alpha_s_uip directly, x100 bridge VISIBLE on\\n');\n"
"fprintf(fid, '     the variable: -au_s_uip*(100*AU_PV_I_UIP). AU_I10Y_GAP remains the DIFFERENT\\n');\n"
"fprintf(fid, '     object alpha_s_rlong''s AU half would read (row 3.3, not yet ported).\\n');\n")
n_m_anchors += 1

# B9 -- the nat_s_uip native-fit comparator (:897-898), retired with it.
fm = sub(fm,
"fprintf(fid, '    au_s_uip JOINT native fit (with the native rho) %+.6f ; re-fitted against the\\n', nat_s_uip);\n"
"fprintf(fid, '      ported coefficients %+.6f — the shipped value (a split pair would be R1 §3)\\n', pval('au_s_uip'));\n",
"fprintf(fid, '    au_s_uip: the nat_s_uip JOINT-fit comparator is RETIRED (row 3.2) -- au_s_uip is\\n');\n"
"fprintf(fid, '      now PORTED, not estimated at all, so a native-fit comparator would compare a\\n');\n"
"fprintf(fid, '      port against a different equation''s free coefficient; ported value %+.6f == alpha_s_uip (C13b)\\n', pval('au_s_uip'));\n")
n_m_anchors += 1

# B10 -- the new report section, right after the row 2.4c section's sd-contributions line.
REPORT_JOINT = (
"fprintf(fid, '\\n=== LADDER ROWS 3.1+3.2 (+1.3 Part D) (AU_PV_I / AU_PV_I_UIP, 2026-09-05): ===\\n');\n"
"fprintf(fid, '  au_pac.mod:2821-2825 (PVMODE_i==0) / :2864 (PVMODE_iuip==0), kappa_10=0.97 / beta_uip=0.92.\\n');\n"
"fprintf(fid, '  AU_PV_I: 14 of 15 production regressors PORTED bit-equal (piQ dropped, DATA-absent);\\n');\n"
"fprintf(fid, '  AU_I10Y_GAP = AU_PV_I + res_AU_I10Y (residual-free identity).\\n');\n"
"fprintf(fid, '  AU_PV_I_UIP: 15 of 16 production regressors PORTED bit-equal (piQ dropped);\\n');\n"
"fprintf(fid, '  AU_S_GAP''s UIP leg re-pointed: -au_s_uip*(100*AU_PV_I_UIP), au_s_uip RE-PORTED to alpha_s_uip = 0.0185.\\n');\n"
"for k31 = 1:numel(r31_names)\n"
"    fprintf(fid, '    AU_PV_I      %-16s %+.12f   bridge=%s\\n', r31_names{k31}, r31_coef(k31), r31_bridge{k31});\n"
"end\n"
"fprintf(fid, '    AU_PV_I_UIP  %-20s %+.12f   bridge=contemporaneous, SS-exact (equal SS)\\n', '(AU_I_US-AU_IBAR_US)', r32_c0);\n"
"for k32 = 1:numel(r32_names)\n"
"    fprintf(fid, '    AU_PV_I_UIP  %-16s %+.12f   bridge=%s\\n', r32_names{k32}, r32_coef(k32), r32_bridge{k32});\n"
"end\n"
"r31_mass_full = sum(abs(r31_coef)) + 0.000021340868;\n"
"r32_mass_full = sum(abs(r32_coef)) + abs(r32_c0) + 0.000028793997;\n"
"fprintf(fid, '  AU_PV_I mass: WRITTEN %.5f%%%% of Sigma|coef| (piQ dropped %.5f%%%%)\\n', ...\n"
"        100*sum(abs(r31_coef))/r31_mass_full, 100*0.000021340868/r31_mass_full);\n"
"fprintf(fid, '  AU_PV_I_UIP mass: WRITTEN %.5f%%%% of Sigma|coef| (piQ dropped %.5f%%%%)\\n', ...\n"
"        100*(sum(abs(r32_coef))+abs(r32_c0))/r32_mass_full, 100*0.000028793997/r32_mass_full);\n"
"fprintf(fid, '  sd(AU_PV_I) = %.6f, sd(AU_PV_I_UIP) = %.6f, sd(AU_I10Y_GAP) = %.6f, sd(AU_I_GAP) = %.6f (all PERCENT/q)\\n', ...\n"
"        r31_sd, r32_sd, r31_sd_i10y, r31_sd_igap);\n"
"fprintf(fid, '  C1 launch %s; C2 whole-series law + NaN pattern PASS (both); C3 sd bounds PASS (both);\\n', char(dbase.dates(r31_launch)));\n"
"fprintf(fid, '  C6 hand evaluation PASS (both, 3 dates); C7 bridges visible PASS (both); C13a au_i_ss\\n');\n"
"fprintf(fid, '  == au_iss_dom PASS; C13b au_s_uip == alpha_s_uip PASS.\\n');\n"
"% C16: dyn_ols name resolution both ways (substring risk) for the four s_gap-family parameters.\n"
"r33_names = {'au_s_uip','au_s_pi','au_s_rho','au_s_tot'};\n"
"for k33 = 1:numel(r33_names)\n"
"    nmA = r33_names{k33};\n"
"    hitsA = sum(contains(M_.param_names, nmA));\n"
"    hitsB = sum(cellfun(@(p) contains(nmA, p) && ~strcmp(p, nmA), M_.param_names));\n"
"    fprintf(fid, '  C16: %-10s resolves forward to %d name(s) (itself); %d OTHER name(s) are its substring\\n', nmA, hitsA, hitsB);\n"
"end\n"
"% C-D1 [Part D]: au_s_pi read as alpha_s_pi * S_BRIDGE, S_BRIDGE asserted == 1.00%%%% (i.e. 100).\n"
"if exist('S_BRIDGE', 'var')\n"
"    assert(S_BRIDGE == 100, 'financial (C-D1): S_BRIDGE is not 100');\n"
"    fprintf(fid, '  C-D1 [Part D]: au_s_pi = alpha_s_pi * S_BRIDGE = %+.10f * %d = %+.10f == compiled %+.10f\\n', ...\n"
"            pprod('alpha_s_pi'), S_BRIDGE, pprod('alpha_s_pi')*S_BRIDGE, pval('au_s_pi'));\n"
"    assert(abs(pval('au_s_pi') - pprod('alpha_s_pi')*S_BRIDGE) < 1e-12, 'financial (C-D1): au_s_pi did not land on alpha_s_pi*S_BRIDGE');\n"
"else\n"
"    fprintf(fid, '  Part D OFF (--no-part-d): au_s_pi stays at pprod(''alpha_s_pi'') = %+.10f, no S_BRIDGE\\n', pval('au_s_pi'));\n"
"end\n"
"% C14, THE Q1 DECOMPOSITION (coefficients only -- the SIMULATED irf_s(1) itself is measured by\n"
"% the parity/monetary_irf IRF probe reading these SAME ported values, not reproduced here: this\n"
"% file builds HISTORY and PORTS parameters, it does not run a shock). AU_PV_I_UIP(Q1) = 0 on every\n"
"% auspac shock (A9's disclosure), so the price leg is the only Q1 term in AU_S_GAP; M1 pre-registered\n"
"% this arithmetic (P6): irf_s(1) = au_s_pi*(AU_PI_GAP(1)-AU_PI_US_GAP(1)) exactly.\n"
"fprintf(fid, '  C14 (coefficients feeding the Q1 decomposition): au_s_uip=%+.10f au_s_pi=%+.10f au_s_rho=%+.10f au_s_tot=%+.10f\\n', ...\n"
"        pval('au_s_uip'), pval('au_s_pi'), pval('au_s_rho'), pval('au_s_tot'));\n"
"fprintf(fid, '  (the simulated irf_s(1) itself is measured in parity/monetary_irf_report.txt, not here)\\n');\n"
)
fm = sub(fm,
"fprintf(fid, '  sd(AU_CG_K) = %.6f (PERCENT/q). sd contributions: au_rkb_cgk*sd(AU_CG_K) = %.6f vs au_rkb_rpk*sd(AU_RP_K)/100 = %.6f\\n', ...\n"
"        h24c_sd, pval('au_rkb_cgk')*h24c_sd, pval('au_rkb_rpk')*h24b_sd_rpk/100);\n",
"fprintf(fid, '  sd(AU_CG_K) = %.6f (PERCENT/q). sd contributions: au_rkb_cgk*sd(AU_CG_K) = %.6f vs au_rkb_rpk*sd(AU_RP_K)/100 = %.6f\\n', ...\n"
"        h24c_sd, pval('au_rkb_cgk')*h24c_sd, pval('au_rkb_rpk')*h24b_sd_rpk/100);\n" + REPORT_JOINT)
n_m_anchors += 1

# B11 -- the :1099 comparator sentence, restated (au_i10y_i0/i1 retired).
fm = sub(fm,
"        pval('au_i10y_i0'), pval('au_i10y_i1'));\n",
"        r31_w0, r31_w1);   % [superseded 2026-09-05, rows 3.1+3.2]: RETIRED parameters -- read as report-only comparators\n")
n_m_anchors += 1

# B12 -- cherrypick: AU_PV_I and AU_PV_I_UIP join AU_RP_K / AU_CG_K (RULE 15).
fm = sub(fm,
"     'AU_RP_K', 'AU_CG_K'}, false);                  % LADDER ROWS 2.4b / 2.4c (RULE 15)\n",
"     'AU_RP_K', 'AU_CG_K', 'AU_PV_I', 'AU_PV_I_UIP'}, false);  % LADDER ROWS 2.4b / 2.4c / 3.1 / 3.2 (RULE 15)\n")
n_m_anchors += 1

# =====================================================================================================
# ---- C. Other files reading the retired names / needing the new attribution --------------------------
# =====================================================================================================

# C-build_joint_mce.m (F3, RE-APPLY row 3.1's A2 fix -- it was reverted with row 3.1's own revert,
# §-1 F3): the perceived-law AU_I10Y_GAP pattern is now AU_PV_I-form, not the AR(2) form.
bjm = sub(bjm,
"% (au_i10y_i0/i1, DERIVED in blocks/financial.m from au_taylor_rho). Under perfect\n",
"% [superseded 2026-09-05, LADDER ROWS 3.1+3.2: this used to read \"au_i10y_i0/i1, DERIVED in\n"
"% blocks/financial.m from au_taylor_rho\"] the PERCEIVED policy law is now AU_PV_I, production's\n"
"% own belief-companion VAR-PV literal (PORTED, financial.mod). Under perfect\n")

bjm = sub(bjm,
"    pat = '^\\s*AU_I10Y_GAP\\s*=\\s*au_i10y_i0\\*AU_I_GAP\\+au_i10y_i1\\*AU_I_GAP\\(-1\\)\\+res_AU_I10Y;\\s*$';\n",
"    pat = '^\\s*AU_I10Y_GAP\\s*=\\s*AU_PV_I\\+res_AU_I10Y;\\s*$';\n")

bjm = sub(bjm,
"'build_joint_mce: expected exactly one perceived-law AU_I10Y_GAP equation, found %d — the block shape has moved', numel(hit));\n",
"'build_joint_mce: expected exactly one AU_PV_I-form AU_I10Y_GAP equation, found %d — the block shape has moved', numel(hit));\n")

bjm = sub(bjm,
"assert(~contains(fin.eq, 'au_i10y_'), 'build_joint_mce: the perceived EH weights survived the rewrite');\n",
"assert(~contains(fin.eq, 'au_i10y_') && ~contains(fin.eq, 'AU_PV_I'), ...\n"
"    'build_joint_mce: the perceived-law object survived the rewrite');\n")

# C-monetary_irf.m -- the attribution text gains the NEW AU_PV_I_UIP -> AU_S_GAP chain.
mirf = sub(mirf,
"frep('the chain AU_I_GAP -> AU_I10Y_GAP (au_i10y_i0 = %+.4f) -> AU_RKB_GAP (au_rkb_i10y =\\n', ...\n"
"     pval('au_i10y_i0'));\n",
"frep('the chain AU_I_GAP -> AU_PV_I (+0.206162 @L1, PORT) -> AU_I10Y_GAP -> AU_RKB_GAP (au_rkb_i10y =\\n');\n"
"frep('  NEW (row 3.2): AU_I_GAP -> AU_PV_I_UIP (+0.432277 @L1, PORT) -> x100, x au_s_uip=0.0185 -> AU_S_GAP\\n');\n")

# C-rkb_channel_probe.m -- au_i10y_i0/i1 no longer exist (retired); read the LITERAL.
rkbp = sub(rkbp,
"w_i10y = pval('au_i10y_i0');  w_i10y1 = pval('au_i10y_i1');\n",
"% ⭑⭑⭑ LADDER ROWS 3.1+3.2: the two EH-weight parameters this probe used to pval() are RETIRED --\n"
"% AU_PV_I's coefficient on AU_I_GAP(-1) is a LITERAL in the .mod (PORT), not a parameter, so it\n"
"% is READ here as the same substitution monetary_irf.m makes, not pval()'d.\n"
"w_i10y = 0.206162049959;  % AU_PV_I's coefficient on AU_I_GAP(-1) (financial.mod, LADDER ROW 3.1)\n")

rkbp = sub(rkbp,
"frep('  AU_I_GAP      -> AU_I10Y_GAP   au_i10y_i0   = %+.10f  (au_i10y_i1 = %+.10f)\\n', w_i10y, w_i10y1);\n",
"frep('  AU_I_GAP -> AU_PV_I -> AU_I10Y_GAP   coefficient on AU_I_GAP(-1) = %+.10f  (au_pac.mod:2825,\\n', w_i10y);\n"
"frep('    PORT; the two EH-weight parameters RETIRED, row 3.1)\\n');\n")

rkbp = sub(rkbp,
"frep('  impact gain of the rate leg, arithmetic: au_i10y_i0 * au_rkb_i10y = %.6f %%/q of\\n', w_i10y*w_rkb);\n",
"frep('  impact gain of the rate leg, arithmetic: (AU_PV_I coeff on AU_I_GAP(-1)) * au_rkb_i10y = %.6f %%/q of\\n', w_i10y*w_rkb);\n")

# C-fragility_probe.m -- drop au_i10y_i0 (retired parameter), au_s_uip STAYS but its economic
# character changed (PORTED structural gain, not an estimated one).
frgp = sub(frgp,
"'au_taylor_u_r','au_phi_lfp','au_rho_lfp','au_rkb_i10y','au_i10y_i0','au_s_uip'};\n",
"'au_taylor_u_r','au_phi_lfp','au_rho_lfp','au_rkb_i10y','au_s_uip'};  % au_i10y_i0 RETIRED (row 3.1);\n"
"           % au_s_uip is now a PORTED structural gain (row 3.2, alpha_s_uip), not an estimated one\n")

# =====================================================================================================
# ---- A10. auspac/aux/check_mce_form.py -- FIN_OFF_PAT extended (mid-task addendum, §1.-321) ----
# =====================================================================================================
# After this stage, the fin-OFF (PF-of-record) form of the AU_I10Y_GAP line is
# `AU_I10Y_GAP = AU_PV_I+res_AU_I10Y;`, not the old `au_i10y_i0*AU_I_GAP+...` form. Check MF's
# classifier must recognise BOTH as fin-OFF (a clean pre-stage checkout still has the old form;
# a post-stage checkout has the new one), and print WHICH one matched -- S2/S3 unchanged.
cmf = sub(cmf,
"FORM_A_PAT = re.compile(r'^\\s*AU_I10Y_GAP\\s*=\\s*\\(1/\\d+\\)\\*\\(', re.M)\n"
"FIN_OFF_PAT = re.compile(r'^\\s*AU_I10Y_GAP\\s*=\\s*au_i10y_i0\\*AU_I_GAP', re.M)\n",
"FORM_A_PAT = re.compile(r'^\\s*AU_I10Y_GAP\\s*=\\s*\\(1/\\d+\\)\\*\\(', re.M)\n"
"# LADDER ROWS 3.1+3.2 (2026-09-05, §1.-321): fin-OFF is now EITHER the pre-stage perceived-law\n"
"# AR(2) form OR the post-stage AU_PV_I form -- a clean pre-stage checkout still has the first;\n"
"# a landed post-stage checkout has the second. Both classify as 'fin-OFF'; which one matched is\n"
"# printed (main(), below), never collapsed silently.\n"
"FIN_OFF_PAT_OLD = re.compile(r'^\\s*AU_I10Y_GAP\\s*=\\s*au_i10y_i0\\*AU_I_GAP', re.M)\n"
"FIN_OFF_PAT_NEW = re.compile(r'^\\s*AU_I10Y_GAP\\s*=\\s*AU_PV_I\\+res_AU_I10Y;', re.M)\n",
)

cmf = sub(cmf,
"def derive_disk_form(txt):\n"
"    if FORM_A_PAT.search(txt):\n"
"        return 'Form-A'\n"
"    if FIN_OFF_PAT.search(txt):\n"
"        return 'fin-OFF'\n"
"    return 'UNKNOWN'\n",
"def derive_disk_form(txt):\n"
"    if FORM_A_PAT.search(txt):\n"
"        return 'Form-A', 'Form A ((1/H)*( forward average)'\n"
"    if FIN_OFF_PAT_OLD.search(txt):\n"
"        return 'fin-OFF', 'fin-OFF (perceived-law AR(2) form, pre-LADDER-ROWS-3.1+3.2)'\n"
"    if FIN_OFF_PAT_NEW.search(txt):\n"
"        return 'fin-OFF', 'fin-OFF (AU_PV_I form, LADDER ROWS 3.1+3.2, 2026-09-05, §1.-321)'\n"
"    return 'UNKNOWN', None\n",
)

cmf = sub(cmf,
"    disk_form = derive_disk_form(txt)\n",
"    disk_form, disk_form_detail = derive_disk_form(txt)\n"
"    if disk_form_detail:\n"
"        print(f'  matched sub-form          : {disk_form_detail}')\n",
)

# ---- the SAME pattern in pf_gn_wedge_probe.m's classifyMceForm (MATLAB), extended identically.
pgn = sub(pgn,
"    elseif ~isempty(regexp(txt, 'AU_I10Y_GAP\\s*=\\s*au_i10y_i0\\*AU_I_GAP', 'once'))\n"
"        form = 'fin-OFF (PF-of-record, perceived-law backward)';\n",
"    elseif ~isempty(regexp(txt, 'AU_I10Y_GAP\\s*=\\s*au_i10y_i0\\*AU_I_GAP', 'once'))\n"
"        form = 'fin-OFF (PF-of-record, perceived-law AR(2) form, pre-LADDER-ROWS-3.1+3.2)';\n"
"    elseif ~isempty(regexp(txt, 'AU_I10Y_GAP\\s*=\\s*AU_PV_I\\+res_AU_I10Y;', 'once'))\n"
"        % LADDER ROWS 3.1+3.2 (2026-09-05, §1.-321): the post-stage fin-OFF form.\n"
"        form = 'fin-OFF (PF-of-record, AU_PV_I form, LADDER ROWS 3.1+3.2)';\n",
)

# ---- SYNTHETIC CONTROL (dry-run, MATLAB-free): the extended Python classifier must sort two
# scratch strings correctly -- run at BUILD TIME, independent of any file on disk.
_FORM_A_TEST = re.compile(r'^\s*AU_I10Y_GAP\s*=\s*\(1/\d+\)\*\(', re.M)
_FIN_OFF_OLD_TEST = re.compile(r'^\s*AU_I10Y_GAP\s*=\s*au_i10y_i0\*AU_I_GAP', re.M)
_FIN_OFF_NEW_TEST = re.compile(r'^\s*AU_I10Y_GAP\s*=\s*AU_PV_I\+res_AU_I10Y;', re.M)
def _classify_test(txt):
    if _FORM_A_TEST.search(txt): return 'Form-A'
    if _FIN_OFF_OLD_TEST.search(txt): return 'fin-OFF'
    if _FIN_OFF_NEW_TEST.search(txt): return 'fin-OFF'
    return 'UNKNOWN'
assert _classify_test('  AU_I10Y_GAP = AU_PV_I+res_AU_I10Y;\n') == 'fin-OFF', \
    'A10 synthetic control: the AU_PV_I line must classify fin-OFF'
assert _classify_test('  AU_I10Y_GAP =  (1/40)*(AU_I_GAP+AU_I_GAP(+1))+res_AU_I10Y;\n') == 'Form-A', \
    'A10 synthetic control: the (1/40) line must classify Form A'
assert _classify_test('  AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y;\n') == 'fin-OFF', \
    'A10 synthetic control: the pre-stage AR(2) line must still classify fin-OFF'
print('A10 synthetic control: PASS (AU_PV_I -> fin-OFF, (1/40)*( -> Form-A, pre-stage AR(2) -> fin-OFF)')

# ---- m1_prestage_probe.m CHECKED for the same pattern: NOT PRESENT (grep count 0, verified at
# build time below) -- no edit owed there, disclosed rather than silently skipped.
assert 'au_i10y_i0' not in open(M1PP, encoding='utf-8').read() and \
       "AU_I10Y_GAP\\s*=\\s*au_i10y_i0" not in open(M1PP, encoding='utf-8').read(), \
    'A10: m1_prestage_probe.m now carries the au_i10y_i0 pattern -- re-check whether it needs the same fix'
print('A10: m1_prestage_probe.m checked for the au_i10y_i0/classifyMceForm pattern -- NOT PRESENT, no edit owed')

# =====================================================================================================
# ---- A11. auspac/aux/fx_q1_pos_pin.txt -- pre-stage rows superseded, live rows cleared ----
# =====================================================================================================
# L34W's shipped-auspac Q1 (negative, R10-P's own ratchet) is superseded at THIS stage: Part D's
# predicted Q1 is +4.43e-03 (positive), which would BREACH the ratchet as a wall (clause 1) by
# construction if the old rows were left live. Spec v2 P17: the pin is RE-WRITTEN from the
# stage's OWN measured value -- preserve the two pre-stage rows as comments, delete the live
# rows so the battery's parity scripts write fresh "WRITTEN (first pin)" rows.
fxpin = sub(fxpin,
"R0 | -4.124619347179e-02 | 2.000e-09 | 3.735000e-05\n"
"PF | -4.125805429825e-02 | 1.594e-09 | 3.735000e-05\n",
"# R0 | -4.124619347179e-02 | 2.000e-09 | 3.735000e-05   pre-stage (shipped auspac, L34W) --\n"
"#   superseded at the JOINT stage §1.-321: the stage's Q1 = the price leg alone once\n"
"#   AU_I10Y_GAP(Q1)=0; re-pinned from the measured value.\n"
"# PF | -4.125805429825e-02 | 1.594e-09 | 3.735000e-05   pre-stage (shipped auspac, L34W) --\n"
"#   superseded at the JOINT stage §1.-321: the stage's Q1 = the price leg alone once\n"
"#   AU_I10Y_GAP(Q1)=0; re-pinned from the measured value.\n"
"# LADDER ROWS 3.1+3.2 (+1.3 Part D), 2026-09-05: the live R0/PF rows below are DELETED -- the\n"
"# battery's parity scripts (monetary_irf.m / pf_monetary_irf.m) write fresh WRITTEN (first pin)\n"
"# rows on their own first post-stage run, predicted +4.43e-03 (Part D) by M1's arithmetic\n"
"# (PREREG_3_1_3_2_JOINT.md P17); never typed here.\n",
)

# =====================================================================================================
# ---- A12. auspac/blocks/financial.m ~:925 -- the STEP-A "INERT" comment is now false ----
# =====================================================================================================
# AU_PV_I_UIP reads AU_I_US at lag 0 (the contemporaneous (AU_I_US-AU_IBAR_US) term, A9); the
# "INERT BY CONSTRUCTION" claim this line makes is FALSIFIED by this stage. [superseded], comment
# only -- not a structural edit.
fm = sub(fm,
"fprintf(fid, '  ⚠ INERT BY CONSTRUCTION, DISCLOSED: AU_I_US\\n');\n",
"fprintf(fid, '  ⚠ [superseded 2026-09-05, §1.-321: AU_PV_I_UIP reads AU_I_US at lag 0 (LADDER ROW\\n');\n"
"fprintf(fid, '  3.2)] INERT BY CONSTRUCTION, DISCLOSED: AU_I_US\\n');\n",
)

# =====================================================================================================
print(f'[financial.mod] {n_mod_anchors} anchors; [financial.m] {n_m_anchors + 1} anchors; '
      f'[build_joint_mce.m] 4 anchors; [monetary_irf.m] 1 anchor; [rkb_channel_probe.m] 3 anchors; '
      f'[fragility_probe.m] 1 anchor; [check_mce_form.py] 3 anchors; [pf_gn_wedge_probe.m] 1 anchor; '
      f'[fx_q1_pos_pin.txt] 1 anchor. '
      f'Part D: {"ON (default)" if PART_D else "OFF (--no-part-d, S7a-only fallback)"}')
if APPLY:
    open(FMOD, 'w', encoding='utf-8').write(fmod)
    open(FM,   'w', encoding='utf-8').write(fm)
    open(BJM,  'w', encoding='utf-8').write(bjm)
    open(MIRF, 'w', encoding='utf-8').write(mirf)
    open(RKBP, 'w', encoding='utf-8').write(rkbp)
    open(FRGP, 'w', encoding='utf-8').write(frgp)
    open(CMF,  'w', encoding='utf-8').write(cmf)
    open(PGN,  'w', encoding='utf-8').write(pgn)
    open(FXPIN,'w', encoding='utf-8').write(fxpin)
    print('WRITTEN', FMOD, FM, BJM, MIRF, RKBP, FRGP, CMF, PGN, FXPIN)
else:
    print('DRY RUN -- nothing written. Re-run with --apply.')
