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

@#define pac_params = ["au_beta_discount_g", "au_ecm_pac_g", "au_g_pac_L1"]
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
AU_YER
res_AU_G
res_AU_G_O
;

parameters
au_g_o_drift
au_g_o_ar_L1
au_fisc_tar_const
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

var_model(model_name = esat_g, eqtags = ['AU_G_O']);

pac_model(auxiliary_model_name = esat_g, discount = au_beta_discount_g,
          model_name = pac_g, kind = dd, growth = diff(AU_G_O(-1)));

model;

  [name='AU_G_O']
  diff(AU_G_O) = au_g_o_drift + au_g_o_ar_L1*diff(AU_G_O(-1)) + res_AU_G_O;

  [name='AU_FISC_PAC']
  diff(log(AU_G)) = au_ecm_pac_g*(AU_G_O(-1) - log(AU_G(-1)))
  + au_g_pac_L1*diff(log(AU_G(-1)))
  + pac_expectation(pac_g)
  + res_AU_G;

  [name='AU_FISC_TARGET', rename='AU_G_tmp->AU_G_O']
  AU_G_tmp = au_fisc_tar_const + au_g_share*log(AU_YER(-1)) + res_AU_G_O;

end;
