// --+ options: stochastic,transform_unary_ops,json=compute +--
// Probe 2 leg C: AU consumption block in the canonical Zimic/ECB dd form,
// estimated on the AUSPAC manual panel via the dseries bridge.
// Target driver: real labour income (au_coe / au_cpi). Target elasticity IMPOSED
// at 1 (AUSPAC coefficient policy: impose targets, estimate speeds).

@#define pac_params = ["beta_disc_c_au", "ecm_pac_c_au", "ar_pac_c_au"]
@#define pac_vals   = [0.98, 0.20, 0.10]

eparams_au = struct();
@#for i in 2:length(pac_params)
eparams_au.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_OCOR
AU_COR
AU_COR_tmp
AU_TRG
;

varexo
AU_DIR
res_AU_OCOR
res_AU_COR
res_AU_TRG
;

parameters
ecm_o_c_au
ar_o_c_au
tar_const_c_au
@#for el in pac_params
@{el}
@#endfor

dir_elast_c_au
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

ecm_o_c_au = -0.5;
ar_o_c_au  = 0.2;
tar_const_c_au = 0.0;
dir_elast_c_au = 1;

trend_component_model(model_name=tc_c_au, eqtags=['AU_OCOR','AU_TRG'], targets=['AU_TRG']);

pac_model(auxiliary_model_name=tc_c_au, discount=beta_disc_c_au, model_name=pac_c_au, growth = AU_TRG(-1));

model;

  [name='AU_OCOR']
  diff(diff(log(AU_OCOR))) = ecm_o_c_au*(diff(log(AU_OCOR(-1))) - AU_TRG(-1))
  + ar_o_c_au*diff(diff(log(AU_OCOR(-1))))
  + res_AU_OCOR;

  [name='AU_TRG']
  AU_TRG = AU_TRG(-1) + res_AU_TRG;

  [name='AU_CONSUMPTION_PAC']
  diff(log(AU_COR)) = ecm_pac_c_au*(log(AU_OCOR(-1)) - log(AU_COR(-1)))
  + ar_pac_c_au*diff(log(AU_COR(-1)))
  + pac_expectation(pac_c_au)
  + res_AU_COR;

  [name='AU_OCOR_TARGET', rename='AU_COR_tmp->AU_OCOR']
  log(AU_COR_tmp) = tar_const_c_au
  + dir_elast_c_au * log(AU_DIR)
  + res_AU_OCOR;

end;
