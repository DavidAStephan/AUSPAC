// --+ options: stochastic,json=compute +--
// AUSPAC policy block — THE TAYLOR RULE (register §1.-79; SPEEDS PORTED at P54, see
// below). Replaces, not extends,
// the §1.-70 reduced-form AR(2) placeholder, which said of itself: "It is a DISCLOSED
// PLACEHOLDER and it is replaced — not extended — when the nominal block migrates
// (production's live rule is a Taylor rule on the unemployment gap, register B1)."
// This is that migration.
//
// WHY NOW, AND IT IS NOT HOUSEKEEPING. §1.-78 promoted the missing rule from "the
// reason parity 3's crowding-out legs miss" (§1.-75) to THE REASON A WALL FAILS:
// `tot_parking` WALL T6 fires because AUSPAC's slack gap never closes — AU_U_GAP
// diverges monotonically to -2.60pp on a permanent ToT shock and is still widening at
// the horizon — so the wage host's Phillips leg drives a permanent real-wage drift.
// A Phillips curve is only well posed if the slack it reads MEAN-REVERTS, and nothing
// in AUSPAC made it. A policy rule reacting to slack is what makes it.
//
// ⚠⚠⚠ THE PRECONDITION FOUND AN OBJECT MISMATCH FIRST, AND IT HAD TO BE FIXED BEFORE
// THE RULE COULD BE PORTED AT ALL. Production's `i_gap` is the NOMINAL cash-rate gap
// (au_pac.mod:110 "Nominal cash rate (%/q): Taylor-rule gap i_gap plus the
// time-varying neutral anchor ibar"; :2261 `i_au = i_gap + ibar`), and where
// production wants a real rate it writes the difference out (`alpha_ph_r`'s comment at
// :1788: "REAL-rate-gap forcing (i_gap - pi_au_gap)"). AUSPAC's AU_I_GAP was an
// EX-POST REAL gap from §1.-70 to §1.-78, under a header in build_dbase.m asserting
// "Same object class as production's belief state i_gap". A Taylor rule cannot be
// written on a real rate without changing what its inflation coefficient means, so
// §1.-79 corrected the object first and measured that correction on its own. See
// data/build_dbase.m for the construction and for why the mismatch survived four
// sessions of parity work.
//
// THE FORM IS PRODUCTION'S, au_pac.mod:2291:
//   i_gap = lambda_i*i_gap(-1)
//         + (1 - lambda_i)*(alpha_i_live*pi_au_gap(-1) - beta_u*(100*u_gap(-1)))
//         + eps_i;
// at lambda_i = 0.9576, alpha_i_live = 0.3001, beta_u = 0.644. B1's full swap put the
// activity leg on the UNEMPLOYMENT gap (MARTIN), not the output gap, and AUSPAC
// follows it.
//
// ⚠⚠ THE 100x BRIDGE IS ABSENT HERE AND ITS ABSENCE IS THE CORRECT PORT. Production
// writes `100*u_gap` because ITS u_gap is FRACTION class (0.01 = 1pp). AUSPAC's
// AU_U_GAP is already in PERCENTAGE POINTS (the supply block, §1.-75/-76 — its sd is
// 0.33pp, not 0.0033). Carrying production's `100*` across would be a 100x error of
// exactly the class the two-unit-classes doctrine exists to prevent, so it is stated
// here rather than left to be noticed. AU_PI_GAP is %/q, the same class as
// production's pi_au_gap, so that leg needs no bridge either.
//
// ⛔ NO LONGER ESTIMATED — PORTED AT P54 (driver NEXT_SESSION_dd_twin_IRF_REPLICATION.md
// §1 row 1, under the §1.-136 FULL FIDELITY FIRST ruling). §1.-79 estimated the three
// speeds natively, on the coefficient policy's reading that a policy reaction function
// is a behavioural relation and not a theory target. That reading is not withdrawn — it
// is DEFERRED: AUSPAC is to RECREATE production first and re-estimate per block later,
// against the recreated baseline, because otherwise a changed number cannot be told from
// a wrong one. So policy.m now READS production's lambda_i / alpha_i_live / beta_u from
// dynare/aux/model_object.json and sets
//     au_taylor_rho  = lambda_i                       (0.9576)
//     au_taylor_pi_r = (1 - lambda_i)*alpha_i_live    (long-run alpha 0.3001)
//     au_taylor_u_r  = -(1 - lambda_i)*beta_u         (long-run beta_u 0.644)
// [superseded, noted 2026-11-29 (review of the code against ECB-MC, register 1.-1222)] the three ported values above are HISTORY: later rows re-set the rule,
// and the compiled model carries au_taylor_rho 0.92, au_taylor_pi_r 0.0815 (long-run response 1.02) and au_taylor_u_r -0.0273. Read the live values
// with `python3 auspac/aux/model_facts.py au_taylor_rho`, never from this header.
// The values initialised below are OLS START VALUES ONLY — set_param_value overwrites
// them after the fit and before cherrypick, so what SHIPS is production's. The native
// fit is still re-run every cycle and printed as a COMPARATOR (never archived to a file
// that the seal cycle regenerates — see the policy.m header for why that matters).
// The rule stays in REDUCED FORM because dyn_ols is linear in parameters and
// (1-rho)*alpha is not; the structural long-run coefficients are recovered and
// reported as alpha = au_taylor_pi_r/(1-au_taylor_rho) and likewise for the slack leg.
//
// ⚠ SIGN CONVENTION: the slack leg is written with a PLUS and is expected to estimate
// NEGATIVE (more unemployment -> a lower policy rate). Folding the minus into the
// parameter would make a wrong-signed estimate look right in the report, which is the
// trap `fx_ok` exists to catch elsewhere.
//
// WHY THIS IS A SEPARATE EQUATION FROM THE COMPANION'S. consumption.mod's var_model
// declares its OWN law for AU_I_GAP — the agents' PERCEIVED law, which is what the PAC
// expectation is minted from. This file declares the REALIZED law the simulation runs.
// Production makes the same split (belief `b_i_gap` at a1_i/alpha_i_belief/
// beta_u_belief vs the live rule) and that split IS the insulated-belief-VAR property
// (register §5, closed). ⚠ They no longer coincide numerically: the companions keep a
// reduced AR while the realized law gains two reaction legs. That is production's own
// configuration, and it is disclosed rather than repaired.
//
// THE NOMINAL ANCHOR. AU_PIBAR is production's own law (au_pac.mod:2335) at
// production's own compiled constants, read from dynare/aux/model_object.json — in
// build_dbase.m for the SERIES and, since P54, in policy.m for the PARAMETERS too
// (they were typed literals here while build_dbase.m read them: two copies of one
// constant, the WALL 10 pattern; the literals below are now placeholders).
// ⭑ AND PRODUCTION'S pibar_au IS ENDOGENOUS, NOT EXOGENOUS. The ruled ledger's C-3
// (auspac/aux/equivalence_ledger.txt rows UP-policy / UP-policy-pibar) contrasts the
// AUSPAC's "endogenous AU_PIBAR with indexation" against "production's exogenous
// pibar_au". Against the compiled model that is FALSE — pibar_au is ENDOGENOUS
// (model_object.json; au_pac.mod:2335) and its law is the one below, term for term, at
// the same three constants, indexing to the same object (production's pi_au is CPI
// inflation; AU_PQ is au_cpi, build_dbase.m:173). The anchor is ALREADY a faithful port.
// The ledger is a RULED artefact and is not edited from here; see
// research/dd_twin_irf_replication_2026-08-24/FINDINGS_P54.md §5.
// The anchor is what gives AUSPAC an inflation TARGET at all, and with the rule it
// closes §1.-74's disclosed nominal indeterminacy
// ("wages homogeneous in prices and prices in wages => the nominal LEVEL has a unit
// root"). ⚠ `ibar` is NOT wired to `pibar` — production keeps them independent and
// register §5.47 ruled that Fisher wiring "not worth doing", so porting it would be
// porting a wiring production ruled against.

var AU_I_GAP AU_I_GAP_LAG AU_PIBAR AU_PI_GAP AU_PI_GAP_TAR AU_PITAR_EFF;   // ROW N3.4

varexo
AU_PITAR_DEV   // ROW N3.1: the inflation target's deviation from au_pi_ss, %/q -- IDENTICALLY ZERO in history and on every baseline
res_AU_I_GAP
res_AU_PIBAR
res_AU_PI_GAP

// EXOGENOUS here (this block estimates in isolation off the bridge) and ENDOGENOUS in
// the joint model, where the price block produces AU_PQ and the supply block AU_U_GAP.
AU_PQ
AU_U_GAP
;

parameters
au_taylor_rho     // PORTED P54 = lambda_i                    (production 0.9576)
au_taylor_pi_r    // PORTED P54 = (1-lambda_i)*alpha_i_live    (REDUCED FORM)
au_taylor_u_r     // PORTED P54 = -(1-lambda_i)*beta_u         (REDUCED FORM, NEGATIVE)
au_lambda_pibar   // anchor persistence        (production lambda_pibar = 0.93)
au_omega_pibar    // de-anchoring weight       (production omega_pibar  = 0.30)
au_pi_ss          // long-run inflation target (production pi_ss_au     = 0.625 %/q)
;

// OLS START VALUES ONLY. policy.m overwrites all six of these with production's
// compiled values (set_param_value) after the native fit and before cherrypick.
au_taylor_rho   = 0.90;
au_taylor_pi_r  = 0.02;
au_taylor_u_r   = -0.02;

// PLACEHOLDERS since P54 — READ from the compiled ll model in policy.m, and the same
// three constants build the AU_PIBAR series in build_dbase.m, so a divergence between
// the two copies shows up as a non-zero res_AU_PIBAR at the gate. That is the WALL 10
// pattern, and P54 removed the hand-typed half of it.
au_lambda_pibar = 0.93;
au_omega_pibar  = 0.30;
au_pi_ss        = 0.625;

model;

  // Production's inflation anchor, au_pac.mod:2335. The LR target is a blend of the
  // fixed pi_ss and LAGGED realized inflation, so persistent surprises partially
  // DE-ANCHOR it — which is why this is a target with slack in it rather than a
  // constant, and why the Taylor rule it feeds is not a hard nominal peg.
  [name='AU_PIBAR']
  AU_PIBAR = au_lambda_pibar*AU_PIBAR(-1)
           + (1 - au_lambda_pibar)*((1 - au_omega_pibar)*(au_pi_ss + AU_PITAR_DEV)   // ROW N3.1: the anchor's attractor IS the target
                                    + au_omega_pibar*(100*diff(log(AU_PQ(-1)))))
           + res_AU_PIBAR;

  // ROW N3.4: the PERCEIVED target deviation -- the announced target filtered at the anchor's OWN speed. RESIDUAL-FREE and zero on
  // every baseline. Read by every nominal rate LEVEL (financial, fiscal, dwelling); the price-level paths keep AU_PITAR_DEV itself.
  [name='AU_PI_GAP_TAR']
  AU_PI_GAP_TAR = 100*diff(log(AU_PQ)) - au_pi_ss - AU_PITAR_DEV;   // ROW WT: read by the rule alone

  [name='AU_PITAR_EFF']
  AU_PITAR_EFF = au_lambda_pibar*AU_PITAR_EFF(-1) + (1 - au_lambda_pibar)*AU_PITAR_DEV;

  // au_pac.mod:2265. Both terms are %/q, so there is no bridge here and there must
  // not be one.
  [name='AU_PI_GAP']
  AU_PI_GAP = 100*diff(log(AU_PQ)) - AU_PIBAR + res_AU_PI_GAP;

  // THE RULE. Reduced form; see the header for why, and for why the slack leg carries
  // a plus sign and is expected to come out negative.
  [name='AU_I_GAP_RULE']
  AU_I_GAP = au_taylor_rho*AU_I_GAP(-1)
           + au_taylor_pi_r*AU_PI_GAP_TAR(-1)   // ROW WT: reads the target path, not the belief AU_PIBAR
           + au_taylor_u_r*AU_U_GAP(-1)
           + res_AU_I_GAP;

  // Retained. The §1.-70 AR(2) pair existed partly because `dyn_ols` CANNOT READ A
  // SINGLE-EQUATION MODEL (get_ast.m collapses a one-element array to a struct and
  // getEquationsByTags rejects it), and partly to mirror production's var_i_gap_lag
  // Fix-C pair. The first reason is now moot — this block holds four equations — but
  // the state is kept because the belief companions declare AU_I_GAP_LAG and dropping
  // it would silently change what they are minted from.
  [name='AU_I_GAP_LAG']
  AU_I_GAP_LAG = AU_I_GAP(-1);

end;
