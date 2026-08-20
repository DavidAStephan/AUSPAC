[name='pac_expectation_pac_mining']
pac_expectation_pac_mining = h_pac_mining_constant + h_pac_mining_var_AU_IB_M_O_lag_1*AU_IB_M_O(-1);

[name='AU_MINING_PAC']
diff(log(AU_IB_M)) = au_ecm_pac_mining*(AU_IB_M_O(-1)-log(AU_IB_M(-1)))+au_ib_m_pac_L1*diff(log(AU_IB_M(-1)))+pac_expectation_pac_mining+pac_mining_pac_growth_neutrality_correction*diff(AU_IB_M_O(-1))+au_ib_m_pcom_sr*diff(AU_PCOM_L)+res_AU_IB_M;

[name='AU_MINING_TARGET', rename='AU_IB_M_tmp->AU_IB_M_O']
AU_IB_M_O = res_AU_IB_M_O+au_mining_tar_const+AU_PCOM_L*theta_ibm+au_ibm_leff*AU_ELS_L;

[name='AU_PCOM_L']
AU_PCOM_L = au_pcom_drift+AU_PCOM_L(-1)+res_AU_PCOM;

