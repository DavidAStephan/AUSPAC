// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin supply / slack (register §1.-75) — the block §1.-74 identified as the
// binding constraint, and the one thing standing between the twin and a correctly
// signed price response.
//
// WHY IT EXISTS. §1.-73 recorded that prices could not be parity-evaluated before
// wages migrated; §1.-74 built wages, HALVED the perverse inflation response and
// corrected the attribution — three legs of the wage-price system (`kappa_w` on
// unemployment in the wage equation, `a_pQ_u` and `a_pQ_y` in the price target) are
// all SUPPLY-SIDE objects, and none of them arrives with wages. Every one of the
// twin's "live-but-unavailable" debts named the same missing object: a GAP. Four
// blocks carry one — employment (`a_n_y` = 0.257 on the output gap), imports
// (`chi_m_cyc` = 0.5), wages (`kappa_w`), prices (`a_pQ_u`, `a_pQ_y`). This block
// supplies it, and those debts close in the same round.
//
// THIS IS NOT A STRUCTURAL SUPPLY BLOCK AND MUST NOT BE READ AS ONE. Production has a
// production function, a capital stock, a NAIRU with hysteresis and a participation
// block. The twin has an OKUN RELATION over two PILOT-ONLY constructions built in
// build_dbase.m from the trailing-mean idiom AU_H_Q_YER already uses:
//   * `AU_UBAR`     — a trailing 40-quarter mean of the unemployment rate, standing in
//                     for the NAIRU;
//   * `AU_YSTAR_L`  — potential employment (labour force x (1 - u_bar)) times a trend
//                     productivity path built by CUMULATING trailing-mean productivity
//                     growth, re-centred so the resulting gap is mean-zero.
// Both are filters. They are exactly the kind of fabricated object §1.-73 refused to
// invent when it ruled the employment gap a NAMED DEBT rather than a component — and
// the difference now is that they are declared as filters, in one place, with the
// re-centring visible, rather than smuggled in as a weight inside somebody's target.
// When a real supply block migrates, these two series are what it replaces.
//
// THE OKUN RELATION IS ESTIMATED, NOT PORTED. Production has no single Okun
// coefficient to borrow — its unemployment comes out of a labour-supply block — and
// §1.-61 measured the model's implied Okun ratio at 0.66 against a conventional 0.5.
// So the coefficient is a SPEED and is estimated, with production's implied ratio
// printed beside it as a comparator.
//
// UNITS, and they matter more here than anywhere else in the twin. Production's
// `u_gap` is FRACTION class (0.01 = 1pp); this block's `AU_U_GAP` is PERCENT class
// (pp), the same class as `AU_I_GAP` and the other twin gaps. `AU_Y_GAP` is FRACTION
// class, matching production's `yhat_nm_dem` exactly, so loadings on it port with NO
// bridge. Every consumer of these two states carries its own visible conversion.

var
AU_U_GAP
AU_U
;

varexo
AU_Y_GAP
AU_UBAR
res_AU_U_GAP
;

parameters
au_u_rho
au_okun
;

au_u_rho = 0.80;
au_okun  = 0.50;

model;

  // OKUN: the unemployment gap is persistent and closes when output runs above
  // potential. Sign: a POSITIVE output gap LOWERS the unemployment gap, so au_okun is
  // expected positive and the estimate is reported rather than imposed.
  // Units: AU_Y_GAP is a fraction and AU_U_GAP is in pp, so au_okun is "pp of
  // unemployment per unit of log output gap" — a coefficient of 0.5 means 1% of output
  // gap moves unemployment half a percentage point. The bridge is inside the
  // coefficient by construction and is stated here rather than written as /100.
  [name='AU_U_GAP']
  AU_U_GAP = au_u_rho*AU_U_GAP(-1) - au_okun*AU_Y_GAP + res_AU_U_GAP;

  // The unemployment RATE, reconstituted. Carried because it is what production's
  // certified battery reports (`u_gap`, `u_meas_rep`), so the parity harness can
  // compare an unemployment response instead of recording a registry gap for
  // employment — which is what §1.-73 had to do.
  [name='AU_U']
  AU_U = AU_UBAR + AU_U_GAP;

end;
