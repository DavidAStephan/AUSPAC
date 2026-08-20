// --+ options: stochastic,transform_unary_ops,json=compute +--
// Probe 1b: SECOND PAC block (investment), mirroring the Zimic consumption pattern.

@#define init_param_list_i = ["u2_beta_discount_investment", "u2_ecm_pac_investment", "u2_itr_pac_u2_itr_L1"]
@#define init_param_val_i = [0.98, 0.15, 0.5]

eparams_i = struct();
@#for i in 2:length(init_param_list_i)
eparams_i.@{init_param_list_i[i]}=@{init_param_val_i[i]};
@#endfor

var
U2_OITR
U2_ITR
U2_ITR_tmp
U2_H_Q_YER400
;

varexo
U2_YER
res_U2_OITR
res_U2_ITR
res_U2_H_Q_YER
;

parameters
u2_oitr_ecm_u2_oitr_L1
u2_oitr_u2_oitr_L1
u2_investment_tar_const
@#for el in init_param_list_i
@{el}
@#endfor

u2_itr_yer
;

@#for el in 1:length(init_param_list_i)
@{init_param_list_i[el]} = @{init_param_val_i[el]};
@#endfor

u2_itr_yer = 1;

// Auxiliary model for PAC expectation (own trend_component_model; shares the
// common trend U2_H_Q_YER400 with the consumption block by re-declaring it here).
trend_component_model(model_name=tc_investment, eqtags=['U2_OITR','U2_H_Q_YER400'], targets=['U2_H_Q_YER400']);

pac_model(auxiliary_model_name=tc_investment, discount=u2_beta_discount_investment, model_name=pac_investment, growth = U2_H_Q_YER400(-1));

model;

  [name='U2_OITR']
  diff(diff(log(U2_OITR))) =  u2_oitr_ecm_u2_oitr_L1 * (diff(log(U2_OITR(-1))) - U2_H_Q_YER400(-1))
  + u2_oitr_u2_oitr_L1 * diff(diff(log(U2_OITR(-1))))
  + res_U2_OITR;

  [name='U2_H_Q_YER400']
  U2_H_Q_YER400 = U2_H_Q_YER400(-1) + res_U2_H_Q_YER;

  [name='U2_INVESTMENT_PAC']
  diff(log(U2_ITR)) =   u2_ecm_pac_investment*(log(U2_OITR(-1)) - log(U2_ITR(-1)))
  + u2_itr_pac_u2_itr_L1*diff(log(U2_ITR(-1)))
  + pac_expectation(pac_investment)
  + res_U2_ITR;

  [name='U2_OITR_TARGET', rename='U2_ITR_tmp->U2_OITR']
  log(U2_ITR_tmp) =  u2_investment_tar_const
  + u2_itr_yer * log(U2_YER)
  + res_U2_OITR;

end;
