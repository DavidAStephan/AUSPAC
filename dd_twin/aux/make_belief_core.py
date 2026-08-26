#!/usr/bin/env python3
"""make_belief_core.py -- GENERATE the twin's SHARED BELIEF CORE from production's compiled model.

WHY THIS EXISTS -- the measurement that forced it (register 1.-173):

    production's six PAC companions share 19 states. Only 12 % of the belief layer is
    block-specific:
        TOTAL state-slots across the 6 companions: 130
          the SAME 19 core states, rebuilt 6x:     114 = 88 %
          genuinely block-specific:                 16 = 12 %

The twin instead carries six DIFFERENT, INCONSISTENT subsets of that core -- companions of
1, 2, 2, 3, 6 and 8 states -- so its agents forecast investment with one VAR and consumption
with another, which production never does. Porting block by block rebuilds the same 19 states
six times and was measured failing twice (1.-173(6)): fidelity improved, IRFs got worse, and
the ported block's own legs never moved.

  ⇒ THE CORE IS BUILT ONCE, HERE, AND INCLUDED BY EVERY BLOCK.

PROVENANCE RULE, and it is the whole point of generating rather than hand-copying:
  * every coefficient is read from dynare/aux/model_object.json -- THE COMPILED PRODUCTION
    MODEL, which CLAUDE.md makes the only authority for model state;
  * every equation is production's own INSULATED BELIEF VAR law (au_pac.mod:2074-2108), cited
    line by line in the generated file;
  * the generator ERRORS if a parameter is missing rather than emitting a default. A silent
    default is how a wired-but-weightless channel gets born (Check J's whole subject).

WHAT IT DOES NOT DO. Four of production's 19 core states cannot be built yet and are NOT
emitted -- they are listed in the generated header with the milestone that owns each:
  piQ (DATA: non-mining VA deflator) · pi_m (M4: import-price block) ·
  yhat_nmk_gap, yhat_dw_gap (M3: the quasi-industries).
One is SUBSTITUTED and says so: production's yhat_nm is the NON-MINING market gap; the twin's
AU_Y_GAP is the AGGREGATE gap. That is disclosed, not claimed as a port, and M3 replaces it.
"""
import json, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OBJ  = os.path.join(ROOT, 'dynare', 'aux', 'model_object.json')
OUT  = os.path.join(ROOT, 'dd_twin', 'blocks')

# production b_* state -> (twin name, unit class). A NAME MATCH IS A HYPOTHESIS; every row here
# was checked against both .mod files (register 1.-173(3), CONSTRUCTIBILITY_INVENTORY_M2.md).
CORE = [
    ('b_yhat_nm',   'AU_Y_GAP',      'fraction'),
    ('b_i_gap',     'AU_I_GAP',      'percent'),
    ('b_i_gap_lag', 'AU_I_GAP_LAG',  'percent'),
    ('b_pi_au_gap', 'AU_PI_GAP',     'percent'),
    ('b_u_gap',     'AU_U_GAP',      'percent'),
    ('b_q_m_gap',   'AU_QM_GAP',     'fraction'),
    # ⭑ M3 STAGE B (register §1.-177). Both were listed BLOCKED('M3') on the LIVE laws'
    # dependencies (yhat_nm_dem, ph_gap). The core is generated from the b_* BELIEF block and
    # the BELIEF laws read NEITHER: :2090 reads only b_yhat_us and b_yhat_nm, and :2093 is a
    # PURE AR(1). Both are constructible with ZERO new data. The BLOCKED rows are WITHDRAWN.
    ('b_yhat_nmk_gap','AU_YHAT_NMK_GAP','fraction'),
    ('b_yhat_dw_gap', 'AU_YHAT_DW_GAP', 'fraction'),
    ('b_s_gap',     'AU_S_GAP',      'fraction'),
    ('b_s_gap_lag', 'AU_S_GAP_LAG',  'fraction'),
    ('b_g_gap',     'AU_G_GAP',      'fraction'),
    ('b_yhat_us',   'AU_YHAT_US',    'percent'),   # TWIN class; production's b_yhat_us is FRACTION -> /100 bridges below
    ('dln_pcom',    'AU_DPCOM',      'percent'),
    ('pibar_au',    'AU_PIBAR',      'percent'),
]
# ⛔ DELIBERATELY NOT IN THE CORE, and NOT because they are blocked -- because they are
# WEIGHTLESS. Measured across all six of production's frozen vectors: `ibar`, `pibar_us`,
# `pi_us_gap` (and `piQ`, and `i_gap_lag` via a2_i = 0) carry |h| shares BELOW 0.1 % in
# EVERY block. Adding them buys no fidelity and costs real risk -- three of them have no
# twin history, and a near-constant regressor invites a singular `sur`/NLS. They are named
# here so their absence is a decision on record, not an oversight.
ZERO_WEIGHT = ['ibar', 'pibar_us', 'pi_us_gap']
BLOCKED = [
    ('piQ',          'DATA', 'the non-mining VA deflator; the twin AU_PQ is au_cpi (build_dbase.m:57)'),
    ('pi_m',         'M4',   'the import-price block (au_pac.mod:3056 is a two-way weighted composite)'),
]
# ⚠ WEIGHT IS NOT COUNT. By COUNT the shared core is 88 % of the belief layer's state-slots;
# by WEIGHT it is 30 %, and it swings from 0.8 % (ib_m) to 75.8 % (ib_nm) across blocks. The
# other 70 % lives in each block's OWN TARGET LAW -- var_c, var_ib, var_ih, var_n, var_piQ,
# var_ib_m -- which is why the core alone cannot finish M2 and why Amendment 3 (porting var_ib
# as an EQUATION) moved ib_hat from absent to 0.97x production. MEASURED 2026-08-26.
PARAMS = ['lambda_q', 'sigma_q', 'delta', 'phi_g_belief', 'rho_g_belief', 'rho_s_belief',
          'rho_qm_belief', 'psi_qm', 'psi_qm_wd_belief', 'a1_i', 'a2_i', 'alpha_i_belief',
          'beta_u_belief', 'lambda_pi_belief', 'kappa_pi_belief', 'gamma_oil_belief',
          'rho_u_gap', 'okun_coeff', 'lambda_q_us_belief', 'w_okun_m', 'w_okun_nm',
          'w_okun_nmk', 'w_qn_m', 'w_qn_nm', 'w_qn_ag', 'w_qn_nmk', 'w_qn_dw',
          'rho_nmk', 'rho_dw', 'beta_nmk_xed', 'beta_nmk_c', 'lambda_ibar', 'lambda_pibar', 'lambda_pibar_us', 'lambda_pi_us',
          'kappa_pi_us', 'i_ss', 'pi_ss_au', 'pi_ss_us', 'rho_pcom']

BANNER = ("// ============================================================================\n"
          "// GENERATED by dd_twin/aux/make_belief_core.py -- DO NOT EDIT BY HAND.\n"
          "// Regenerate after any change to dynare/aux/model_object.json.\n"
          "// Every value below is read from THE COMPILED PRODUCTION MODEL; every equation is\n"
          "// production's own INSULATED BELIEF VAR (au_pac.mod:2074-2108), cited per line.\n"
          "// ============================================================================\n")


def main():
    if not os.path.exists(OBJ):
        print(f"make_belief_core: {OBJ} absent -- regenerate it with export_model_object", file=sys.stderr)
        return 1
    d = json.load(open(OBJ))
    par = {p['name']: p['value'] for p in d['param']}
    missing = [n for n in PARAMS if n not in par]
    if missing:
        print("make_belief_core: ABSENT from the compiled model, refusing to emit a default:",
              ", ".join(missing), file=sys.stderr)
        return 1
    stamp = d.get('stamp', {})

    hdr = (BANNER +
           f"// model-sha1 : {stamp.get('mod_sha1', '?')}\n"
           f"// core       : {len(CORE)} of production's 19 shared companion states\n"
           "// NOT EMITTED -- each names the milestone that owns it:\n" +
           "".join(f"//   {n:14} {w:5} {why}\n" for n, w, why in BLOCKED) +
           "// NOT EMITTED -- WEIGHTLESS, not blocked (|h| < 0.1 % of every block's vector):\n" +
           "".join(f"//   {n}\n" for n in ZERO_WEIGHT) +
           "// SUBSTITUTED, disclosed, NOT claimed as a port:\n"
           "//   b_yhat_nm -> AU_Y_GAP  production's is the NON-MINING market gap, the twin's is\n"
           "//   the AGGREGATE gap. M3 replaces it.\n")

    # ---- declarations ---------------------------------------------------------------
    decl = [hdr, "\nvar"]
    for pn, tn, unit in CORE:
        decl.append(f"{tn:16}// {pn:14} {unit}")
    decl.append(";\n\nvarexo")
    for pn, tn, unit in CORE:
        decl.append(f"res_bc_{tn[3:].lower():14}// shock to {tn}")
    decl.append(";\n\nparameters")
    decl += [f"bc_{n}" for n in PARAMS]
    decl.append("bc_okun_map   // = okun_coeff*(w_okun_m+w_okun_nm+w_okun_nmk)*100, the VISIBLE bridge")
    decl.append(";\n")
    open(os.path.join(OUT, 'belief_core_decl.inc'), 'w').write("\n".join(decl))

    # ---- values ---------------------------------------------------------------------
    vals = [hdr, ""]
    for n in PARAMS:
        vals.append(f"bc_{n:22} = {par[n]!r};")
    okun = par['okun_coeff'] * (par['w_okun_m'] + par['w_okun_nm'] + par['w_okun_nmk']) * 100
    vals.append("// DERIVED. AU_U_GAP is PERCENT and AU_Y_GAP is FRACTION, so the *100 is the")
    vals.append("// VISIBLE cross-class bridge the two-unit-classes doctrine requires.")
    vals.append(f"bc_okun_map            = {okun!r};")
    vals.append("")
    open(os.path.join(OUT, 'belief_core_vals.inc'), 'w').write("\n".join(vals))

    # ---- equations ------------------------------------------------------------------
    E = [hdr, "",
         "  // ---- THE SHARED BELIEF CORE. These are production's PERCEIVED laws, not its",
         "  // realized ones, and the two DIFFER BY DESIGN (au_pac.mod:2072 'INSULATED BELIEF",
         "  // VAR'). NONE of these equations may be cherrypicked: the joint model must keep its",
         "  // LIVE laws, and the mint must see these. That is the Zimic split consumption.mod",
         "  // already makes -- confusing the two cost register 1.-173 two reversals.",
         "",
         "  // b_yhat_nm (au_pac.mod:2075). The delta*b_yhat_us and phi_g_belief*b_g_gap legs are",
         "  // PORTED here -- earlier per-block companions DROPPED them (0.6 %/0.4 % of h).",
         "  [name='AU_Y_GAP']",
         "  AU_Y_GAP = bc_lambda_q*AU_Y_GAP(-1) - bc_sigma_q*(AU_I_GAP(-1) - AU_PI_GAP(-1))",
         "           + bc_delta*(AU_YHAT_US(-1)/100) + bc_phi_g_belief*AU_G_GAP(-1) + res_bc_y_gap;",
         "",
         "  // b_i_gap (:2097). Production writes -beta_u_belief*(100*b_u_gap) with b_u_gap in",
         "  // FRACTION; AU_U_GAP is already PERCENT, so the 100 lives in the state's units.",
         "  [name='AU_I_GAP']",
         "  AU_I_GAP = bc_a1_i*AU_I_GAP(-1) + bc_a2_i*AU_I_GAP_LAG(-1)",
         "           + bc_alpha_i_belief*AU_PI_GAP(-1) - bc_beta_u_belief*AU_U_GAP + res_bc_i_gap;",
         "",
         "  [name='AU_I_GAP_LAG']",
         "  AU_I_GAP_LAG = AU_I_GAP(-1) + res_bc_i_gap_lag;",
         "",
         "  // b_pi_au_gap (:2103). ⭑ M3 STAGE B RESTORED THE FOUR-SECTOR DISTRIBUTION. This leg",
         "  // read kappa_pi_belief*AU_Y_GAP at FULL weight -- exact in the AGGREGATE but with the",
         "  // industry distribution lost, and it gave AU_Y_GAP a COMPONENT's law (b_yhat_nm,",
         "  // :2075) together with an AGGREGATE's weight. That is the mechanical reason AU_Y_GAP",
         "  // read 2.06x in c, 1.63x in ih and 1.58x in pQ_nm, and why AU_QM_GAP -- read by NO",
         "  // equation -- minted EXACTLY ZERO in every block (Check J's class, in the core).",
         "  // ⛔ NO BRIDGE HERE: the weights are dimensionless and sum to EXACTLY 1.0 (w_qn_ag is",
         "  // folded into non-mining exactly as production writes (w_qn_nm + w_qn_ag)), so",
         "  // kappa_pi_belief is untouched. A /100 or *100 anywhere in this leg is an ERROR.",
         "  // The gamma_oil_belief leg IS ported: AU_DPCOM exists. The",
         "  // alpha_pc_belief and beta_pc_m_belief legs read piQ/pi_m and are NOT ported -- DATA",
         "  // and M4 respectively, named in the header.",
         "  [name='AU_PI_GAP']",
         "  AU_PI_GAP = bc_lambda_pi_belief*AU_PI_GAP(-1)",
         "            + bc_kappa_pi_belief*( bc_w_qn_m*AU_QM_GAP(-1)",
         "                                 + (bc_w_qn_nm + bc_w_qn_ag)*AU_Y_GAP(-1)",
         "                                 + bc_w_qn_nmk*AU_YHAT_NMK_GAP(-1)",
         "                                 + bc_w_qn_dw*AU_YHAT_DW_GAP(-1) )",
         "            + bc_gamma_oil_belief*(100*AU_DPCOM(-1)) + res_bc_pi_gap;",
         "",
         "  // b_u_gap (:2106). CONTEMPORANEOUS Okun combination over THREE sector gaps (there is",
         "  // no dwellings employment leg in production). bc_okun_map carries the *100 -- the",
         "  // VISIBLE fraction->percent bridge -- and the three w_okun_* sum to EXACTLY 1.0, so",
         "  // splitting the combination preserves the total exactly and changes no unit.",
         "  [name='AU_U_GAP']",
         "  AU_U_GAP = bc_rho_u_gap*AU_U_GAP(-1)",
         "           + bc_okun_map*( bc_w_okun_m*AU_QM_GAP + bc_w_okun_nm*AU_Y_GAP",
         "                         + bc_w_okun_nmk*AU_YHAT_NMK_GAP )",
         "           + res_bc_u_gap;",
         "",
         "  // b_q_m_gap (:2087). psi_qm multiplies the commodity-price GAP; the twin writes it",
         "  // as AU_PCOM_L-AU_PCOM_BAR, which is what AU_QM_GAP's live law already uses.",
         "  [name='AU_QM_GAP']",
         "  AU_QM_GAP = bc_rho_qm_belief*AU_QM_GAP(-1) + bc_psi_qm*(100*AU_DPCOM(-1))",
         "            + bc_psi_qm_wd_belief*(AU_YHAT_US(-1)/100) + res_bc_qm_gap;",
         "",
         "  // b_yhat_nmk_gap (:2090). DEMAND-DRIVEN: intl-education world demand (b_yhat_us) plus",
         "  // market demand (b_yhat_nm). ⚠ AU_YHAT_US is the twin's PERCENT copy of a production",
         "  // FRACTION state, so the /100 bridge is the same one AU_Y_GAP's own law carries.",
         "  [name='AU_YHAT_NMK_GAP']",
         "  AU_YHAT_NMK_GAP = bc_rho_nmk*AU_YHAT_NMK_GAP(-1)",
         "                  + bc_beta_nmk_xed*(AU_YHAT_US(-1)/100)",
         "                  + bc_beta_nmk_c*AU_Y_GAP(-1) + res_bc_yhat_nmk_gap;",
         "",
         "  // b_yhat_dw_gap (:2093). A PURE AR(1) in the BELIEF block -- production's LIVE",
         "  // yhat_dw_gap (:2288) additionally reads ph_gap and yhat_nm_dem, and THAT is the law",
         "  // the generator's withdrawn BLOCKED row was describing. The mint reads this one.",
         "  [name='AU_YHAT_DW_GAP']",
         "  AU_YHAT_DW_GAP = bc_rho_dw*AU_YHAT_DW_GAP(-1) + res_bc_yhat_dw_gap;",
         "",
         "  // b_s_gap (:2081) and its lag state (:2084) -- the F5 FX belief pair.",
         "  [name='AU_S_GAP']",
         "  AU_S_GAP = bc_rho_s_belief*AU_S_GAP(-1) + res_bc_s_gap;",
         "",
         "  [name='AU_S_GAP_LAG']",
         "  AU_S_GAP_LAG = AU_S_GAP(-1) + res_bc_s_gap_lag;",
         "",
         "  // b_g_gap (:2078) -- the E4 fiscal belief state.",
         "  [name='AU_G_GAP']",
         "  AU_G_GAP = bc_rho_g_belief*AU_G_GAP(-1) + res_bc_g_gap;",
         "",
         "  // b_yhat_us (:2109).",
         "  [name='AU_YHAT_US']",
         "  AU_YHAT_US = bc_lambda_q_us_belief*AU_YHAT_US(-1) + res_bc_yhat_us;",
         "",
         "  // The four remaining core states are companion-only in production (they have no b_*",
         "  // copy): aux_consumption.mod's var_dln_pcom / var_ibar / var_pibar_au / var_pibar_us /",
         "  // var_pi_us_gap. Their coefficients ARE in the compiled model and are read from it.",
         "  [name='AU_DPCOM']",
         "  AU_DPCOM = bc_rho_pcom*AU_DPCOM(-1) + res_bc_dpcom;",
         "",
         "  // ⚠ THE BELIEF FORM, NOT THE LIVE ONE. Production's LIVE pibar_au (:2335) additionally",
         "  // loads omega_pibar*pi_au(-1); the companion's does not. The mint must see THIS one.",
         "  [name='AU_PIBAR']",
         "  AU_PIBAR = bc_lambda_pibar*AU_PIBAR(-1) + (1-bc_lambda_pibar)*bc_pi_ss_au + res_bc_pibar;",
         "",
         ""]
    open(os.path.join(OUT, 'belief_core_eqns.inc'), 'w').write("\n".join(E))

    tags = "', '".join(t for _, t, _ in CORE)
    print(f"make_belief_core: wrote 3 .inc files to dd_twin/blocks/")
    print(f"  {len(CORE)} core states, {len(PARAMS)+1} parameters, model-sha1 {stamp.get('mod_sha1','?')[:12]}")
    print(f"  NOT emitted ({len(BLOCKED)}): " + ", ".join(f"{n} [{w}]" for n, w, _ in BLOCKED))
    print(f"\n  var_model eqtags for a block that includes the core:\n    '{tags}'")
    return 0


if __name__ == '__main__':
    sys.exit(main())
