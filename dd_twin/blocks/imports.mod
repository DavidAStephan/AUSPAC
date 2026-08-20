// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin imports (register §1.-74 Phase C).
//
// THE PER-BLOCK PRECONDITION (§1.-72/§1.-73). Production's non-energy import target is
//   ln_m_ne_eq = beta_m_ne*ln_d_iad_ne + gamma_m_pne*((p_M_ne_level - pQ_level_nm)/100)
//              + chi_m_cyc*(yhat_nm_dem(-1)/w_qn_nm)                  (au_pac.mod:3007)
// with beta_m_ne = 1, gamma_m_pne = -0.8615 LIVE, chi_m_cyc = 0.5 LIVE.
// Two live stationary loadings, and they split the two ways the ruling recognises:
//   * the RELATIVE IMPORT PRICE is constructible — a depreciation raises it — so it is
//     declared as the kind-ll component at production's own weight;
//   * the OUTPUT GAP (chi_m_cyc = 0.5, and it is large) is NOT constructible: it is
//     `yhat_nm_dem`, observed output less potential, and the twin has no supply block.
//     Third outcome again — LIVE-BUT-UNAVAILABLE, so a NAMED DEBT, not a component at
//     an invented weight. It is the single largest disclosed absence in this block:
//     imports are the most cyclical component of Australian demand, and half a unit of
//     output-gap elasticity is exactly the cyclicality the twin cannot yet carry.
//
// THE SCALE DRIVER, and the honest simplification. Production's is `ln_d_iad_ne`, an
// I-O-weighted absorption index: every final-demand component enters at its own
// import content, with separate energy and non-energy twins, a two-basis export leg
// and a mining-capex slot (au_pac.mod:2990). The twin has no I-O table on the bridge,
// so its scale driver is DOMESTIC ABSORPTION at an ESTIMATED elasticity — the one
// place in this block where a target coefficient is fitted rather than imposed, and
// for the usual reason: the theory object (import content) is unidentified without the
// I-O data. Production imposes beta_m_ne = 1 on an index that is ALREADY
// import-content-weighted; the twin's absorption is not, so imposing 1 on it would be
// imposing a different restriction under the same number. Disclosed rather than
// borrowed.

@#define pac_params = ["au_beta_discount_m", "au_ecm_pac_m", "au_m_pac_L1"]
@#define pac_vals   = [0.98, 0.10, 0.10]

eparams_m2 = struct();
@#for i in 2:length(pac_params)
eparams_m2.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_M
AU_M_O
AU_M_tmp
AU_M_TARGET
AU_S_GAP
AU_Y_GAP
;

varexo
AU_ABS
res_AU_M
res_AU_M_O
res_AU_S_GAP
res_AU_Y_GAP
;

parameters
au_m_o_drift
au_m_o_ar_L1
au_s_gap_ar_L1
au_imp_tar_const
@#for el in pac_params
@{el}
@#endfor

au_m_abs
gamma_m_w
chi_m_cyc_w
au_ygap_ar_L1
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_m_o_drift     = 0.008;
au_m_o_ar_L1     = 0.30;
au_s_gap_ar_L1   = 0.90;
au_imp_tar_const = 0.0;
au_m_abs         = 1.20;

// IMPOSED (disclosed): the relative-import-price weight, at production's own
// gamma_m_pne with the percent -> fraction bridge in one place. SIGN: AU_S_GAP is
// NEGATIVE for an appreciation and an appreciation makes imports CHEAPER, so with
// production's gamma_m_pne = -0.8615 the twin's weight is -(-0.8615)/100 < 0 on
// s_gap — i.e. a depreciation (s_gap > 0) LOWERS desired imports. Production's sign,
// re-expressed in the twin's variable.
gamma_m_w = -0.008615;
au_ygap_ar_L1 = 0.85;

// ⚠ THE §1.-74 DEBT IS DISCHARGED. That entry recorded chi_m_cyc = 0.5 as the single
// largest disclosed absence in this block — imports are the most cyclical part of
// Australian demand and half a unit of output-gap elasticity is exactly the
// cyclicality the twin could not carry. The supply block (§1.-75) constructs the gap,
// so the loading is wired at production's own value with the one visible bridge:
// production loads chi_m_cyc*(yhat_nm_dem/w_qn_nm), so 0.5/0.583. Both sides are
// FRACTION class, so there is no /100 here and there should not be one.
chi_m_cyc_w = 0.857633;

var_model(model_name = esat_m, eqtags = ['AU_M_O', 'AU_S_GAP', 'AU_Y_GAP']);

pac_model(auxiliary_model_name = esat_m, discount = au_beta_discount_m, model_name = pac_m);

pac_target_info(pac_m);
  target AU_M_TARGET;
  auxname_target_nonstationary AU_M_TARGET_ns;

  component AU_M_O;
    auxname pe_m_o;
    kind dd;
    growth diff(AU_M_O(-1));

  component AU_S_GAP;
    auxname pe_m_s;
    kind ll;

  component AU_Y_GAP;
    auxname pe_m_ygap;
    kind ll;

end;

model;

  [name='AU_M_O']
  diff(AU_M_O) = au_m_o_drift + au_m_o_ar_L1*diff(AU_M_O(-1)) + res_AU_M_O;

  [name='AU_S_GAP']
  AU_S_GAP = au_s_gap_ar_L1*AU_S_GAP(-1) + res_AU_S_GAP;

  [name='AU_Y_GAP']
  AU_Y_GAP = au_ygap_ar_L1*AU_Y_GAP(-1) + res_AU_Y_GAP;

  [name='AU_M_TARGET']
  AU_M_TARGET = AU_M_O + gamma_m_w*AU_S_GAP + chi_m_cyc_w*AU_Y_GAP;

  [name='AU_IMP_PAC']
  diff(log(AU_M)) = au_ecm_pac_m*(AU_M_TARGET(-1) - log(AU_M(-1)))
  + au_m_pac_L1*diff(log(AU_M(-1)))
  + pac_expectation(pac_m)
  + res_AU_M;

  [name='AU_IMP_TARGET', rename='AU_M_tmp->AU_M_O']
  AU_M_tmp = au_imp_tar_const + au_m_abs*log(AU_ABS(-1)) + res_AU_M_O;

end;
