// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin wages (register §1.-74 Phase B) — the block that closes the wage → unit
// labour cost → price loop, and with it the twin's first genuine nominal circuit.
//
// WHY IT CAME SECOND IN THE ORDER, and it was a measurement not a preference.
// §1.-73 measured the price block missing parity ON SIGN: its target is a markup over
// nominal unit labour cost (the family form), nominal compensation was EXOGENOUS, so
// a tightening lowered output with COE fixed, ULC rose mechanically and desired prices
// rose. That was recorded as a migration-order constraint — wages must accompany or
// precede prices — and this block is the discharge of it.
//
// THE PRECONDITION, applied to a block that is NOT a PAC host in production. There is
// no target to read gap loadings off: production's wage equation is a Phillips curve,
//   pi_w = lambda_w*pi_w(-1) + gamma_w*pi_c - kappa_w*pv_u_gap
//        + (1-lambda_w-gamma_w)*pibar_au + (1-lambda_w)*dln_prod
//        - lambda_rw*rw_gap(-1) - lambda_rw_lvl*ln_rw_level(-1) + ...   (au_pac.mod:2705)
// so the read is of its LOADINGS, and it is decisive in two places (model_facts.py):
//   gamma_w = 0                     <- DEAD. Production has NO direct price-inflation
//                                      indexation leg, so the twin does not port one:
//                                      prices reach wages through the TARGET only.
//   kappa_w = 289.8781 on pv_u_gap  <- LIVE and DOMINANT. ⚠ NO LONGER A DEBT: the
//                                      supply block (§1.-75) supplies AU_U_GAP, so the
//                                      slack leg is WIRED. It is ESTIMATED, not ported:
//                                      production loads a PV of the gap and the twin
//                                      loads the gap itself, which are different
//                                      objects, so 289.8781 is not a number the twin
//                                      may borrow. Expected sign NEGATIVE — slack cuts
//                                      wage growth — and it is the leg that decides
//                                      whether the price sign flips.
//   lambda_rw = 0.03, lambda_rw_lvl = 0.055 on the real-wage gap and level  <- LIVE,
//                                      and these ARE the error correction: production's
//                                      Phillips curve is an ECM toward a real-wage norm
//                                      written in growth form.
// So this is the §1.-73 THIRD OUTCOME again — live-but-unavailable — and the verdict
// is the same: a SIMPLE kind-dd target plus a NAMED DEBT for slack, never a component
// at an invented weight.
//
// ⚠ THE DEBT IS LOAD-BEARING, AND IT CORRECTS §1.-73's ATTRIBUTION. That entry said
// prices cannot be parity-evaluated before WAGES migrate. Building the block shows
// that was too generous to the twin: three separate legs of the wage-price system —
// kappa_w on unemployment, a_pQ_u on the unemployment gap, a_pQ_y on the output gap —
// are all SUPPLY-SIDE objects (NAIRU, potential output), and none of them arrives with
// wages. What the missing slack does mechanically is visible in the twin's own
// arithmetic: employment's estimated output elasticity is 0.67, so a 1% output fall
// takes employment down 0.67% and measured productivity down 0.33% — which RAISES unit
// labour cost exactly when demand is weak. That is a real phenomenon (labour hoarding),
// and production offsets it with slack legs the twin has not got. The corrected
// constraint is therefore: PRICES CANNOT BE PARITY-EVALUATED BEFORE THE SUPPLY BLOCK.
// Measured, not asserted — the price leg is re-run with this block live and reported
// either way in parity/monetary_irf_report.txt.
//
// THE TARGET, and the one theory restriction imposed. The desired nominal wage is the
// price level plus labour productivity — the real product wage equals productivity in
// the long run, which is the family's wage norm and production's own `ln_rw_level`
// anchor. Unit elasticity is IMPOSED on both; the constant (the level of the real wage
// norm) is ESTIMATED. Written as ONE log of a product/ratio, never as a sum of logs,
// for the §1.-73 preprocessor reason.
//
// ⚠ NOMINAL INDETERMINACY, disclosed and expected. With wages homogeneous in prices
// and prices homogeneous in wages, the nominal LEVEL has a unit root. ⚠ THE REASON GIVEN
// HERE IS STALE AND THE CONCLUSION IS NOT: it read "nothing in the twin anchors it,
// because the policy block is a reduced-form AR rather than a Taylor rule and there is no
// inflation target" [superseded] — both halves false since §1.-79, which migrated
// production's own anchor law (AU_PIBAR) and its Taylor rule. The unit root itself is
// UNCHANGED and is register debt D3, still unpaid: an anchor law that is itself a random
// walk in levels does not pin the level. Corrected at §1.-99's follow-up; found by
// Check T CLASS C. The REAL dimension is still pinned — the real
// wage gap follows an AR(1) with root 1 - (ec_wage + ec_price) — so the loop is stable
// where it needs to be and indeterminate where the twin has no anchor. Inflation
// responses over a finite horizon remain meaningful, which is what the parity legs
// compare; the price LEVEL does not return, and no wall should ever be written as if
// it did.

@#define pac_params = ["au_beta_discount_w", "au_ecm_pac_w", "au_w_pac_L1", "au_w_prod_sr", "au_w_slack"]
@#define pac_vals   = [0.98, 0.15, 0.20, 0.20, -0.002]

eparams_w = struct();
@#for i in 2:length(pac_params)
eparams_w.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_W
AU_W_O
AU_W_tmp
;

varexo
AU_PQ
AU_N
AU_YER
AU_U_GAP
AU_PROD_TR
res_AU_W
res_AU_W_O
;

parameters
au_w_o_drift
au_w_o_ar_L1
au_wage_tar_const
@#for el in pac_params
@{el}
@#endfor

au_w_hom
au_w_prod_tr
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_w_o_drift      = 0.008;
au_w_o_ar_L1      = 0.30;
au_wage_tar_const = 0.0;

// IMPOSED (coefficient policy: impose theory targets). Long-run homogeneity of the
// nominal wage in the price level AND in labour productivity — the real product wage
// equals productivity.
au_w_hom     = 1.0;
// ⚠⚠ WHICH PRODUCTIVITY, AND IT IS THE SECOND FINDING OF THE §1.-75 CLASS. Until
// §1.-76 this target used ACTUAL productivity, log(P*Y/N). That was inconsistent with
// the price target, which §1.-75 moved to TREND unit labour cost, log(W) - AU_PROD_TR:
// the wage target pinned log W - log P = log(Y/N) while the price target pinned
// log W - log P = AU_PROD_TR, so the two error corrections agreed only while trend and
// actual productivity happened to coincide. They DID coincide while AU_PROD_TR was a
// moving average OF actual productivity — which is why nothing caught it — and they
// stopped the moment potential output became a production function. The symptom was
// tot_parking's WALL T6 firing at 7.4e-03 against a 5e-03 wall on a permanent ToT
// shock, and the cause is real: a permanent commodity boom raises mining investment,
// hence capital, hence potential output and trend productivity, while ACTUAL
// productivity does not follow because the twin's output is demand-determined and its
// employment target's output elasticity is 0.666, not 1.
// THE FIX IS A PORT, NOT A TUNING: production's wage equation indexes to
// dln_prod = dln_lambdaN (au_pac.mod), the LABOUR-AUGMENTING TREND, not to measured
// productivity — and actual productivity growth still reaches the twin's wage through
// the SHORT-RUN host leg au_w_prod_sr*diff(log(AU_YER/AU_N)), which is exactly where
// production puts it. Trend in the target, actual in the short-run leg, in BOTH the
// wage and the price block. The two ECs now pin the same object by construction.
au_w_prod_tr = 1.0;

// The companion: the O-target's growth, alone. The price level and productivity are
// the target's own drivers, so declaring them members too would be the §1.-72
// singular-`sur` trap.
var_model(model_name = esat_w, eqtags = ['AU_W_O']);

pac_model(auxiliary_model_name = esat_w, discount = au_beta_discount_w,
          model_name = pac_w, kind = dd, growth = diff(AU_W_O(-1)));

model;

  // Perceived law of the trending wage norm: AR(1) in growth.
  [name='AU_W_O']
  diff(AU_W_O) = au_w_o_drift + au_w_o_ar_L1*diff(AU_W_O(-1)) + res_AU_W_O;

  // The PAC host. NO contemporaneous price-inflation leg, and that is the precondition
  // being obeyed rather than an omission: production's gamma_w = 0. The short-run
  // productivity leg IS production's (1-lambda_w)*dln_prod and is estimated.
  [name='AU_WAGE_PAC']
  diff(log(AU_W)) = au_ecm_pac_w*(AU_W_O(-1) - log(AU_W(-1)))
  + au_w_pac_L1*diff(log(AU_W(-1)))
  + pac_expectation(pac_w)
  + au_w_prod_sr*diff(log(AU_YER/AU_N))
  + au_w_slack*AU_U_GAP(-1)
  + res_AU_W;

  // The O-target's structural equation: the wage norm is the price level times TREND
  // labour productivity, both at imposed unit elasticity. AU_PROD_TR is already a log,
  // so this carries ONE unary op (§1.-73) even though it names two drivers.
  [name='AU_WAGE_TARGET', rename='AU_W_tmp->AU_W_O']
  AU_W_tmp = au_wage_tar_const + au_w_hom*log(AU_PQ(-1)) + au_w_prod_tr*AU_PROD_TR(-1) + res_AU_W_O;

end;
