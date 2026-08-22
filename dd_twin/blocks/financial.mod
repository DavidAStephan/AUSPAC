// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin financial / FX block (register §1.-74 Phase A) — the TERM STRUCTURE the
// twin did not have, the exchange rate, and the realized law of the business user
// cost that together turn a policy innovation into an investment channel.
//
// WHY THIS BLOCK CAME NEXT, and it is a measurement not a preference. §1.-72 and
// §1.-73 both measured the same hole: a 100bp policy innovation could reach BUSINESS
// investment by no path at all. Mining's target is commodity-only (`sigma_ibm` = 0)
// and non-mining's kind-ll component is `AU_RKB_GAP`, whose law in the twin was an
// AR(1) driven by its own residual — a state that is wired, weighted (pilot gate WALL
// 6 ratio 0.264) and never moves. Production's certified answer moves business
// investment −2.1568% on that shock and its 10y rises +0.2062pp; the twin managed
// −0.0017%. This block supplies the missing link.
//
// THERE IS NO PAC TARGET HERE, and there should not be. Production's own long rate is
//   i_10y_eh = pv_i + tp + cp_gap        (au_pac.mod:2834)
// an EXPECTATIONS-HYPOTHESIS IDENTITY, not an error-correction block: the long rate
// is the average expected short rate plus a premium. So the twin writes the identity,
// not a host. The precondition (§1.-72/§1.-73) does not apply — there is no target to
// read gap loadings off — and saying so explicitly matters, because the reflex of
// reaching for a composite target here would invent a block production does not have.
//
// THE EH WEIGHTS ARE IMPOSED, AND DERIVED RATHER THAN FITTED. Under the policy block's
// estimated AR(2) law the expected path is E_t[i_{t+h}] = e1'A^h z_t with
// z_t = [i_gap_t, i_gap_{t-1}]', so a 10-year (H=40 quarter) average rate is a FIXED
// linear function of the two states. financial.m computes those two weights from
// blocks/policy_block_report.txt and writes them here before cherrypick — no
// regression, no tuning, and they move automatically if the policy block is
// re-estimated. Coefficient policy: the term structure is a THEORY target, so it is
// imposed; the FX and user-cost speeds below are speeds, so they are estimated.
//
// ⚠ THE COMPARISON THIS SETS UP, stated before it is run. Production's `pv_i` is the
// PV of the BELIEF VAR's expected short rate at `a1_i` = 0.93, which is far more
// persistent than the twin's realized AR(2) (L1 + L2 ≈ 0.66). The EH mapping is the
// same in both; the perceived persistence is not. So the twin's long rate should move
// roughly a third of production's on the same shock, and if it does, that gap is
// attributable to the belief/realized wedge alone rather than to anything structural.
//
// THE TERM PREMIUM IS THE RESIDUAL, deliberately. `res_AU_I10Y` inverts on history to
// exactly the EH residual — the observed term premium — so the parity exercise, which
// zeroes every residual, delivers the PURE expectations response, and the same
// residual is the term-premium shock a future `eps_tp` parity leg needs.
//
// ⚠ R-B3(a) PROBED AND KILLED (register §1.-101, research/dd_twin_rb3a_2026-08-22/). Under
// PF the model-consistent EH object (1/40)*sum_{h=0}^{39} AU_I_GAP(+h) was built as a
// generator option (model/build_joint_mce.m, default OFF): it compiles, solves, leaves the
// PESTAR fixed point untouched, anticipates dated shocks (10y impact 0.4020 -> 0.2915 over
// k = 1..16, from 0.5149 then exactly 0) — and FAILS LEG C at 1.510e-03 against 1e-3,
// because the no-shock baseline's policy gap drifts (+2.0 %/q at Q201, D1/D3) and no
// constant terminal continuation of a drifting gap is correct. So the PERCEIVED-law EH
// weights below are the PERMANENT PF stance (option (b), §1.-89): a deliberate
// belief/realized wedge, production's insulated-belief design read one way. Re-runnable in
// one command if D1/D3 are ever paid: probes/run_rb3a_probe.m.
//
// OBJECT MISMATCH ON FX, disclosed: `AU_S_GAP` is built on the NOMINAL trade-weighted
// index (production's `s_gap` is a REAL exchange rate gap) because a real TWI needs a
// foreign price LEVEL the bridge does not carry. Sign convention is production's:
// NEGATIVE = APPRECIATION, carried in build_dbase.m in one place.

var
AU_I10Y_GAP
AU_S_GAP
AU_RKB_GAP
;

varexo
AU_I_GAP
res_AU_I10Y
res_AU_S_GAP
res_AU_RKB_GAP
;

parameters
au_i10y_i0
au_i10y_i1
au_s_rho
au_s_uip
au_rkb_i10y
au_rkb_ar_L1
;

// IMPOSED, overwritten by financial.m with the expectations-hypothesis weights
// derived from the policy block's estimated AR(2). The values here are placeholders
// and are asserted against in the block report.
au_i10y_i0 = 0.10;
au_i10y_i1 = 0.05;

au_s_rho     = 0.80;
au_s_uip     = 1.00;
au_rkb_i10y  = 0.50;
au_rkb_ar_L1 = 0.50;

model;

  // THE TERM STRUCTURE. Expectations hypothesis: the 10-year rate gap is the average
  // expected policy-rate gap over 40 quarters, plus a premium that is the residual.
  [name='AU_I10Y_GAP']
  AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y;

  // THE EXCHANGE RATE. Persistent, and appreciating when the long rate rises — the
  // UIP leg, ESTIMATED. Sign: AU_S_GAP negative = appreciation, so a positive
  // au_s_uip is the economically expected sign and the fx_ok wall tests it on the
  // simulated IRF rather than on the coefficient (a wrong sign passed every
  // magnitude gate in production once already).
  [name='AU_S_GAP']
  AU_S_GAP = au_s_rho*AU_S_GAP(-1) - au_s_uip*AU_I10Y_GAP + res_AU_S_GAP;

  // THE BUSINESS USER COST, given a realized law at last. This equation is what makes
  // the investment rate channel live: `AU_RKB_GAP` is non-mining investment's kind-ll
  // component, and until now its only driver was its own residual. The block's
  // PERCEIVED law stays an AR(1) inside blocks/business_inv.mod and is NOT
  // cherrypicked — the same belief/realized split the policy block already makes for
  // AU_I_GAP, and a documented wedge rather than an oversight.
  [name='AU_RKB_GAP']
  AU_RKB_GAP = au_rkb_i10y*AU_I10Y_GAP + au_rkb_ar_L1*AU_RKB_GAP(-1) + res_AU_RKB_GAP;

end;
