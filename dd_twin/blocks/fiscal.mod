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
;

varexo
AU_YSTAR_L
res_AU_G
res_AU_G_O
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
  AU_G_tmp = au_fisc_tar_const + au_g_share*AU_YSTAR_L(-1) + res_AU_G_O;

end;
