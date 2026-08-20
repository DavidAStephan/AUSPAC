// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin employment (register §1.-73 Step 4, third block) — production's n_nm.
//
// THE PER-BLOCK PRECONDITION (§1.-72 ruling), and this block is the case that shows
// the ruling has THREE outcomes rather than two. Read off the COMPILED model,
//   n_hat = rho_n_aux*n_hat(-1) + (yhat_nm_dem(-1)/w_qn_nm)*a_n_y
//         + i_gap(-1)*a_n_i + pi_au_gap(-1)*a_n_pi + u_gap(-1)*a_n_u
//         + dln_pop_bar(-1)*a_n_pop + (ln_rw_level(-1)/100)*a_n_rw + eps_var_n
// with (model_facts.py, 2026-08-20)
//   a_n_i = 0    a_n_pi = 0    a_n_u = 0                <- DEAD, as in mining
//   a_n_y = 0.257 (= 1 - rho_n_aux exactly)             <- LIVE, on a stationary GAP
//   a_n_rw = -0.0159 on ln_rw_level/100  => 1.6e-4      <- live but immaterial
//   a_n_pop = 1 on dln_pop_bar                          <- live, a trend growth rate
//
// So the reading is neither mining's (all dead -> simple target) nor consumption's
// (live and constructible -> composite). The one material stationary loading is on
// yhat_nm_dem, the market DEMAND-side output gap (au_pac.mod:3155) — an object the
// twin CANNOT CONSTRUCT, because it is observed GDP minus potential and the twin has
// no supply block. The verdict is therefore:
//
//   SIMPLE kind-dd target, and the gap is a DISCLOSED MIGRATION DEBT, not a
//   component. Declaring a kind-ll component over a gap the twin cannot construct
//   would mean either inventing a filtered potential-output object or wiring a
//   channel at a made-up weight; the first is exactly the fabrication the twin
//   defers to the supply block and the second is the Check-J failure mode. The
//   third outcome of the precondition is LIVE-BUT-UNAVAILABLE, and its correct
//   handling is a simple target plus a named debt.
//
// Note where that gap content actually goes in the twin, because it does not vanish:
// the O-target is built on OBSERVED GDP, which is trend plus cycle, so the cyclical
// content production routes through yhat_nm_dem rides inside the dd component here.
// That is the same disclosure the business-investment block makes (actual for
// potential) seen from the other side, and it is why the debt is a DEBT — the two
// pieces separate when potential output arrives, not before.
//
// THE SCALE ELASTICITY IS ESTIMATED, NOT IMPOSED, and that is a deliberate departure
// from every other twin block. Production's employment target is homogeneous in the
// output GAP; its trend employment comes from the supply block, so the level
// elasticity of employment to output never has to be written down. The twin has no
// productivity trend to impose unit homogeneity against — log N = log Y - log(Y/N)
// and Y/N trends — so imposing 1 would make employment grow at GDP's rate. The
// cointegrating elasticity is therefore ESTIMATED by dyn_ols on the target equation
// and DISCLOSED here as standing in for the missing productivity trend. Coefficient
// policy allows exactly this: calibrate/estimate where the theory object is
// unidentified, and say so.
//
// NOT PORTED, disclosed: the real-wage leg (a_n_rw = -0.0159 on ln_rw_level/100, an
// effective 1.6e-4 — immaterial, and the twin's real wage is entangled with
// employment itself) and the population leg (a_n_pop = 1 on dln_pop_bar — the bridge
// carries no population trend).
//
// KIND. The companion member is the O-target's GROWTH, so dd is the taxonomy-
// consistent cell (hVectors.m:60-64) AND the value Dynare would infer. It is
// declared anyway: §1.-46 rules that the kind must never be left to inference, and
// the fact that inference happens to agree here is not a reason to rely on it.

@#define pac_params = ["au_beta_discount_n", "au_ecm_pac_n", "au_n_pac_L1", "au_n_dy"]
@#define pac_vals   = [0.98, 0.20, 0.10, 0.20]

eparams_n = struct();
@#for i in 2:length(pac_params)
eparams_n.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_N
AU_N_O
AU_N_tmp
;

varexo
AU_YER
res_AU_N
res_AU_N_O
;

parameters
au_n_o_drift
au_n_o_ar_L1
au_emp_tar_const
@#for el in pac_params
@{el}
@#endfor

au_emp_scale
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_n_o_drift     = 0.002;
au_n_o_ar_L1     = 0.30;
au_emp_tar_const = 0.0;
au_emp_scale     = 0.60;

// The companion: the O-target's growth, and NOTHING ELSE. Log GDP is deliberately
// NOT a second member, even though the agents' forecast of desired employment is a
// forecast of output: the O-target is an EXACT AFFINE MAP of log GDP, so declaring
// both makes the cross-equation residual covariance singular and `sur` dies on chol
// (sur.m:161) — the trap the mining block measured and §1.-72 ruled on. Declare one,
// not both.
var_model(model_name = esat_n, eqtags = ['AU_N_O']);

// SIMPLE target, kind DECLARED (§1.-46). growth = the companion's growth member, so
// the growth-neutrality term is the one the dd form prescribes.
pac_model(auxiliary_model_name = esat_n, discount = au_beta_discount_n,
          model_name = pac_n, kind = dd, growth = diff(AU_N_O(-1)));

model;

  // Perceived law of the trending desired-employment scale: AR(1) in growth.
  [name='AU_N_O']
  diff(AU_N_O) = au_n_o_drift + au_n_o_ar_L1*diff(AU_N_O(-1)) + res_AU_N_O;

  // The PAC host. The b5_n-analogue contemporaneous demand leg is kept and
  // ESTIMATED; production loads b5_n = -0.0231 on the output GAP, the twin loads
  // GDP GROWTH — a different object, disclosed. Production's b2_n/b3_n/b4_n further
  // AR lags are not ported (b4_n is itself zero).
  [name='AU_EMP_PAC']
  diff(log(AU_N)) = au_ecm_pac_n*(AU_N_O(-1) - log(AU_N(-1)))
  + au_n_pac_L1*diff(log(AU_N(-1)))
  + pac_expectation(pac_n)
  + au_n_dy*diff(log(AU_YER))
  + res_AU_N;

  // The O-target's structural equation: desired employment is a labour-demand
  // accelerator on observed output, elasticity ESTIMATED (see the header). Read at a
  // lag so the block stays recursive against the demand identity.
  [name='AU_EMP_TARGET', rename='AU_N_tmp->AU_N_O']
  AU_N_tmp = au_emp_tar_const + au_emp_scale*log(AU_YER(-1)) + res_AU_N_O;

end;
