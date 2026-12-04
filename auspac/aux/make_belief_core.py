#!/usr/bin/env python3
"""make_belief_core.py -- GENERATE AUSPAC's SHARED BELIEF CORE from production's compiled model.

WHY THIS EXISTS -- the measurement that forced it (register 1.-173):

    production's six PAC companions share 19 states. Only 12 % of the belief layer is
    block-specific:
        TOTAL state-slots across the 6 companions: 130
          the SAME 19 core states, rebuilt 6x:     114 = 88 %
          genuinely block-specific:                 16 = 12 %

AUSPAC instead carries six DIFFERENT, INCONSISTENT subsets of that core -- companions of
1, 2, 2, 3, 6 and 8 states -- so its agents forecast investment with one VAR and consumption
with another, which production never does. Porting block by block rebuilds the same 19 states
six times and was measured failing twice (1.-173(6)): fidelity improved, IRFs got worse, and
the ported block's own legs never moved.

  ⇒ THE CORE IS BUILT ONCE, HERE, AND INCLUDED BY EVERY BLOCK.

PROVENANCE RULE, and it is the whole point of generating rather than hand-copying:
  * every coefficient is read from auspac/ported/model_object.json -- THE COMPILED PRODUCTION
    MODEL, which CLAUDE.md makes the only authority for model state;
  * every equation is production's own INSULATED BELIEF VAR law (au_pac.mod:2074-2108), cited
    line by line in the generated file;
  * the generator ERRORS if a parameter is missing rather than emitting a default. A silent
    default is how a wired-but-weightless channel gets born (Check J's whole subject).

WHAT IT DOES NOT DO. Four of production's 19 core states cannot be built yet and are NOT
emitted -- they are listed in the generated header with the milestone that owns each:
  piQ (DATA: non-mining VA deflator) · pi_m (M4: import-price block) ·
  yhat_nmk_gap, yhat_dw_gap (M3: the quasi-industries).
One is SUBSTITUTED and says so: production's yhat_nm is the NON-MINING market gap; AUSPAC's
AU_Y_GAP was the AGGREGATE gap. ⭑ PAID AT M5 STEP E: the row now names AU_YHAT_NM,
production's own yhat_nm (au_pac.mod:2278), and no SUBSTITUTED row remains in this core.
"""
import json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OBJ  = os.path.join(ROOT, 'auspac', 'ported', 'model_object.json')
OUT  = os.path.join(ROOT, 'auspac', 'blocks')

# production b_* state -> (AUSPAC name, unit class). A NAME MATCH IS A HYPOTHESIS; every row here
# was checked against both .mod files (register 1.-173(3), CONSTRUCTIBILITY_INVENTORY_M2.md).
CORE = [
    # ⭑⭑⭑ M5 STEP E (DECISION_RULE_M5E.md). THE SUBSTITUTION IS PAID. This state IS
    # production's var_yhat_nm -- an eqtags MEMBER of every satellite companion
    # (aux_consumption.mod:143), while `yhat_au` is an UNTAGGED identity there (:180) and
    # is NOT a member. So the h-slot h_pac_*_var_yhat_nm_lag_1 has always been this row,
    # and until M5 STEP E AUSPAC bound it to AU_Y_GAP, its AGGREGATE gap. STEP D built
    # the LIVE AU_YHAT_NM (au_pac.mod:2278, supply.mod:592); this row now names it.
    # ⛔ THIS IS A ZIMIC SPLIT, NOT A GLOBAL RENAME. AU_Y_GAP survives as AUSPAC's LIVE
    # aggregate gap and every equation whose production counterpart reads `yhat_au` still
    # reads it (consumption :2134/:2137/:3348, dwelling :2186, iv_stock :3113).
    ('b_yhat_nm',   'AU_YHAT_NM',    'fraction'),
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
    # ⛔⛔ RELABELLED `percent` AT M4 STEP B, AND THE OLD LABEL WAS WRONG, NOT MERELY IMPRECISE.
    # build_dbase.m:603-604 builds AU_S_GAP = -(100*log(twi) - mean) -- a 100x log deviation.
    # Independently, shock_index.csv normalises a 10 % appreciation to target_size -10.0000 on
    # q1_AU_S_GAP against production's own impulse_R0 -0.094184 on the SAME object: -10 vs
    # -0.094 is the two unit classes side by side. Production's s_gap is FRACTION.
    # ⭑ It was INERT until this step because NO core equation read the state -- which is exactly
    # the inertness var_pi_m removes. See nc_m4b_control.py legs A1-A3.
    ('b_s_gap',     'AU_S_GAP',      'percent'),
    ('b_s_gap_lag', 'AU_S_GAP_LAG',  'percent'),
    ('b_g_gap',     'AU_G_GAP',      'fraction'),
    ('b_yhat_us',   'AU_YHAT_US',    'percent'),   # AUSPAC class; production's b_yhat_us is FRACTION -> /100 bridges below
    ('dln_pcom',    'AU_DPCOM',      'fraction'),  # RV1.7: AUSPAC's AU_DPCOM is a log-difference (FRACTION); every reader bridges 100*AU_DPCOM
    ('pibar_au',    'AU_PIBAR',      'percent'),
    # ⭑⭑⭑ M4 STEP B. pi_m was a BLOCKED row and ITS REASON WAS MISCLASSIFIED: it cited
    # au_pac.mod:3056, the LIVE import-price law (a two-way weighted composite), for a row this
    # generator builds from the BELIEF block. aux_consumption.mod:216's var_pi_m is an AR(1) in
    # a Delta-s ERPT leg and reads ONLY s_gap and s_gap_lag -- BOTH ALREADY IN THE CORE. That is
    # the same error M3 STAGE B withdrew for b_yhat_nmk_gap / b_yhat_dw_gap, and it is the M4
    # driver's own trap §6.8: CLASSIFY FROM THE EQUATION THE INSTRUMENT READS.
    # ⭑ pi_m has no b_* copy; like dln_pcom / pibar_au it is companion-only in production.
    ('pi_m',        'AU_PI_M',       'percent'),
]
# ⛔ DELIBERATELY NOT IN THE CORE, and NOT because they are blocked -- because they are
# WEIGHTLESS. Measured across all six of production's frozen vectors: `ibar`, `pibar_us`,
# `pi_us_gap` (and `piQ`, and `i_gap_lag` via a2_i = 0) carry |h| shares BELOW 0.1 % in
# EVERY block. Adding them buys no fidelity and costs real risk -- three of them have no
# AUSPAC history, and a near-constant regressor invites a singular `sur`/NLS. They are named
# here so their absence is a decision on record, not an oversight.
ZERO_WEIGHT = ['ibar', 'pibar_us', 'pi_us_gap']
BLOCKED = [
    ('piQ',          'DATA', 'the non-mining VA deflator; AUSPAC AU_PQ is au_cpi (build_dbase.m:57)'),
]
# ⛔ WITHDRAWN AT M4 STEP B, recorded rather than deleted:
#   ('pi_m', 'M4', 'the import-price block (au_pac.mod:3056 is a two-way weighted composite)')
# The reason cited the LIVE law for a row built from the BELIEF block (see the CORE entry). The
# ACTUAL blocker was never the import-price block -- it was PROVENANCE: rho_pm and
# b_pm_s_belief are ABSENT from the compiled model and live only in the satellite. SAT_PARAMS
# below is the ruled mechanism for that (DECISION_RULE_M4B.md §0).
# ⚠ `piQ` HITS THE SAME PROVENANCE WALL when its DATA question is answered: rho_piQ is
# satellite-only too. Its row stays DATA because the SERIES is the binding constraint.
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
          'kappa_pi_us', 'i_ss', 'pi_ss_au', 'pi_ss_us', 'rho_pcom',
          # M4 STEP B: the loading ONTO pi_m. ⭑ Production's compiled model carries the loading
          # onto the blocked states but NOT their own laws -- which is the whole shape of §6.2's
          # provenance finding.
          'beta_pc_m_belief']

# ⭑⭑⭑ SATELLITE-READ COEFFICIENTS — the M4 STEP B mechanism, ruled in DECISION_RULE_M4B.md §0.
#
# WHY THIS EXISTS. production's au_pac.mod carries a companion copy (`*_belief`) of every
# coefficient for the states this core already emits. For the two BLOCKED states it carries the
# LOADING ONTO them (alpha_pc_belief, beta_pc_m_belief) but NOT THEIR OWN LAWS: `rho_pm`,
# `b_pm_s_belief` and `rho_piQ` are ABSENT from the compiled model and exist only in the
# satellite. So `pi_m` cannot be emitted from model_object.json alone.
#
# ⭑ THE RULING, AND WHY IT IS A NARROWING RATHER THAN A LICENCE. archive/aux/aux_consumption.mod
# IS production, IS read-only, and this generator ALREADY reads it for every equation it emits,
# cited line by line. Only its VALUES came from elsewhere. Three conditions hold:
#   (1) the value is PARSED here, never typed  -- the never-hand-copy rule, extended;
#   (2) every value prints a COMPILED CROSS-CHECK on every run, so a divergence is VISIBLE;
#   (3) the port is accepted ONLY against production's own frozen literals (Check B's pi_m row).
# ⛔ It does NOT license reading the satellite for anything a compiled value exists for. Where
# both exist the COMPILED MODEL WINS -- Check N's doctrine, unchanged.
#
# ⚠⚠ AND (2) IS NOT DECORATION. `b_pm_s_belief = 54.9` while its OWN comment derives it as
# b_sr_pm x 100 = 54.94. an AUSPAC that DERIVED the value would not reproduce production's
# companion. Nothing else guards these: Check N PASSes and never names them, because its S1
# compares SHARED names and these are satellite-only by construction.
# ⚠ THE OVERRIDE EXISTS SO THE NEGATIVE CONTROL NEED NOT TOUCH PRODUCTION. Its first version
# edited archive/aux/aux_consumption.mod in place and restored it byte-identically -- which
# WORKED, and which is still the wrong shape for a file the charter calls READ-ONLY. The
# control now points this variable at a TEMP COPY instead. Production is never written.
SAT_FILE = os.environ.get('AUSPAC_SAT_FILE') or os.path.join(ROOT, 'archive', 'aux', 'aux_consumption.mod')
SAT_PARAMS = ['rho_pm', 'b_pm_s_belief']
# ⭑ ROW BV2 (programme OB, register 1.-1238; research/model_build/programmes/open_economy_beliefs_2026-12-03/specs/BV_SPEC.md). THE ESTIMATE
# OVERLAY. auspac/blocks/belief_core_est.json (or $AUSPAC_BC_EST) carries the belief-core coefficients re-estimated in the dd frame (row BV1,
# build/BV/probes/bv_est.m) that passed the programme's pre-registered adoption rule; each REPLACES the reference's value and every other value
# stays the reference's. ESTIMABLE is the whole list an estimate may touch: NOT the fiscal pair (the AU_G_GAP frozen-state verdict), a1_i
# (imposed), a2_i / psi_qm (zero restrictions), the weights (shares), lambda_pibar and the constants (anchors), the US block. With no file the
# five .inc files are byte-identical to the reference's (the null control).
ESTIMABLE = ['lambda_q', 'sigma_q', 'delta', 'rho_s_belief', 'rho_qm_belief', 'psi_qm_wd_belief', 'alpha_i_belief', 'beta_u_belief',
             'lambda_pi_belief', 'kappa_pi_belief', 'gamma_oil_belief', 'beta_pc_m_belief', 'rho_u_gap', 'okun_coeff',
             'lambda_q_us_belief', 'rho_nmk', 'beta_nmk_xed', 'beta_nmk_c', 'rho_dw', 'rho_pcom', 'rho_pm', 'b_pm_s_belief']
EST_FILE = os.environ.get('AUSPAC_BC_EST') or os.path.join(OUT, 'belief_core_est.json')
SAT_CROSSCHECK = {
    # satellite name -> (compiled name, multiplier, what the relation is)
    'rho_pm':         ('rho_pm_ne', 1.0,   'the live NON-ENERGY import-price AR; the satellite matches it'),
    'b_pm_s_belief':  ('b_sr_pm',   100.0, 'the satellite comments it as b_sr_pm x100 (fraction->percent); '
                                           'it is ROUNDED, so a derivation would NOT reproduce production'),
}


def read_satellite(names, path):
    """Parse `name = value;` assignments out of a production satellite .mod. Never a default."""
    txt = re.sub(r'//[^\n]*', '', open(path).read())
    out = {}
    for n in names:
        m = re.search(r'(?<![A-Za-z0-9_])' + re.escape(n) + r'\s*=\s*(-?[\d.]+(?:[eE][-+]?\d+)?)\s*;', txt)
        if m:
            out[n] = float(m.group(1))
    return out

BANNER = ("// ============================================================================\n"
          "// GENERATED by auspac/aux/make_belief_core.py -- DO NOT EDIT BY HAND.\n"
          "// Regenerate after any change to auspac/ported/model_object.json.\n"
          "// Every value below is read from PRODUCTION -- from the COMPILED MODEL\n"
          "// (auspac/ported/model_object.json) except the two marked `satellite` in\n"
          "// belief_core_vals.inc, which exist ONLY in archive/aux/aux_consumption.mod and are\n"
          "// PARSED from it with a compiled cross-check printed on every run (M4 STEP B).\n"
          "// Every equation is\n"
          "// production's own INSULATED BELIEF VAR (au_pac.mod:2074-2108), cited per line.\n"
          "// ============================================================================\n")


def main():
    if not os.path.exists(OBJ):
        print(f"make_belief_core: {OBJ} absent -- regenerate it with export_model_object", file=sys.stderr)
        return 1
    d = json.load(open(OBJ))
    par = {p['name']: p['value'] for p in d['param']}
    # ROW BV2 (programme OB, register 1.-1238): the dd-frame estimates are overlaid below, AFTER the satellite reads (par = dict(par, **sat)).
    missing = [n for n in PARAMS if n not in par]
    if missing:
        print("make_belief_core: ABSENT from the compiled model, refusing to emit a default:",
              ", ".join(missing), file=sys.stderr)
        return 1

    # ---- the SATELLITE-read coefficients (DECISION_RULE_M4B.md §0) ----------------------
    sat = read_satellite(SAT_PARAMS, SAT_FILE)
    sat_missing = [n for n in SAT_PARAMS if n not in sat]
    if sat_missing:
        print("make_belief_core: ABSENT from the satellite too, refusing to emit a default:",
              ", ".join(sat_missing), file=sys.stderr)
        return 1
    # ⭑ CONDITION (2): print the compiled cross-check for EVERY satellite value, EVERY run.
    # A divergence must be VISIBLE at generation time, not discovered by a failing IRF later.
    xchk = []
    for n in SAT_PARAMS:
        cn, mult, why = SAT_CROSSCHECK[n]
        if cn in par:
            derived = par[cn] * mult
            rel = abs(sat[n] - derived) / abs(derived) if derived else float('inf')
            xchk.append(f"  {n:16} = {sat[n]!r:22} satellite  |  {cn} x {mult:g} = {derived!r}"
                        f"  ->  {'EXACT' if rel < 1e-12 else f'DIVERGES {100*rel:.3f} %'}")
            xchk.append(f"  {'':16}   {why}")
        else:
            xchk.append(f"  {n:16} = {sat[n]!r:22} satellite  |  no compiled counterpart ({cn} absent)")
    print("make_belief_core: SATELLITE-READ COEFFICIENTS (ruled M4 STEP B; parsed, never typed)")
    print("\n".join(xchk))
    par = dict(par, **sat)
    # ⭑ ROW BV2: THE ESTIMATE OVERLAY (see ESTIMABLE above). Refused, never defaulted: a name outside ESTIMABLE, a name the model does not
    # carry, a name given twice, a value that is not finite.
    est_note, est_names, est_ported, est_set = '', [], {}, None
    if os.path.exists(EST_FILE):
        ej = json.load(open(EST_FILE))
        est_set = ej.get('set', '?')
        for e in ej.get('estimates', []):
            n, v = e['name'], float(e['value'])
            if n not in ESTIMABLE or n not in par or n in est_ported or v != v or abs(v) == float('inf'):
                print(f"make_belief_core: ROW BV2: the estimate {n} = {v!r} is refused (not estimable, not carried, repeated or not finite)",
                      file=sys.stderr)
                return 1
            est_ported[n] = par[n]
            par[n] = v
            est_names.append(n)
        if est_names:
            est_note = (f"// ROW BV2 ESTIMATE OVERLAY (set {est_set}, {os.path.relpath(EST_FILE, ROOT)}): {len(est_names)} value(s) re-estimated in\n"
                        "//   the dd frame (row BV1, bv_est.m; programme OB's adoption rule) REPLACE the reference's; every other value is the reference's:\n" +
                        "".join(f"//   {n:22} {par[n]!r}   (reference {est_ported[n]!r})\n" for n in est_names))
    print(f"make_belief_core: ROW BV2 provenance ({'set ' + str(est_set) if est_names else 'no estimate file: every value PORTED'}):")
    for n in PARAMS + SAT_PARAMS:
        print(f"  {n:22} {'ESTIMATED' if n in est_ported else 'PORTED   '} {par[n]!r}")
    stamp = d.get('stamp', {})

    hdr = (BANNER +
           f"// model-sha1 : {stamp.get('mod_sha1', '?')}\n"
           f"// core       : {len(CORE)} of production's 19 shared companion states\n"
           "// NOT EMITTED -- each names the milestone that owns it:\n" +
           "".join(f"//   {n:14} {w:5} {why}\n" for n, w, why in BLOCKED) +
           "// NOT EMITTED -- WEIGHTLESS, not blocked (|h| < 0.1 % of every block's vector):\n" +
           "".join(f"//   {n}\n" for n in ZERO_WEIGHT) +
           "// ⭑ PAID AT M5 STEP E: b_yhat_nm -> AU_YHAT_NM. The slot now carries production's\n"
           "//   NON-MINING MARKET gap (au_pac.mod:2278), not AUSPAC's AGGREGATE gap. The\n"
           "//   aggregate AU_Y_GAP remains LIVE and unchanged for every reader whose production\n"
           "//   counterpart reads yhat_au. NO SUBSTITUTED ROWS REMAIN IN THIS CORE.\n")

    hdr += est_note   # ROW BV2: empty when no estimate is overlaid (byte-identical files)
    # ---- declarations ---------------------------------------------------------------
    decl = [hdr, "\nvar"]
    for pn, tn, unit in CORE:
        decl.append(f"{tn:16}// {pn:14} {unit}")
    decl.append(";\n\nvarexo")
    for pn, tn, unit in CORE:
        decl.append(f"res_bc_{tn[3:].lower():14}// shock to {tn}")
    decl.append(";\n\nparameters")
    decl += [f"bc_{n}" for n in PARAMS]
    # ⭑ M4 STEP B. The SATELLITE-read values need a DECLARATION as well as a value, and the
    # first version of this change emitted only the value -- Dynare then failed the whole block
    # with `Unknown symbol: bc_rho_pm`. Cheap to fix, cheap to miss: nc_m4b_control.py leg F1
    # now asserts every bc_* the EQUATIONS use is DECLARED, MATLAB-free, before any run.
    decl += [f"bc_{n}   // SATELLITE-read (archive/aux/aux_consumption.mod); see the vals file"
             for n in SAT_PARAMS]
    decl.append("bc_okun_map   // = okun_coeff*(w_okun_m+w_okun_nm+w_okun_nmk)*100, the VISIBLE bridge")
    decl.append(";\n")
    open(os.path.join(OUT, 'belief_core_decl.inc'), 'w').write("\n".join(decl))

    # ---- values ---------------------------------------------------------------------
    vals = [hdr, ""]
    for n in PARAMS:
        vals.append(f"bc_{n:22} = {par[n]!r};" + (f"  // ESTIMATED (ROW BV2); reference {est_ported[n]!r}" if n in est_ported else ""))
    vals.append("")
    vals.append("// ⭑⭑⭑ SATELLITE-READ (ruled M4 STEP B, DECISION_RULE_M4B.md §0). These two live ONLY in")
    vals.append("// archive/aux/aux_consumption.mod -- production's compiled model carries the LOADING onto")
    vals.append("// pi_m (beta_pc_m_belief) but NOT pi_m's own law. PARSED from that file, never typed; the")
    vals.append("// generator PRINTS a compiled cross-check for each on every run, and REFUSES a default.")
    vals.append("// ⛔ ACCEPTANCE IS NOT THE PARSE -- it is Check B's pi_m row against production's OWN")
    vals.append("// frozen literal h_pac_pQ_nm_var_pi_m_lag_1 = +3.194e-04.")
    for n in SAT_PARAMS:
        cn, mult, _ = SAT_CROSSCHECK[n]
        note = f"  // satellite; {cn} x {mult:g} = {par[cn]*mult!r}" if cn in par else "  // satellite"
        vals.append(f"bc_{n:22} = {par[n]!r};{note}" + (f"; ESTIMATED (ROW BV2), reference {est_ported[n]!r}" if n in est_ported else ""))
    okun = par['okun_coeff'] * (par['w_okun_m'] + par['w_okun_nm'] + par['w_okun_nmk']) * 100
    vals.append("// DERIVED. AU_U_GAP is PERCENT and AU_YHAT_NM/AU_QM_GAP are FRACTION, so the *100 is")
    vals.append("// the VISIBLE cross-class bridge the two-unit-classes doctrine requires.")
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
         "  // ⭑⭑⭑ M5 STEP E: THE STATE IS AU_YHAT_NM, NOT AU_Y_GAP. Only the NAME moved -- every",
         "  // coefficient, lag and leg below is byte-identical to what shipped before, which is why",
         "  // DECISION_RULE_M5E.md P2 predicts the minted h-vectors are UNCHANGED to 1e-12. What",
         "  // changes is which LIVE series the joint model multiplies those h by: production's",
         "  // yhat_nm (:2278) instead of AUSPAC's aggregate yhat_au. corr(AU_YHAT_NM, AU_Y_GAP)",
         "  // = +0.34 -- a genuinely different series, which is the whole point of the step.",
         "  [name='AU_YHAT_NM']",
         "  AU_YHAT_NM = bc_lambda_q*AU_YHAT_NM(-1) - bc_sigma_q*(AU_I_GAP(-1) - AU_PI_GAP(-1))",
         "           + bc_delta*(AU_YHAT_US(-1)/100) + bc_phi_g_belief*AU_G_GAP(-1) + res_bc_yhat_nm;",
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
         "  // read kappa_pi_belief*(the y slot) at FULL weight -- exact in the AGGREGATE but with the",
         "  // industry distribution lost, and it gave this slot a COMPONENT's law (b_yhat_nm,",
         "  // :2075) together with an AGGREGATE's weight. That is the mechanical reason the slot",
         "  // read 2.06x in c, 1.63x in ih and 1.58x in pQ_nm, and why AU_QM_GAP -- read by NO",
         "  // equation -- minted EXACTLY ZERO in every block (Check J's class, in the core).",
         "  // ⛔ NO BRIDGE HERE: the weights are dimensionless and sum to EXACTLY 1.0 (w_qn_ag is",
         "  // folded into non-mining exactly as production writes (w_qn_nm + w_qn_ag)), so",
         "  // kappa_pi_belief is untouched. A /100 or *100 anywhere in this leg is an ERROR.",
         "  // The gamma_oil_belief leg IS ported: AU_DPCOM exists.",
         "  // ⭑⭑⭑ M4 STEP B PORTED THE beta_pc_m_belief LEG -- production's own",
         "  // beta_pc_m*(pi_m(-1) - pibar_au(-1)) at aux_consumption.mod:192. It carries NO bridge:",
         "  // AU_PI_M and AU_PIBAR are BOTH percent, as are production's pi_m and pibar_au.",
         "  // ⚠⚠ THE alpha_pc_belief LEG IS STILL NOT PORTED and the cost is DISCLOSED, not hidden:",
         "  // it reads piQ, the non-mining VA deflator, which is DATA-blocked (build_dbase.m:57 --",
         "  // AUSPAC AU_PQ is au_cpi). Production writes alpha_pc*(piQ - pibar_au) +",
         "  // beta_pc_m*(pi_m - pibar_au), so it loads pibar_au at -(alpha_pc_belief +",
         "  // beta_pc_m_belief) = -0.0191 where AUSPAC loads -beta_pc_m_belief = -0.0193.",
         "  // ⇒ EXPECT Check B to read pibar_au at ~1.01, and that 1.01 IS the missing piQ leg.",
         "  [name='AU_PI_GAP']",
         "  AU_PI_GAP = bc_lambda_pi_belief*AU_PI_GAP(-1)",
         "            + bc_kappa_pi_belief*( bc_w_qn_m*AU_QM_GAP(-1)",
         "                                 + (bc_w_qn_nm + bc_w_qn_ag)*AU_YHAT_NM(-1)",
         "                                 + bc_w_qn_nmk*AU_YHAT_NMK_GAP(-1)",
         "                                 + bc_w_qn_dw*AU_YHAT_DW_GAP(-1) )",
         "            + bc_gamma_oil_belief*(100*AU_DPCOM(-1))",
         "            + bc_beta_pc_m_belief*(AU_PI_M(-1) - AU_PIBAR(-1)) + res_bc_pi_gap;",
         "",
         "  // b_u_gap (:2106). CONTEMPORANEOUS Okun combination over THREE sector gaps (there is",
         "  // no dwellings employment leg in production). bc_okun_map carries the *100 -- the",
         "  // VISIBLE fraction->percent bridge -- and the three w_okun_* sum to EXACTLY 1.0, so",
         "  // splitting the combination preserves the total exactly and changes no unit.",
         "  [name='AU_U_GAP']",
         "  AU_U_GAP = bc_rho_u_gap*AU_U_GAP(-1)",
         "           + bc_okun_map*( bc_w_okun_m*AU_QM_GAP + bc_w_okun_nm*AU_YHAT_NM",
         "                         + bc_w_okun_nmk*AU_YHAT_NMK_GAP )",
         "           + res_bc_u_gap;",
         "",
         "  // b_q_m_gap (:2087). psi_qm multiplies the commodity-price GAP; AUSPAC writes it",
         "  // as AU_PCOM_L-AU_PCOM_BAR, which is what AU_QM_GAP's live law already uses.",
         "  [name='AU_QM_GAP']",
         "  AU_QM_GAP = bc_rho_qm_belief*AU_QM_GAP(-1) + bc_psi_qm*(100*AU_DPCOM(-1))",
         "            + bc_psi_qm_wd_belief*(AU_YHAT_US(-1)/100) + res_bc_qm_gap;",
         "",
         "  // b_yhat_nmk_gap (:2090). DEMAND-DRIVEN: intl-education world demand (b_yhat_us) plus",
         "  // market demand (b_yhat_nm). ⚠ AU_YHAT_US is AUSPAC's PERCENT copy of a production",
         "  // FRACTION state, so the /100 bridge is the same one AU_YHAT_NM's own law carries.",
         "  [name='AU_YHAT_NMK_GAP']",
         "  AU_YHAT_NMK_GAP = bc_rho_nmk*AU_YHAT_NMK_GAP(-1)",
         "                  + bc_beta_nmk_xed*(AU_YHAT_US(-1)/100)",
         "                  + bc_beta_nmk_c*AU_YHAT_NM(-1) + res_bc_yhat_nmk_gap;",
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
         "  // ⭑⭑⭑ M4 STEP B — var_pi_m (aux_consumption.mod:216), THE MILESTONE STATE. It is the",
         "  // ONLY route by which AU_S_GAP, AU_S_GAP_LAG and AU_PIBAR carry ANY weight: without it",
         "  // they have no reader in the core and mint EXACTLY ZERO, which is Check J's class and",
         "  // is why prices.mod:341-345 and DECISION_RULE_M3C.md §2 both excluded them.",
         "  // ⛔⛔ THE /100 IS LOAD-BEARING AND IS NOT DECORATION. production's b_pm_s_belief = 54.9",
         "  // is calibrated on a FRACTION s_gap; AUSPAC's AU_S_GAP is PERCENT",
         "  // (build_dbase.m:603-604 builds it as -(100*log(twi) - mean), and shock_index.csv",
         "  // normalises a 10 % appreciation to -10.0000 against production's own impulse_R0 of",
         "  // -0.094184 on the same object). WITHOUT THE BRIDGE THIS CHANNEL IS 100x TOO STRONG.",
         "  // ⛔ AND IT IS HALF OF A COMPENSATING PAIR: check_belief_fidelity.py must carry the",
         "  // matching `s_gap`/`s_gap_lag` x100 BRIDGE_CONST entries. Fixing either alone is WORSE",
         "  // than fixing neither -- the yhat_us class, documented in Check B's own comment.",
         "  // ⭑ NO bridge on the AR or constant legs: AU_PI_M and bc_pi_ss_au are BOTH percent.",
         "  [name='AU_PI_M']",
         "  AU_PI_M = bc_rho_pm*AU_PI_M(-1) + (1-bc_rho_pm)*bc_pi_ss_au",
         "          + bc_b_pm_s_belief*((AU_S_GAP(-1) - AU_S_GAP_LAG(-1))/100) + res_bc_pi_m;",
         "",
         ""]
    open(os.path.join(OUT, 'belief_core_eqns.inc'), 'w').write("\n".join(E))

    tags = "', '".join(t for _, t, _ in CORE)
    print(f"make_belief_core: wrote 3 .inc files to auspac/blocks/")
    print(f"  {len(CORE)} core states, {len(PARAMS)+1} parameters, model-sha1 {stamp.get('mod_sha1','?')[:12]}")
    print(f"  NOT emitted ({len(BLOCKED)}): " + ", ".join(f"{n} [{w}]" for n, w, _ in BLOCKED))
    print(f"\n  var_model eqtags for a block that includes the core:\n    '{tags}'")
    emit_belief_states(par, stamp, est_note)   # ROW BV2: the overlay note reaches the simulated copy's banner too
    return 0


# ⭐⭐⭐ ROW B1 (2026-09-11, register §1.-390; scope SCOPE_BELIEF_STATES_2026-09-11.md §3) -- THE
# INSULATED BELIEF STATES AS SIMULATED JOINT-MODEL STATES.
#
# WHY. The core above is compiled into the BLOCK models only, where its laws mint the h-vectors under
# the SAME names as AUSPAC's live states (the Zimic split). The JOINT model therefore has no belief
# state, and every PV literal AUSPAC ports applies production's coefficients to REALISED states
# (row BS1, §1.-389) -- 3.2's eps_g kill was one symptom (M11/M12, §1.-387/-388). These two files carry
# production's 12 insulated belief laws (au_pac.mod:2074-2110) into the joint model under their OWN
# prefixed names, so a literal can read them. Row B1 wires them in and NOTHING READS THEM (a null).
#
# WHAT IS FAITHFUL AND WHAT IS NOT, each stated once here and checked by the row's control:
#   * the 12 laws, slot for slot and SIGNED; each state keeps the CORE's unit class, so the visible
#     bridges are the core's own (Check B's adjudicated BRIDGE_CONST) and a later re-point of a PV
#     literal is a pure NAME substitution;
#   * where production reads a REALISED input -- dln_pcom (b_q_m_gap, b_pi_au_gap), pi_m and pibar_au
#     (b_pi_au_gap) -- these laws read AUSPAC's LIVE AU_DPCOM / AU_PI_M / AU_PIBAR, never the core's
#     companion AR laws for them, which would cut production's realised-price feed (M12's correction);
#   * DROPPED, disclosed: alpha_pc_belief*(piQ(-1) - pibar_au(-1)) -- piQ is DATA-blocked (BLOCKED above);
#   * ADDED, disclosed: a residual res_bs_* on EVERY law, including the four production writes without
#     one (b_s_gap_lag, b_yhat_nmk_gap, b_i_gap_lag, b_u_gap). calibrateresiduals needs one residual
#     per equation (auspac_baseline.m) and production's SHARED shocks (eps_i in the live rule AND in
#     b_i_gap) cannot be one AUSPAC varexo, so each law owns its own; a residual production lacks is
#     never fired by any arm;
#   * COEFFICIENTS ARE WRITTEN AS LITERALS (repr of the compiled value, so bit-exact), not as bc_*
#     parameters: the joint model carries only five bc_* today, and ~30 more live parameters would each
#     need a Check V provenance row and Check D substring adjudications for no fidelity gain. The
#     AU_PV_YH / AU_PV_U literals are the precedent. The generator is the single source; the row's
#     control re-derives every literal from production's own equations.
BS = [  # (production b_*, auspac AU_BS_* name, residual) -- class = the CORE row of the same production state
    ('b_yhat_nm',      'AU_BS_YHAT_NM',      'res_bs_yhat_nm'),
    ('b_g_gap',        'AU_BS_G_GAP',        'res_bs_g_gap'),
    ('b_s_gap',        'AU_BS_S_GAP',        'res_bs_s_gap'),
    ('b_s_gap_lag',    'AU_BS_S_GAP_LAG',    'res_bs_s_gap_lag'),
    ('b_q_m_gap',      'AU_BS_QM_GAP',       'res_bs_qm_gap'),
    ('b_yhat_nmk_gap', 'AU_BS_YHAT_NMK_GAP', 'res_bs_yhat_nmk_gap'),
    ('b_yhat_dw_gap',  'AU_BS_YHAT_DW_GAP',  'res_bs_yhat_dw_gap'),
    ('b_i_gap',        'AU_BS_I_GAP',        'res_bs_i_gap'),
    ('b_i_gap_lag',    'AU_BS_I_GAP_LAG',    'res_bs_i_gap_lag'),
    ('b_pi_au_gap',    'AU_BS_PI_GAP',       'res_bs_pi_gap'),
    ('b_u_gap',        'AU_BS_U_GAP',        'res_bs_u_gap'),
    ('b_yhat_us',      'AU_BS_YHAT_US',      'res_bs_yhat_us'),
]


def emit_belief_states(par, stamp, est_note=''):
    L = lambda n: repr(par[n])                         # the compiled value, bit-exact
    unit = {pn: u for pn, _, u in CORE}
    hdr = (BANNER +
           f"// model-sha1 : {stamp.get('mod_sha1', '?')}\n"
           "// ROW B1 (register §1.-390): production's 12 INSULATED BELIEF laws (au_pac.mod:2074-2110) as\n"
           "// PREFIXED joint-model states AU_BS_*. Coefficients are LITERALS (the compiled values, repr);\n"
           "// realised inputs read AUSPAC's LIVE AU_DPCOM / AU_PI_M / AU_PIBAR; piQ's alpha_pc leg\n"
           f"// ({L('alpha_pc_belief') if 'alpha_pc_belief' in par else '?'}) is DROPPED (DATA-blocked); "
           "every law carries its own res_bs_* (four\n"
           "// have no innovation in production and are never fired). See make_belief_core.py, ROW B1.\n")
    hdr += est_note   # ROW BV2
    decl = [hdr, "\nvar"]
    for pn, tn, _ in BS:
        decl.append(f"{tn:20}// {pn:15} {unit[pn]}")
    decl.append(";\n\nvarexo")
    for pn, tn, rn in BS:
        decl.append(f"{rn:20}// residual of {tn}")
    decl.append(";\n")
    open(os.path.join(OUT, 'belief_state_decl.inc'), 'w').write("\n".join(decl))

    E = [hdr, "",
         "  // b_yhat_nm (:2075). AU_BS_YHAT_US is PERCENT against production's FRACTION b_yhat_us => /100.",
         "  [name='AU_BS_YHAT_NM']",
         f"  AU_BS_YHAT_NM = {L('lambda_q')}*AU_BS_YHAT_NM(-1) - {L('sigma_q')}*(AU_BS_I_GAP(-1) - AU_BS_PI_GAP(-1))",
         f"                + {L('delta')}*(AU_BS_YHAT_US(-1)/100) + {L('phi_g_belief')}*AU_BS_G_GAP(-1) + res_bs_yhat_nm;",
         "",
         "  // b_g_gap (:2078). ⛔ FROZEN: the AU_G_GAP freeze (frozen_states_pin.txt, M5/CLOSED) stands; no arm",
         "  // fires res_bs_g_gap, so this state stays at its zero history -- disclosed, not fixed here.",
         "  [name='AU_BS_G_GAP']",
         f"  AU_BS_G_GAP = {L('rho_g_belief')}*AU_BS_G_GAP(-1) + res_bs_g_gap;",
         "",
         "  // b_s_gap (:2081) and b_s_gap_lag (:2084). PERCENT, the core's class for the FX pair.",
         "  [name='AU_BS_S_GAP']",
         f"  AU_BS_S_GAP = {L('rho_s_belief')}*AU_BS_S_GAP(-1) + res_bs_s_gap;",
         "",
         "  [name='AU_BS_S_GAP_LAG']",
         "  AU_BS_S_GAP_LAG = AU_BS_S_GAP(-1) + res_bs_s_gap_lag;",
         "",
         "  // b_q_m_gap (:2087). psi_qm reads the REALISED dln_pcom: AUSPAC's LIVE AU_DPCOM is FRACTION",
         "  // against production's PERCENT dln_pcom => 100*.",
         "  [name='AU_BS_QM_GAP']",
         f"  AU_BS_QM_GAP = {L('rho_qm_belief')}*AU_BS_QM_GAP(-1) + {L('psi_qm')}*(100*AU_DPCOM(-1))",
         f"               + {L('psi_qm_wd_belief')}*(AU_BS_YHAT_US(-1)/100) + res_bs_qm_gap;",
         "",
         "  // b_yhat_nmk_gap (:2090). Production has no innovation here; res_bs_yhat_nmk_gap is never fired.",
         "  [name='AU_BS_YHAT_NMK_GAP']",
         f"  AU_BS_YHAT_NMK_GAP = {L('rho_nmk')}*AU_BS_YHAT_NMK_GAP(-1) + {L('beta_nmk_xed')}*(AU_BS_YHAT_US(-1)/100)",
         f"                     + {L('beta_nmk_c')}*AU_BS_YHAT_NM(-1) + res_bs_yhat_nmk_gap;",
         "",
         "  // b_yhat_dw_gap (:2093).",
         "  [name='AU_BS_YHAT_DW_GAP']",
         f"  AU_BS_YHAT_DW_GAP = {L('rho_dw')}*AU_BS_YHAT_DW_GAP(-1) + res_bs_yhat_dw_gap;",
         "",
         "  // b_i_gap (:2097). Production writes -beta_u_belief*(100*b_u_gap) on a FRACTION b_u_gap; the",
         "  // state here is PERCENT, so the 100 lives in its units (the core's own reading).",
         "  [name='AU_BS_I_GAP']",
         f"  AU_BS_I_GAP = {L('a1_i')}*AU_BS_I_GAP(-1) + {L('a2_i')}*AU_BS_I_GAP_LAG(-1)",
         f"              + {L('alpha_i_belief')}*AU_BS_PI_GAP(-1) - {L('beta_u_belief')}*AU_BS_U_GAP + res_bs_i_gap;",
         "",
         "  [name='AU_BS_I_GAP_LAG']",
         "  AU_BS_I_GAP_LAG = AU_BS_I_GAP(-1) + res_bs_i_gap_lag;",
         "",
         "  // b_pi_au_gap (:2103). The realised-price feed reads AUSPAC's LIVE AU_PI_M / AU_PIBAR (both PERCENT,",
         "  // as production's) and AU_DPCOM (FRACTION => 100*). ⚠ alpha_pc_belief*(piQ(-1) - pibar_au(-1)) DROPPED:",
         "  // piQ is DATA-blocked, so pibar_au loads -beta_pc_m here against production's -(alpha_pc + beta_pc_m).",
         "  [name='AU_BS_PI_GAP']",
         f"  AU_BS_PI_GAP = {L('lambda_pi_belief')}*AU_BS_PI_GAP(-1)",
         f"               + {L('kappa_pi_belief')}*( {L('w_qn_m')}*AU_BS_QM_GAP(-1)",
         f"                                 + ({L('w_qn_nm')} + {L('w_qn_ag')})*AU_BS_YHAT_NM(-1)",
         f"                                 + {L('w_qn_nmk')}*AU_BS_YHAT_NMK_GAP(-1)",
         f"                                 + {L('w_qn_dw')}*AU_BS_YHAT_DW_GAP(-1) )",
         f"               + {L('beta_pc_m_belief')}*(AU_PI_M(-1) - AU_PIBAR(-1))",
         f"               + {L('gamma_oil_belief')}*(100*AU_DPCOM(-1)) + res_bs_pi_gap;",
         "",
         "  // b_u_gap (:2106), CONTEMPORANEOUS. PERCENT state on FRACTION gaps: the 100* is the VISIBLE bridge.",
         "  // Production has no innovation here; res_bs_u_gap is never fired.",
         "  [name='AU_BS_U_GAP']",
         f"  AU_BS_U_GAP = {L('rho_u_gap')}*AU_BS_U_GAP(-1)",
         f"              + 100*({L('okun_coeff')})*( {L('w_okun_m')}*AU_BS_QM_GAP + {L('w_okun_nm')}*AU_BS_YHAT_NM",
         f"                                 + {L('w_okun_nmk')}*AU_BS_YHAT_NMK_GAP ) + res_bs_u_gap;",
         "",
         "  // b_yhat_us (:2109). PERCENT, the core's class.",
         "  [name='AU_BS_YHAT_US']",
         f"  AU_BS_YHAT_US = {L('lambda_q_us_belief')}*AU_BS_YHAT_US(-1) + res_bs_yhat_us;",
         "", ""]
    open(os.path.join(OUT, 'belief_state_eqns.inc'), 'w').write("\n".join(E))
    print(f"make_belief_core: wrote belief_state_decl.inc + belief_state_eqns.inc ({len(BS)} AU_BS_* laws, ROW B1)")
    print("  cherrypick names for the joint model:\n    '" + "', '".join(t for _, t, _ in BS) + "'")


if __name__ == '__main__':
    sys.exit(main())
