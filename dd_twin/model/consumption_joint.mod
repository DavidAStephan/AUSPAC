// --+ options: stochastic,json=compute +--

var
	AU_HH_COR
	AU_HH_OCOR
	AU_YER
	pac_expectation_pac_consumption
;

parameters
	au_consumption_tar_const
	au_ecm_pac_consumption
	au_hh_cor_pac_L1
	au_hh_dir
	h_pac_consumption_var_AUX_DIFF_58_lag_1
	h_pac_consumption_var_AUX_DIFF_58_lag_2
	h_pac_consumption_var_AU_H_Q_YER_lag_1
	h_pac_consumption_var_AU_H_Q_YER_lag_2
	pac_consumption_pac_growth_neutrality_correction
;

au_consumption_tar_const = 5.021952129399079;
au_ecm_pac_consumption = 0.1312775385058385;
au_hh_cor_pac_L1 = -0.08606672085992911;
au_hh_dir = 1;
h_pac_consumption_var_AUX_DIFF_58_lag_1 = 0.01226264688970079;
h_pac_consumption_var_AUX_DIFF_58_lag_2 = 0.001539873401383378;
h_pac_consumption_var_AU_H_Q_YER_lag_1 = 0.9315864935687569;
h_pac_consumption_var_AU_H_Q_YER_lag_2 = 0;
pac_consumption_pac_growth_neutrality_correction = 0.1406777070000884;


varexo
	AU_HH_DIR
	AU_H_Q_YER
	AU_REST_DEM
	res_AU_HH_COR
	res_AU_HH_OCOR
	res_AU_YER
;

@#ifdef InvertModel
    @#if InvertModel
        @#include "model-inversion-setup.inc"
    @#endif
@#endif

model;

	[blockname='',name='pac_expectation_pac_consumption']
	pac_expectation_pac_consumption =  h_pac_consumption_var_AUX_DIFF_58_lag_1*diff(log(AU_HH_OCOR(-1))) + h_pac_consumption_var_AU_H_Q_YER_lag_1*AU_H_Q_YER(-1) + h_pac_consumption_var_AUX_DIFF_58_lag_2*diff(log(AU_HH_OCOR(-2))) + h_pac_consumption_var_AU_H_Q_YER_lag_2*AU_H_Q_YER(-2);

	[blockname='',name='AU_HH_COR']
	diff(log(AU_HH_COR)) =  au_ecm_pac_consumption*(log(AU_HH_OCOR(-1))-log(AU_HH_COR(-1)))+au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))+pac_expectation_pac_consumption+pac_consumption_pac_growth_neutrality_correction*AU_H_Q_YER(-1)+res_AU_HH_COR;

	[blockname='',name='AU_HH_OCOR', rename='AU_HH_COR_tmp->AU_HH_OCOR']
	log(AU_HH_OCOR) =  res_AU_HH_OCOR+au_consumption_tar_const+au_hh_dir*log(AU_HH_DIR);

	[blockname='',name='AU_YER', type='longrun']
	AU_YER =  AU_HH_COR + AU_REST_DEM + res_AU_YER;

end;