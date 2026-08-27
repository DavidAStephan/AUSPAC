// --+ options: stochastic,json=compute +--
// ⚠ NO transform_unary_ops, and that is deliberate rather than an omission. This block
// has no PAC host, and the CES equation below carries log() and exp() of ENDOGENOUS
// variables; with the option on, each becomes an AUX_UOP auxiliary that would have to
// be cherrypicked into the joint model for nothing (§1.-71 measured the same trap on
// the composite-target side). Every other block keeps the option because its PAC target
// needs it.
// dd-twin STRUCTURAL supply side (register §1.-76). This block replaces the §1.-75
// filter-based stand-in — the one that block's own header said "a real supply block
// replaces these two series and nothing else".
//
// WHAT IS NOW STRUCTURAL, AND WHAT IS NOT. Say this before anything else, because the
// §1.-75 header's honesty about being a filter is exactly what made it replaceable:
//
//   POTENTIAL OUTPUT   STRUCTURAL. A CES production function over a perpetual-inventory
//                      capital stock and trend effective labour, at the substitution
//                      elasticity and capital share the compiled model itself writes
//                      into ln_QN_nm (au_pac.mod:2480). Capital ACCUMULATES THE TWIN'S
//                      OWN INVESTMENT, so potential output is an endogenous state that
//                      responds to the model's investment — which is production's own
//                      ruling that potential reads ACTUAL capital, not a smoothed path.
//   TREND PRODUCTIVITY STRUCTURAL. AU_PROD_TR = AU_YSTAR_L - AU_NSTAR_L, potential
//                      output per trend head. Its efficiency component is the wp1044
//                      Eq-7 BROKEN DETERMINISTIC TREND of the inverted-CES Solow
//                      residual — deterministic, so it cannot bend to the cycle.
//   THE NAIRU          ⚠⚠ NOT STRUCTURAL. AU_UBAR is still a trend of the unemployment
//                      rate. It is now production's OWN NAIRU proxy (full-history
//                      two-sided HP(1e5), ported verbatim from
//                      data/build_u_meas_rep_observable.m) rather than a one-sided
//                      40-quarter trailing mean, and that is a real fix — the trailing
//                      mean carried a MEASURED 0.68pp end-of-sample bias, a permanent
//                      phantom unemployment gap under every block that loads slack. But
//                      it is a trend, not a structural object, and it stays a NAMED
//                      DEBT. TWO structural constructions were built and both failed;
//                      the measurements are in data/supply_construction_report.txt and
//                      the short version is: the wage Phillips curve does not identify
//                      a NAIRU on AU data (ML piles up at signal/noise 1e-6 and returns
//                      a CONSTANT 6.28pp with a slack coefficient of -0.019), and an
//                      Okun-identified NAIRU is CIRCULAR because the NAIRU re-enters
//                      potential output through the labour-supply term at CES weight
//                      0.65 — the fixed point collapses onto u* = u.
//
// WHY THE CIRCULARITY MATTERS BEYOND THIS BLOCK: it is a general property of any
// supply side in this family. Potential output needs employment at the NAIRU; so a
// NAIRU identified FROM the output gap has no independent content. Production escapes
// it by making u_star_gap exogenous (au_pac.mod:2713, AR(0.97) on eps_ustar) and
// calibrating it. The twin now does the same thing with the same object.
//
// THE OKUN RELATION IS STILL ESTIMATED, AND IT IS A GENUINE FREE ESTIMATE AGAIN.
// Under the rejected Okun-NAIRU design the coefficients would have been the
// identifying restriction and the regression a tautology. With the NAIRU built from
// the unemployment rate alone and the output gap from the production function alone,
// their agreement is evidence rather than construction.
//
// UNITS, unchanged and still the sharpest edge in the twin. AU_Y_GAP is FRACTION class
// (0.01 = 1pp), matching production's yhat_nm_dem EXACTLY, so a_n_y ports with NO
// bridge. AU_U_GAP is PERCENT class (pp) while production's u_gap is FRACTION, so every
// consumer of it carries its own visible /100. AU_KB/AU_KH/AU_K are in $bn — and SO
// ARE THE INVESTMENT FLOWS SINCE §1.-94, so the /1000 that used to sit inside the two
// accumulation identities below is GONE. It was there because the stocks were $bn and
// the flows were $m; the scale-hygiene pass bridged every cvm flow ONCE at
// data/build_dbase.m, so a division here would now be the DOUBLE-BRIDGE 1000x (the
// §1.-84 ik_closure_probe was VOID on exactly that error, caught by its trend-OFF
// control). Why $bn at all is unchanged: dynatol.f is an ABSOLUTE residual tolerance
// (§1.-73) and a stock carried in $m at ~8e6 would floor its accumulation residual at
// ~1e-9, which is the gate's own wall. pilot_gate WALL 7 asserts the identity to
// machine zero and carries a negative control, so the removal is measured, not assumed.

var
AU_KB
AU_KH
AU_K
AU_NSTAR_L
AU_ELS_L
AU_YSTAR_L
AU_PROD_TR
AU_U_GAP
AU_U
AU_HD_GAP
AU_KB_NM
AU_WDR_DD
AU_WDR_CAP
AU_QN_NM_L
;

varexo
AU_IB_M
AU_IB_NM
AU_IH
AU_NSUP_L
AU_LSUP_L
AU_EFF_L
AU_UBAR
AU_Y_GAP
AU_POP_L
AU_WDR_L
res_AU_KB
res_AU_KH
res_AU_KB_NM
res_AU_U_GAP
res_AU_HD_GAP
;

parameters
au_delta_k
au_delta_h
au_ces_sigma
au_ces_alpha
au_ces_gamma_l
au_u_rho
au_okun
au_rho_hd
au_kappa_xq
au_rho_wdrcap
au_chi_wdrcap
au_g_world
;

// Placeholders only. supply.m OVERWRITES all five calibrated values from
// data/supply_calib.mat, which build_dbase.m writes from the SAME constants it used to
// construct the series — so there is one source and a mismatch is impossible rather
// than merely unlikely. Hardcoded baselines have silently decoupled from their source
// three times in this repo; this file is not allowed to be the fourth.
au_delta_k     = 0.0134;
au_delta_h     = 0.00718;
au_ces_sigma   = 0.5366;
au_ces_alpha   = 0.35;
au_ces_gamma_l = 4.5;
au_u_rho       = 0.80;
au_okun        = 0.50;
// M5 STEP A placeholders. supply.m OVERWRITES all four from dynare/aux/model_object.json
// (the compiled production model) and ASSERTS equality to 1e-12 in the block report.
au_kappa_xq    = 0.24;
au_rho_wdrcap  = 0.90;
au_chi_wdrcap  = 1.00;
au_g_world     = 0.75;
au_rho_hd      = 0.714;   // placeholder; supply.m overwrites from supply_calib.mat

model;

  // ---- capital: two perpetual-inventory stocks, one identity each.
  // Production carries delta_k for business capital (au_pac.mod:1253) and delta_h for
  // dwellings (:1597), and a single rate cannot serve both: a one-stock PIM at delta_k
  // undershoots the ABS stock's measured growth by 23% against the two-stock's 10%.
  // The residuals exist so the identity can be INVERTED and walled, not because
  // anything is meant to drive them.
  [name='AU_KB']
  AU_KB = (1 - au_delta_k)*AU_KB(-1) + (AU_IB_M + AU_IB_NM) + res_AU_KB;

  [name='AU_KH']
  AU_KH = (1 - au_delta_h)*AU_KH(-1) + AU_IH + res_AU_KH;

  [name='AU_K']
  AU_K = AU_KB + AU_KH;

  // ---- THE DWELLINGS-PER-CAPITA SCARCITY GAP (register §1.-96; rule
  // research/dd_twin_ih_port_2026-08-22/DECISION_RULE.md). Production's own law,
  // au_pac.mod:2533:  hd_gap = rho_hd*hd_gap(-1) + (dln_pop_bar - dln_k_dw)
  // — it rises when population outgrows the dwelling stock, and the dwelling target
  // loads it at a_ih_hd = 0.301, as large as the income loading itself. This is the
  // REALIZED law and it lives HERE because AU_KH does; the dwelling block carries the
  // agents' PERCEIVED AR(1) for its companion and is deliberately not cherrypicked —
  // the twin's established perceived/realized convention (§1.-72), the same one
  // AU_I_GAP already follows.
  //
  // ⚠ ONE diff() OF A DIFFERENCE, never two diff() terms combined with a minus: that
  // shape aborts dynare-preprocessor 7.0 on an unguarded std::optional (§1.-73/§1.-78).
  // It is also the clearer statement — hd_gap accumulates the growth of population PER
  // DWELLING. FRACTION class (accumulated log differences), like production's, so
  // a_ih_hd ports with NO /100 bridge; the block's other ll component AU_I_GAP is
  // PERCENT and carries its bridge at its own weight.
  //
  // au_rho_hd is PORTED, not estimated — a theory-side persistence (coefficient policy:
  // impose targets, estimate speeds, calibrate where unidentified and disclose).
  // The loop it closes is NEGATIVE feedback and is broken by TWO lags: more building ->
  // bigger AU_KH -> less scarcity -> lower AU_IH_TARGET(-1) -> less building, with the
  // host reading the target at a further lag. pilot_gate WALL 12 asserts this identity
  // inverts to machine zero against the bridge's own construction.
  [name='AU_HD_GAP']
  AU_HD_GAP = au_rho_hd*AU_HD_GAP(-1) + diff(AU_POP_L - log(AU_KH)) + res_AU_HD_GAP;

  // ---- trend labour input, WITH THE NAIRU CARRIED AS A LIVE FACTOR. AU_NSUP_L and
  // AU_LSUP_L are trend labour supply in heads and in hours EXCLUDING the (1 - u*/100)
  // margin; it is multiplied back in HERE rather than folded into the bridge series.
  // That is what makes AU_UBAR a MODEL STATE. Without this split a NAIRU shock — one of
  // the ten certified standard shocks — has literally no transmission in the twin,
  // because the NAIRU would only ever have entered through data already built. It is
  // production's own wiring: dln_n_star_bar carries dln_emprate, which IS the NAIRU
  // margin (au_pac.mod:2711), into trend employment and hence into potential output.
  // ⚠ It does NOT make the NAIRU structural — see the header. It makes it LIVE.
  [name='AU_NSTAR_L']
  AU_NSTAR_L = AU_NSUP_L + log(1 - AU_UBAR/100);

  [name='AU_ELS_L']
  AU_ELS_L = AU_EFF_L + AU_LSUP_L + log(1 - AU_UBAR/100);

  // ---- the production function. This is au_pac.mod:2480's algebraic form verbatim:
  //   ln_QN_nm = le + (sigma/(sigma-1))*log( alpha*exp(((sigma-1)/sigma)*(ln_K - le)) + (1-alpha) )
  // with le the log of effective labour. Written on the RATIO (log K - le) so every
  // term inside the exponential is O(1) whatever the level of the stock.
  // AU_ELS_L is exogenous: it is trend efficiency x trend employment x trend hours, and
  // all three are trends. Capital is NOT — that is where potential output becomes
  // endogenous, and it is deliberate (memory project_capital_in_potential_output:
  // potential reads ACTUAL capital, a standing production ruling).
  [name='AU_YSTAR_L']
  AU_YSTAR_L = au_ces_gamma_l + AU_ELS_L
             + (au_ces_sigma/(au_ces_sigma - 1))
               * log( au_ces_alpha*exp(((au_ces_sigma - 1)/au_ces_sigma)*(log(AU_K) - AU_ELS_L))
                      + (1 - au_ces_alpha) );

  // ============================================================================
  // ⭑⭑⭑ M5 STEP A — THE NON-MINING-MARKET SECTOR POTENTIAL (DECISION_RULE_M5A.md).
  // ADDITIVE ONLY: nothing above changes, and NOTHING IN THE TWIN READS THESE FOUR YET.
  // They exist because production's yhat_nm_dem (:3156) needs ln_QN_nm, and both frozen
  // quasi-industries need yhat_nm_dem. FINDINGS_M5_SCOPING.md §3 is the measurement.
  // ⛔ AU_YSTAR_L ABOVE IS DELIBERATELY UNTOUCHED. It is the AGGREGATE potential and must
  // keep AGGREGATE capital; swapping its input for AU_KB_NM would be a category error
  // dressed as a fidelity gain.
  // ============================================================================

  // ---- non-mining-market capital, production's ln_K_nm (:2465-2466). This is the AU_KB
  // line with the MINING FLOW REMOVED — production's CES input excludes mining AND
  // dwellings, and the twin's AU_K = AU_KB + AU_KH includes both. The residual is here for
  // the same reason AU_KB's and AU_KH's are: so the identity can be INVERTED and walled
  // against build_dbase.m's own accumulation, not because anything is meant to drive it.
  [name='AU_KB_NM']
  AU_KB_NM = (1 - au_delta_k)*AU_KB_NM(-1) + AU_IB_NM + res_AU_KB_NM;

  // ---- de-drifted world demand, au_pac.mod:2470 verbatim:
  //        ln_wdr_dd = ln_wdr_dd(-1) + (dln_wdr - g_world),  SS = 0
  // ⚠⚠ THE /100 IS THE VISIBLE BRIDGE AND IT IS LOAD-BEARING. g_world = g_y = 0.75 is %/q
  // (au_pac.mod:1198 -> :1194), while AU_WDR_L is a FRACTION log level — build_dbase.m:310
  // builds it as ln_wdr_obs_x100/100, its own visible bridge. Taking the deviation in
  // FRACTION is what lets au_kappa_xq below port 1:1 with NO second bridge. fiscal.mod:97
  // and exports.mod:162-168 carry the identical idiom on the identical 0.75.
  // ⚠ ONE diff() of a single argument — never two diff() terms combined with a minus, the
  // shape that aborts dynare-preprocessor 7.0 (§1.-73/§1.-78), as AU_HD_GAP above notes.
  // NO RESIDUAL: an identity in a series the twin already carries.
  [name='AU_WDR_DD']
  AU_WDR_DD = AU_WDR_DD(-1) + (diff(AU_WDR_L) - au_g_world/100);

  // ---- gradual capacity absorption, au_pac.mod:2472 verbatim. SS = 0, long-run gain 1:
  // capacity follows a permanent world-demand shift with a build lag instead of jumping
  // with it. NO RESIDUAL, same reason.
  [name='AU_WDR_CAP']
  AU_WDR_CAP = au_rho_wdrcap*AU_WDR_CAP(-1) + (1 - au_rho_wdrcap)*AU_WDR_DD;

  // ---- and the sector potential itself: au_pac.mod:2482, term for term.
  //   ln_QN_nm = (ln_N_eff + ln_lambdaN)
  //            + (sigma/(sigma-1))*log( alpha*exp(((sigma-1)/sigma)*(ln_K_nm - le)) + (1-alpha) )
  //            + kappa_xq*((1 - chi_wdrcap)*ln_wdr_dd + chi_wdrcap*ln_wdr_cap)
  // ⭑ AU_ELS_L IS THE RIGHT LABOUR INPUT AND THAT IS PRODUCTION'S OWN CHOICE, not a twin
  // simplification: ln_N_eff (:2468) is pop x partrate x hours x (1-u*) and ln_lambdaN
  // (:2670) is labour-augmenting technology — BOTH AGGREGATE. Production uses aggregate
  // labour and SECTORAL CAPITAL here. Only the capital needed splitting.
  // ⭑ au_ces_sigma / au_ces_alpha are production's sigma_nm / alpha_nm exactly (supply.m
  // reads C.sigma_nm / C.alpha_nm), so this CES and AU_YSTAR_L's are the same function.
  // ⛔ NO NEW LEVEL CONSTANT: au_ces_gamma_l is REUSED, so AU_YSTAR_L - AU_QN_NM_L is
  // EXACTLY the capital narrowing plus the capacity term and nothing else. A second gamma
  // would be a normalisation CHOICE, and declining to make one is the minimal-choice
  // option — disclosed here rather than buried.
  // ⛔ au_chi_wdrcap = 1 in the compiled model, so the (1 - au_chi_wdrcap)*AU_WDR_DD leg is
  // MULTIPLIED BY ZERO. It is written anyway — present and weightless — so the port is
  // verbatim and Check J's class is VISIBLE here rather than silently dropped.
  [name='AU_QN_NM_L']
  AU_QN_NM_L = au_ces_gamma_l + AU_ELS_L
             + (au_ces_sigma/(au_ces_sigma - 1))
               * log( au_ces_alpha*exp(((au_ces_sigma - 1)/au_ces_sigma)*(log(AU_KB_NM) - AU_ELS_L))
                      + (1 - au_ces_alpha) )
             + au_kappa_xq*((1 - au_chi_wdrcap)*AU_WDR_DD + au_chi_wdrcap*AU_WDR_CAP);

  // ---- trend labour productivity: potential output per TREND head. This is the object
  // the price block's target is a markup over (§1.-75), so it is the single most
  // consequential equation in the block. AU_NSTAR_L is exogenous, so the only channel
  // by which a shock reaches trend productivity is the capital stock — four orders of
  // magnitude below the certified inflation response, computed in
  // data/supply_construction_report.txt rather than asserted.
  [name='AU_PROD_TR']
  AU_PROD_TR = AU_YSTAR_L - AU_NSTAR_L;

  // ---- OKUN. A POSITIVE output gap LOWERS the unemployment gap, so au_okun is
  // expected positive and is REPORTED rather than imposed. Units: AU_Y_GAP is a
  // fraction and AU_U_GAP is in pp, so au_okun is "pp of unemployment per unit of log
  // output gap" — the bridge is inside the coefficient by construction and is stated
  // here rather than written as /100.
  [name='AU_U_GAP']
  AU_U_GAP = au_u_rho*AU_U_GAP(-1) - au_okun*AU_Y_GAP + res_AU_U_GAP;

  // ---- the unemployment RATE, reconstituted. Carried because it is what production's
  // certified battery reports (u_gap, u_meas_rep), so the parity harness can compare an
  // unemployment response instead of recording a registry gap.
  [name='AU_U']
  AU_U = AU_UBAR + AU_U_GAP;

end;
