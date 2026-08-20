// --+ options: stochastic,json=compute +--

var
	AU_HH_COR
	AU_HH_OCOR_L
	AU_HH_TARGET_ns
	AU_IB_M
	AU_IB_M_O
	AU_IB_NM
	AU_IB_NM_O
	AU_IB_NM_TARGET_ns
	AU_I_GAP
	AU_I_GAP_LAG
	AU_PCOM_L
	AU_RKB_GAP
	AU_YER
	pac_expectation_pac_mining
	pe_i_gap
	pe_ibnm_o
	pe_ocor
	pe_rkb
;

parameters
	a_c_i
	au_binv_scale
	au_binv_tar_const
	au_consumption_tar_const
	au_ecm_pac_binv
	au_ecm_pac_consumption
	au_ecm_pac_mining
	au_hh_cor_pac_L1
	au_hh_dir
	au_i_gap_rule_L1
	au_i_gap_rule_L2
	au_ib_m_pac_L1
	au_ib_m_pcom_sr
	au_ib_nm_pac_L1
	au_mining_tar_const
	au_pcom_drift
	au_rkb_ar_L1
	h_pac_binv_component1_constant
	h_pac_binv_component1_var_AUX_DIFF_10_lag_1
	h_pac_binv_component1_var_AU_RKB_GAP_lag_1
	h_pac_binv_component2_constant
	h_pac_binv_component2_var_AUX_DIFF_10_lag_1
	h_pac_binv_component2_var_AU_RKB_GAP_lag_1
	h_pac_consumption_component1_constant
	h_pac_consumption_component1_var_AUX_DIFF_10_lag_1
	h_pac_consumption_component1_var_AU_I_GAP_lag_1
	h_pac_consumption_component2_constant
	h_pac_consumption_component2_var_AUX_DIFF_10_lag_1
	h_pac_consumption_component2_var_AU_I_GAP_lag_1
	h_pac_mining_constant
	h_pac_mining_var_AU_IB_M_O_lag_1
	pac_binv_component1_pac_growth_neutrality_correction
	pac_consumption_component1_pac_growth_neutrality_correction
	pac_mining_pac_growth_neutrality_correction
	sigma_nm_w
	theta_ibm
;

a_c_i = -0.01145584725536993;
au_consumption_tar_const = 5.021952129399079;
au_ecm_pac_consumption = 0.140452428424211;
au_hh_cor_pac_L1 = -0.0744590779904183;
au_hh_dir = 1;
h_pac_consumption_component1_constant = 0.007109479481960094;
h_pac_consumption_component1_var_AUX_DIFF_10_lag_1 = 0.02111929873921253;
h_pac_consumption_component1_var_AU_I_GAP_lag_1 = 0;
h_pac_consumption_component2_constant = 0;
h_pac_consumption_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_consumption_component2_var_AU_I_GAP_lag_1 = 0.01934160513420508;
pac_consumption_component1_pac_growth_neutrality_correction = 0.1285532070028137;
au_i_gap_rule_L1 = 0.3611357730374889;
au_i_gap_rule_L2 = 0.3014582891135644;
au_ecm_pac_mining = 0.0444368233231766;
au_ib_m_pac_L1 = 0.2061433702284089;
au_ib_m_pcom_sr = 0.123075676234835;
au_mining_tar_const = 5.58983795223874;
au_pcom_drift = 0.01001206001549778;
h_pac_mining_constant = 0.00596565360470028;
h_pac_mining_var_AU_IB_M_O_lag_1 = 0;
pac_mining_pac_growth_neutrality_correction = 0.1949554654897779;
theta_ibm = 0.9949;
au_binv_scale = 1;
au_binv_tar_const = -2.330888123458952;
au_ecm_pac_binv = 0.05723165259547176;
au_ib_nm_pac_L1 = -0.1575653439734017;
au_rkb_ar_L1 = 0.5106077395086728;
h_pac_binv_component1_constant = 0.006199185198969157;
h_pac_binv_component1_var_AUX_DIFF_10_lag_1 = -0.006061782854624972;
h_pac_binv_component1_var_AU_RKB_GAP_lag_1 = 0;
h_pac_binv_component2_constant = 0;
h_pac_binv_component2_var_AUX_DIFF_10_lag_1 = 0;
h_pac_binv_component2_var_AU_RKB_GAP_lag_1 = 0.004076100192891364;
pac_binv_component1_pac_growth_neutrality_correction = 0.3253326214676967;
sigma_nm_w = -0.005366;


varexo
	AU_HH_DIR
	AU_REST_DEM
	res_AU_HH_COR
	res_AU_HH_OCOR
	res_AU_IB_M
	res_AU_IB_M_O
	res_AU_IB_NM
	res_AU_IB_NM_O
	res_AU_I_GAP
	res_AU_PCOM
	res_AU_RKB_GAP
	res_AU_YER
;

@#ifdef InvertModel
    @#if InvertModel
        @#include "model-inversion-setup.inc"
    @#endif
@#endif

model;

	[blockname='',name='pe_ocor']
	pe_ocor =  h_pac_consumption_component1_constant + h_pac_consumption_component1_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1);

	[blockname='',name='pe_i_gap']
	pe_i_gap =  h_pac_consumption_component2_constant + h_pac_consumption_component2_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1);

	[blockname='',name='AU_HH_TARGET_ns']
	AU_HH_TARGET_ns =  AU_HH_OCOR_L;

	[blockname='',name='AU_HH_COR']
	diff(log(AU_HH_COR)) =  au_ecm_pac_consumption*(AU_HH_TARGET_ns(-1)-log(AU_HH_COR(-1)))+au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))+pe_ocor+pac_consumption_component1_pac_growth_neutrality_correction*diff(AU_HH_OCOR_L(-1))+a_c_i*pe_i_gap+res_AU_HH_COR;

	[blockname='',name='AU_HH_OCOR_L', rename='AU_HH_COR_tmp->AU_HH_OCOR_L']
	AU_HH_OCOR_L =  res_AU_HH_OCOR+au_consumption_tar_const+au_hh_dir*log(AU_HH_DIR);

	[blockname='',name='AU_I_GAP']
	AU_I_GAP =  au_i_gap_rule_L1*AU_I_GAP(-1)+au_i_gap_rule_L2*AU_I_GAP_LAG(-1)+res_AU_I_GAP;

	[blockname='',name='AU_I_GAP_LAG']
	AU_I_GAP_LAG =  AU_I_GAP(-1);

	[blockname='',name='pac_expectation_pac_mining']
	pac_expectation_pac_mining =  h_pac_mining_constant + h_pac_mining_var_AU_IB_M_O_lag_1*AU_IB_M_O(-1);

	[blockname='',name='AU_IB_M']
	diff(log(AU_IB_M)) =  au_ecm_pac_mining*(AU_IB_M_O(-1)-log(AU_IB_M(-1)))+au_ib_m_pac_L1*diff(log(AU_IB_M(-1)))+pac_expectation_pac_mining+pac_mining_pac_growth_neutrality_correction*diff(AU_IB_M_O(-1))+au_ib_m_pcom_sr*diff(AU_PCOM_L)+res_AU_IB_M;

	[blockname='',name='AU_IB_M_O', rename='AU_IB_M_tmp->AU_IB_M_O']
	AU_IB_M_O =  res_AU_IB_M_O+au_mining_tar_const+AU_PCOM_L*theta_ibm;

	[blockname='',name='AU_PCOM_L']
	AU_PCOM_L =  au_pcom_drift+AU_PCOM_L(-1)+res_AU_PCOM;

	[blockname='',name='pe_ibnm_o']
	pe_ibnm_o =  h_pac_binv_component1_constant + h_pac_binv_component1_var_AUX_DIFF_10_lag_1*diff(AU_IB_NM_O(-1)) + h_pac_binv_component1_var_AU_RKB_GAP_lag_1*AU_RKB_GAP(-1);

	[blockname='',name='pe_rkb']
	pe_rkb =  h_pac_binv_component2_constant + h_pac_binv_component2_var_AUX_DIFF_10_lag_1*diff(AU_IB_NM_O(-1)) + h_pac_binv_component2_var_AU_RKB_GAP_lag_1*AU_RKB_GAP(-1);

	[blockname='',name='AU_IB_NM_TARGET_ns']
	AU_IB_NM_TARGET_ns =  AU_IB_NM_O;

	[blockname='',name='AU_IB_NM']
	diff(log(AU_IB_NM)) =  au_ecm_pac_binv*(AU_IB_NM_TARGET_ns(-1)-log(AU_IB_NM(-1)))+au_ib_nm_pac_L1*diff(log(AU_IB_NM(-1)))+pe_ibnm_o+pac_binv_component1_pac_growth_neutrality_correction*diff(AU_IB_NM_O(-1))+sigma_nm_w*pe_rkb+res_AU_IB_NM;

	[blockname='',name='AU_IB_NM_O', rename='AU_IB_NM_tmp->AU_IB_NM_O']
	AU_IB_NM_O =  res_AU_IB_NM_O+au_binv_tar_const+au_binv_scale*log(AU_YER(-1));

	[blockname='',name='AU_RKB_GAP']
	AU_RKB_GAP =  au_rkb_ar_L1*AU_RKB_GAP(-1)+res_AU_RKB_GAP;

	[blockname='',name='AU_YER', type='longrun']
	AU_YER =  AU_HH_COR + AU_IB_M + AU_IB_NM + AU_REST_DEM + res_AU_YER;

end;