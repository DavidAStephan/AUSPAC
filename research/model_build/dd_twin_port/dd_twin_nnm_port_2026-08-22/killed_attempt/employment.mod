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
AU_N_TARGET
AU_Y_GAP
AU_DPOP
;

varexo
AU_NSTAR_L
AU_YER
res_AU_N
res_AU_N_O
res_AU_Y_GAP
res_n_dpop
;

parameters
au_n_o_drift
au_n_o_ar_L1
au_emp_tar_const
@#for el in pac_params
@{el}
@#endfor

au_emp_scale
a_n_y_w
au_ygap_ar_L1
au_n_dpop_ar_L1
a_n_pop_w
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_n_o_drift     = 0.002;
au_n_o_ar_L1     = 0.30;
au_emp_tar_const = 0.0;
au_emp_scale     = 1.0;   // starting value only; dyn_ols estimates it (see below)
au_ygap_ar_L1    = 0.85;
au_n_dpop_ar_L1  = 0.85;

// IMPOSED, and it is production's OWN number with NO unit bridge: a_n_y = 0.257 loads
// yhat_nm_dem, a FRACTION-class output gap, and AU_Y_GAP is fraction class too
// (build_dbase.m). The one loading in the whole twin that ports verbatim.
a_n_y_w = 0.257;

// ⚠⚠ THE POPULATION-GROWTH WEIGHT (§1.-98 follow-up), and it too carries NO unit bridge —
// which is a claim worth stating rather than assuming, because this block now sits between
// two that do. Production's n_hat targets ln_n_level, a LOG employment gap (FRACTION class);
// the twin's AU_N_TARGET is a LOG LEVEL and its host error-corrects AU_N_TARGET(-1) -
// log(AU_N(-1)), also log class; and dln_pop_bar and diff(AU_POP_L) are both quarterly log
// GROWTH RATES. So the weight is production's a_n_pop verbatim, = 1, with no /100 and no
// x0.01 — the a_ih_hd shape (§1.-96), and the opposite of a_pQ_u_w, which needs TWO bridges
// (§1.-98). Derived in employment.m from model_object.json, never typed.
a_n_pop_w = 1.0;            // placeholder; = a_n_pop, derived in employment.m

// The companion: the O-target's growth, and NOTHING ELSE. Log GDP is deliberately
// NOT a second member, even though the agents' forecast of desired employment is a
// forecast of output: the O-target is an EXACT AFFINE MAP of log GDP, so declaring
// both makes the cross-equation residual covariance singular and `sur` dies on chol
// (sur.m:161) — the trap the mining block measured and §1.-72 ruled on. Declare one,
// not both.
var_model(model_name = esat_n, eqtags = ['AU_N_O', 'AU_Y_GAP', 'AU_DPOP']);

// SIMPLE target, kind DECLARED (§1.-46). growth = the companion's growth member, so
// the growth-neutrality term is the one the dd form prescribes.
pac_model(auxiliary_model_name = esat_n, discount = au_beta_discount_n, model_name = pac_n);

// ⚠ THE §1.-73 DEBT IS DISCHARGED. That entry ruled this block a SIMPLE target because
// its one material loading — a_n_y = 0.257 on yhat_nm_dem — sat on an output gap the
// twin could not construct, and recorded it as LIVE-BUT-UNAVAILABLE. The supply block
// (§1.-75) constructs it, so the block becomes DESIGN II and the loading is imposed at
// production's own value. This is what "named debt" was for: a debt that can be paid.
pac_target_info(pac_n);
  target AU_N_TARGET;
  auxname_target_nonstationary AU_N_TARGET_ns;

  component AU_N_O;
    auxname pe_n_o;
    kind dd;
    growth diff(AU_N_O(-1));

  component AU_Y_GAP;
    auxname pe_n_ygap;
    kind ll;

  component AU_DPOP;
    auxname pe_n_dpop;
    kind ll;

end;

model;

  // Perceived law of the trending desired-employment scale: AR(1) in growth.
  [name='AU_N_O']
  diff(AU_N_O) = au_n_o_drift + au_n_o_ar_L1*diff(AU_N_O(-1)) + res_AU_N_O;

  // The agents' PERCEIVED output-gap law. NOT cherrypicked — the realized gap is the
  // supply block's identity, and the belief/realized wedge is structural (§1.-72).
  [name='AU_Y_GAP']
  AU_Y_GAP = au_ygap_ar_L1*AU_Y_GAP(-1) + res_AU_Y_GAP;

  // The agents' PERCEIVED population-growth law (§1.-98 follow-up). NOT cherrypicked — the
  // realized law is supply.mod's IDENTITY AU_DPOP = diff(AU_POP_L). ⚠ A kind-ll component
  // must be STATIONARY, and population growth is persistent, so this estimate is a
  // PRE-REGISTERED KILL CLAUSE and not merely a reported number: at or above 0.99 the port
  // reverts (research/model_build/dd_twin_port/dd_twin_nnm_port_2026-08-22/DECISION_RULE.md §5). It is NOT damped to
  // fit the slot — damping an estimated persistence to make a component admissible would be
  // imposing a stylised fact against a significant estimate.
  [name='AU_DPOP']
  AU_DPOP = au_n_dpop_ar_L1*AU_DPOP(-1) + res_n_dpop;

  [name='AU_N_TARGET']
  AU_N_TARGET = AU_N_O + a_n_y_w*AU_Y_GAP + a_n_pop_w*AU_DPOP;

  // The PAC host. The b5_n-analogue contemporaneous demand leg is kept and
  // ESTIMATED; production loads b5_n = -0.0231 on the output GAP, the twin loads
  // GDP GROWTH — a different object, disclosed. Production's b2_n/b3_n/b4_n further
  // AR lags are not ported (b4_n is itself zero).
  [name='AU_EMP_PAC']
  diff(log(AU_N)) = au_ecm_pac_n*(AU_N_TARGET(-1) - log(AU_N(-1)))
  + au_n_pac_L1*diff(log(AU_N(-1)))
  + pac_expectation(pac_n)
  + au_n_dy*diff(log(AU_YER))
  + res_AU_N;

  // The O-target's structural equation: desired employment scales with TREND EMPLOYMENT,
  // read at a lag so the block stays recursive against the demand identity. The
  // elasticity stays ESTIMATED — see below, and see the block report for why that is a
  // STRONGER result than imposing it.
  //
  // §1.-77, AND IT RETIRES A NAMED DEBT AND AN ESTIMATE TOGETHER. §1.-73 shipped this as
  // an accelerator on OBSERVED output with the elasticity ESTIMATED (0.6661) — "the ONLY
  // twin target elasticity that is estimated", disclosed there with its reason:
  // "production never writes a level elasticity of employment to output down (its target
  // is homogeneous in the output GAP, trend employment comes from the supply block), and
  // the twin has no productivity trend to impose unit homogeneity against — imposing 1
  // would make employment grow at GDP's rate". THAT REASON IS NOW VOID. The twin has a
  // supply block, and production's own decomposition is
  //     ln_N = ln_N_star + ln_n_level      (au_pac.mod:2607)
  // with ln_N_star carrying population x participation x (1 - u*), i.e. TREND EMPLOYMENT,
  // and the PAC block error-correcting only the GAP n_hat on top of it. The twin's host
  // is on the LEVEL log(AU_N), so its O-target must carry that trend — AU_NSTAR_L — and
  // the gap content stays where Design II already puts it, in a_n_y_w*AU_Y_GAP.
  // Against AU_NSTAR_L a unit elasticity means employment grows at TREND EMPLOYMENT's
  // rate, which is the restriction production imposes BY CONSTRUCTION; against observed
  // GDP it would have meant growing at GDP's rate, which is what §1.-73 correctly
  // refused. ⚠ THE ELASTICITY IS LEFT FREE AND IT COMES OUT AT ~1 ON ITS OWN — that is
  // the result, and imposing it would have destroyed the evidence. "Never impose a
  // stylised fact against a significant estimate" cuts both ways: here the estimate
  // AGREES with the restriction, and saying so is worth more than asserting it.
  // Actual output still reaches employment through the SHORT-RUN host leg au_n_dy —
  // trend in the target, actual in the short-run leg, the §1.-76 rule.
  [name='AU_EMP_TARGET', rename='AU_N_tmp->AU_N_O']
  AU_N_tmp = au_emp_tar_const + au_emp_scale*AU_NSTAR_L(-1) + res_AU_N_O;

end;
