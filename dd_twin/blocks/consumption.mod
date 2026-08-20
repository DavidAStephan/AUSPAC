// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin consumption block (pilot, register §1.-69 §4 block 0) — canonical
// Zimic/ECB dd form: trend_component_model target + pac_model + PAC host.
// Target elasticity on income IMPOSED at 1 (coefficient policy: impose targets,
// estimate speeds, disclose calibrations); constant estimated by dyn_ols;
// {ECM, ddlag} of the target pair by sur; host {ecm speed, AR} by pac.estimate.nls.

@#define pac_params = ["au_beta_discount_consumption", "au_ecm_pac_consumption", "au_hh_cor_pac_L1"]
@#define pac_vals   = [0.98, 0.20, 0.10]

eparams_c = struct();
@#for i in 2:length(pac_params)
eparams_c.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_HH_OCOR
AU_HH_COR
AU_HH_COR_tmp
AU_H_Q_YER
;

varexo
AU_HH_DIR
res_AU_HH_OCOR
res_AU_HH_COR
res_AU_H_Q_YER
;

parameters
au_hh_ocor_ecm_L1
au_hh_ocor_ddlag_L1
au_consumption_tar_const
@#for el in pac_params
@{el}
@#endfor

au_hh_dir
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_hh_ocor_ecm_L1 = -0.5;
au_hh_ocor_ddlag_L1 = 0.2;
au_consumption_tar_const = 0.0;
au_hh_dir = 1;

// Auxiliary model for the PAC expectation: the target's own dd ECM + the common
// trend-growth state (the shared-trend idiom probe 1b validated).
trend_component_model(model_name=tc_consumption, eqtags=['AU_HH_OCOR','AU_H_Q_YER'], targets=['AU_H_Q_YER']);

pac_model(auxiliary_model_name=tc_consumption, discount=au_beta_discount_consumption, model_name=pac_consumption, growth = AU_H_Q_YER(-1));

model;

  [name='AU_HH_OCOR']
  diff(diff(log(AU_HH_OCOR))) = au_hh_ocor_ecm_L1*(diff(log(AU_HH_OCOR(-1))) - AU_H_Q_YER(-1))
  + au_hh_ocor_ddlag_L1*diff(diff(log(AU_HH_OCOR(-1))))
  + res_AU_HH_OCOR;

  [name='AU_H_Q_YER']
  AU_H_Q_YER = AU_H_Q_YER(-1) + res_AU_H_Q_YER;

  [name='AU_CONSUMPTION_PAC']
  diff(log(AU_HH_COR)) = au_ecm_pac_consumption*(log(AU_HH_OCOR(-1)) - log(AU_HH_COR(-1)))
  + au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))
  + pac_expectation(pac_consumption)
  + res_AU_HH_COR;

  [name='AU_HH_OCOR_TARGET', rename='AU_HH_COR_tmp->AU_HH_OCOR']
  log(AU_HH_COR_tmp) = au_consumption_tar_const
  + au_hh_dir * log(AU_HH_DIR)
  + res_AU_HH_OCOR;

end;
