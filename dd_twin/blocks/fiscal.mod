// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin fiscal (register §1.-75) — government consumption, the last block of the
// scoping document's §4 list.
//
// SMALL AND HONEST, which is what §4 asked for ("fiscal: small, calibrated, last
// before beliefs"). Government consumption is a policy instrument, not a behavioural
// block: production drives it from a fiscal rule and a reported trend. The twin
// gives it the standard long-run closure — the government SHARE of output is stable,
// so the O-target is trend output at unit elasticity — and lets `res_AU_G` be the
// eps_g analogue. That is enough to open a THIRD parity exercise, because the pin
// file carries a full set of certified `1pp govt eps_g` legs (yhat_au, ln_C, ln_IB,
// ln_N, pi_au, piQ) that the twin has never been compared against.
//
// WHAT THE DECOMPOSITION IS, and it is checkable rather than assumed. At 2026Q1 the
// demand identity closes as: consumption 51.4%, business investment 20.0%, dwellings
// 5.3%, net exports +0.6%, government consumption 22.9%, and a remainder of −0.16% of
// GDP. That remainder is inventories plus the statistical discrepancy. ⚠ PUBLIC
// INVESTMENT IS NOT SEPARATELY IDENTIFIED — the remainder is far too small to contain
// it, so it already sits inside one of the investment series. Disclosed rather than
// double-counted, and it is why this block ships government CONSUMPTION only.
//
// THE PRECONDITION does not apply in its usual form: production's government block has
// no PAC target whose gap loadings could be read. What it does have is a fiscal rule
// the twin deliberately does not port — the twin has no debt, no deficit and no tax
// block, so a rule reacting to any of them would be reacting to nothing. NAMED DEBT.

@#define pac_params = ["au_ecm_pac_g", "au_g_pac_L1"]
@#define pac_vals   = [0.98, 0.05, 0.20]

eparams_g = struct();
@#for i in 2:length(pac_params)
eparams_g.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_G
AU_G_O
AU_G_tmp
// ---- M5 STEP B+C, TIER B: public GFCF and the non-market supply chain ----
AU_IG
AU_QN_G_TARGET
AU_K_G_G
AU_K_G_L
AU_NMK_TREND
AU_YSTAR_NMK_G
AU_QN_G_L
AU_QN_GC_TARGET
;

varexo
AU_YSTAR_L
res_AU_G
res_AU_G_O
res_AU_IG
res_AU_NMK_TREND
res_AU_YSTAR_NMK_G
;

parameters
au_g_o_drift
au_g_o_ar_L1
au_fisc_tar_const
au_g_g
@#for el in pac_params
@{el}
@#endfor

au_g_share
// ---- M5 STEP B+C, TIER B. All READ from model_object.json by fiscal.m and asserted to
// 1e-12; au_ig_tar_const is the one DECLARED NORMALISATION (a level, like au_fisc_tar_const).
au_g_y au_rho_ig au_b_ig au_delta_k_g au_rho_nt au_kappa_qk_g au_chi_gnmk
au_w_gc au_w_nm_g au_w_gi au_n_gi au_ig_tar_const
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_g_o_drift      = 0.006;
au_g_o_ar_L1      = 0.30;
au_fisc_tar_const = 0.0;

// IMPOSED (coefficient policy): unit elasticity of desired government consumption to
// output — a STABLE GOVERNMENT SHARE in the long run, the standard fiscal closure.
// The EC speed below is estimated and is small, so this restriction binds only over
// long horizons and a spending shock is a genuine impulse rather than a target move.
au_g_share = 1.0;

// P66: production's own drift, READ by fiscal.m from model_object.json (placeholder here).
au_g_g = 0.75;

// M5 STEP B+C placeholders — fiscal.m overwrites every one from the compiled model.
au_g_y = 0.75; au_rho_ig = 0.85; au_b_ig = 0.05; au_delta_k_g = 0.01229;
au_rho_nt = 0.95; au_kappa_qk_g = 0.1079; au_chi_gnmk = 1.0;
au_w_gc = 0.20; au_w_nm_g = 0.577098; au_w_gi = 0.04; au_n_gi = 0.019174845957;
au_ig_tar_const = 0.0;

// P66: the companion is KEPT for the inversion and WALL 1 (nothing reads it as a PAC
// expectation any more — production's govt equation is not a PAC block).
var_model(model_name = esat_g, eqtags = ['AU_G_O']);


model;

  [name='AU_G_O']
  diff(AU_G_O) = au_g_o_drift + au_g_o_ar_L1*diff(AU_G_O(-1)) + res_AU_G_O;

  // ⭑ P66 (R4 §3): PRODUCTION'S OWN GOVERNMENT-CONSUMPTION ECM (au_pac.mod:3098), term for
  // term. NOT a PAC host — production's equation carries no forward expectation and no
  // growth-neutrality correction (the P58/P64 class):
  //   dln_g = g_g + rho_g*(dln_g(-1) - g_g) + b0_g*(ln_QN_gc_target(-1) - ln_G(-1))
  //         + phi_g*yhat_au + eps_g          with phi_g = 0 (RETIRED 2026-08-18, §1.-60)
  // THE MAP, every value READ from model_object.json by fiscal.m (never typed):
  //   rho_g 0.85 -> au_g_pac_L1 on the DEVIATION (dlog G(-1) - g_g/100)   1:1
  //   b0_g  0.05 -> au_ecm_pac_g on the log gap                           1:1
  //   g_g   0.75 -> au_g_g, the explicit drift (%/q, /100 in the fraction host)
  //   phi_g 0    -> NO output-gap leg. Asserted zero in fiscal.m rather than assumed.
  [name='AU_FISC_ECM']
  diff(log(AU_G)) = au_g_g/100
  + au_ecm_pac_g*(AU_G_O(-1) - log(AU_G(-1)))
  + au_g_pac_L1*(diff(log(AU_G(-1))) - au_g_g/100)
  + res_AU_G;

  [name='AU_FISC_TARGET', rename='AU_G_tmp->AU_G_O']
  // ⭑ P66: production's target CUMULATES POTENTIAL growth (ln_QN_gc_target, :3096, at
  // (g_g - g_y) = 0 so it grows exactly with potential), so its LEVEL is potential output up
  // to a constant. The twin's prior target read LAGGED ACTUAL GDP — a share rule that made
  // government spending MOVE WITH the cycle, which is the ledger's C-2 "OPPOSITE SIGN BY
  // CONSTRUCTION" row. Reading AU_YSTAR_L instead is what pays it.
  // ⛔ M5 STEP B+C: reads AU_QN_GC_TARGET (production's ln_QN_gc_target, NON-MARKET
  // potential at chi_gnmk = 1) where it read the AGGREGATE AU_YSTAR_L. See [F8].
  AU_G_tmp = au_fisc_tar_const + au_g_share*AU_QN_GC_TARGET(-1) + res_AU_G_O;

  // ======================================================================
  // M5 STEP B+C, TIER B — PUBLIC GFCF AND THE NON-MARKET SUPPLY CHAIN.
  // GATE 2, ruled by the principal: route 1 (the demand term, in supply.mod) PLUS the
  // cheap supply chain, and NOT the full non-market quasi-industry (ln_QN_nmk /
  // ln_Q_nmk / ln_N_nmk / yhat_nmk_dem, which production's own comment at :2497 marks
  // "NOT IRF-neutral" — they rewrite the GDP and employment identities).
  //
  // ⭑⭑⭑ PRODUCTION ROUTES PUBLIC GFCF THREE WAYS ON TWO AXES (SCOPING_M5_STEP_B.md §4.2):
  //   1 DEMAND, whose output is bought  : dln_ig -> dln_Q_nm_dem   w_gi*m_gi = 0.0275
  //   2 DEMAND, non-market slice        : dln_ig -> ln_QN_g        w_gi*n_gi = 0.00077
  //   3 SUPPLY, the capital it creates  : dln_ig -> dln_k_g -> ln_K_g -> non-market
  //                                       potential                kappa_qk_g = 0.1079
  // Route 1 is in supply.mod. Routes 2 and 3 are here. ⭑ The principal's own reading is
  // production's: as an expenditure FLOW public GFCF is mostly MARKET VA (m_gi = 0.6866 —
  // building a school is a purchase from construction), but as a CAPITAL STOCK it is the
  // driver of NON-MARKET potential. The link is real and it runs through the stock.
  // ⛔ UNITS: FRACTION, as everywhere in the twin. g_* are %/q, hence the visible /100.

  // [F1] the govt-investment target (au_pac.mod:3094) — cumulates potential growth.
  [name='AU_QN_G_TARGET']
  AU_QN_G_TARGET = AU_QN_G_TARGET(-1) + diff(AU_YSTAR_L) + (au_g_g - au_g_y)/100;

  // [F2] ⭑ PUBLIC GFCF BECOMES BEHAVIOURAL (au_pac.mod:3102/:3104). AU_IG was a pure
  // dbase series until this step; production's dln_ig is an ECM to the target above, so
  // porting it faithfully makes the series endogenous. au_ig_tar_const is a DECLARED
  // NORMALISATION carrying the level (the au_fisc_tar_const idiom), not a ported value.
  [name='AU_IG']
  diff(log(AU_IG)) = au_g_g/100 + au_rho_ig*(diff(log(AU_IG(-1))) - au_g_g/100)
                   + au_b_ig*(au_ig_tar_const + AU_QN_G_TARGET(-1) - log(AU_IG(-1)))
                   + res_AU_IG;

  // [F3] public capital accumulator (au_pac.mod:2429), BGP I/K = g+delta loading.
  [name='AU_K_G_G']
  AU_K_G_G = (1 - au_delta_k_g - au_g_y/100)*AU_K_G_G(-1)
           + (au_delta_k_g + au_g_y/100)*(diff(log(AU_IG)) - au_g_g/100);

  // [F4] ...and its level (au_pac.mod:2431), trending I(1) at g_y.
  [name='AU_K_G_L']
  AU_K_G_L = AU_K_G_L(-1) + AU_K_G_G + au_g_y/100;

  // [F5] the care-economy trend (au_pac.mod:2433), AR(1) on its own shock.
  [name='AU_NMK_TREND']
  AU_NMK_TREND = au_rho_nt*AU_NMK_TREND(-1) + res_AU_NMK_TREND;

  // [F6] ⭑⭑⭑ NON-MARKET POTENTIAL GROWTH (au_pac.mod:2427) — ROUTE 3, the object the
  // twin has never had. kappa_qk_g = 0.1079 of it is PUBLIC-CAPITAL growth.
  [name='AU_YSTAR_NMK_G']
  AU_YSTAR_NMK_G = au_g_y/100 + au_kappa_qk_g*AU_K_G_G(-1)
                 + (1 - au_kappa_qk_g)*(diff(AU_YSTAR_L(-1)) - au_g_y/100)
                 + AU_NMK_TREND + res_AU_YSTAR_NMK_G;

  // [F7] cumulated tax-financed government output (au_pac.mod:2435) — ROUTE 2, the
  // non-market slice of the same dollar at n_gi = 0.0192. ⚠ Reporting-only in the twin
  // today: nothing reads it, exactly as production's feeds only the c_hat income base
  // the twin does not carry. Built because the route is real and the equation is cheap;
  // its absence would be the silent kind.
  [name='AU_QN_G_L']
  AU_QN_G_L = AU_QN_G_L(-1) + au_w_gc*au_w_nm_g*(diff(log(AU_G)) - au_g_g/100)
            + au_w_gi*au_n_gi*(diff(log(AU_IG)) - au_g_g/100);

  // [F8] ⛔⛔ THE FIDELITY REPAIR (au_pac.mod:3095). chi_gnmk = 1, so production's
  // government-consumption target cumulates NON-MARKET potential at FULL weight and the
  // (1-chi_gnmk)*dln_y_star leg is multiplied by zero. The twin's target read
  // AU_YSTAR_L — the AGGREGATE potential — and P66's comment said only "potential
  // output": the non-market specificity was lost, UNDISCLOSED. SCOPING_M5_STEP_B.md §4.3
  // measured the stand-in as ~89% right, with the missing 11% being exactly the ln_K_g
  // channel [F3/F4/F6] that this step builds. Both legs written; the zero-weighted one
  // is visible rather than dropped.
  [name='AU_QN_GC_TARGET']
  AU_QN_GC_TARGET = AU_QN_GC_TARGET(-1)
                  + au_chi_gnmk*AU_YSTAR_NMK_G
                  + (1 - au_chi_gnmk)*diff(AU_YSTAR_L)
                  + (au_g_g - au_g_y)/100;

end;
