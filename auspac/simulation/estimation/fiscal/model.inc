[name='AU_FISC_ECM']
diff(log(AU_G)) = au_g_g/100+au_ecm_pac_g*(AU_G_O(-1)-log(AU_G(-1)))+au_g_pac_L1*(diff(log(AU_G(-1)))-au_g_g/100)+res_AU_G;

[name='AU_FISC_TARGET', rename='AU_G_tmp->AU_G_O']
AU_G_O = res_AU_G_O+au_fisc_tar_const+au_g_share*AU_QN_GC_TARGET;

[name='AU_QN_G_TARGET']
AU_QN_G_TARGET = AU_QN_G_TARGET(-1)+diff(AU_YSTAR_L)+(au_g_g-au_g_y)/100;

[name='AU_IG']
diff(log(AU_IG)) = au_g_g/100+au_rho_ig*(diff(log(AU_IG(-1)))-au_g_g/100)+au_b_ig*(AU_QN_G_TARGET(-1)+au_ig_tar_const-log(AU_IG(-1)))+res_AU_IG;

[name='AU_K_G_G']
AU_K_G_G = (1-au_delta_k_g-AU_G_QNM/100)*(AU_K_G_G(-1)+AU_G_QNM(-1)/100-AU_G_QNM/100)+(au_delta_k_g+AU_G_QNM/100)*(diff(log(AU_IG))-AU_G_QNM/100);

[name='AU_K_G_L']
AU_K_G_L = AU_G_QNM/100+AU_K_G_G+AU_K_G_L(-1);

[name='AU_NMK_TREND']
AU_NMK_TREND = au_rho_nt*AU_NMK_TREND(-1)+res_AU_NMK_TREND;

[name='AU_YSTAR_NMK_G']
AU_YSTAR_NMK_G = AU_NMK_TREND+au_g_y/100+AU_K_G_G(-1)*au_kappa_qk_g+(1-au_kappa_qk_g)*(diff(AU_YSTAR_L(-1))-au_g_y/100)+res_AU_YSTAR_NMK_G;

[name='AU_QN_G_L']
AU_QN_G_L = AU_QN_G_L(-1)+au_w_gc*au_w_nm_g*(diff(log(AU_G))-AU_G_QNM/100)+(diff(log(AU_IG))-AU_G_QNM/100)*au_w_gi*au_n_gi;

[name='AU_QN_GC_TARGET']
AU_QN_GC_TARGET = (au_g_g-au_g_y)/100+AU_QN_GC_TARGET(-1)+AU_YSTAR_NMK_G*au_chi_gnmk+diff(AU_YSTAR_L)*(1-au_chi_gnmk);

[name='AU_I_F_GAP']
AU_I_F_GAP = (1-au_rho_i_asset)*AU_I10Y_GAP+au_rho_i_asset*AU_I_F_GAP(-1);

[name='AU_I_G_GAP']
AU_I_G_GAP = (1-au_rho_i_asset)*AU_I10Y_GAP+au_rho_i_asset*AU_I_G_GAP(-1);

[name='AU_I_H_GAP']
AU_I_H_GAP = (1-au_rho_i_asset)*AU_I10Y_GAP+au_rho_i_asset*AU_I_H_GAP(-1);

[name='AU_I_N_GAP']
AU_I_N_GAP = (1-au_rho_i_asset)*AU_I10Y_GAP+au_rho_i_asset*AU_I_N_GAP(-1);

[name='AU_TAU_F_GAP']
AU_TAU_F_GAP = (1-au_rho_stab_1)*AU_TAU_F_GAP(-1);

[name='AU_TAU_N_GAP']
AU_TAU_N_GAP = (1-au_rho_stab_1)*AU_TAU_N_GAP(-1);

[name='AU_TAU_G_GAP']
AU_TAU_G_GAP = (1-au_rho_stab_1)*AU_TAU_G_GAP(-1)-au_tauG_ygap*AU_Y_GAP+au_rho_stab_2*AU_B_G+au_rho_stab_1*au_kappa_wG_stab*AU_W_G_GAP(-1)+res_AU_TAU_G;

[name='AU_B_F']
AU_B_F = (-au_w_ib)*(diff(log(AU_IB))-AU_G_QNM/100)-AU_TAU_F_GAP+au_w_F_ss*AU_I_F_GAP/100;

[name='AU_B_G']
AU_B_G = (-au_she_gx0)*((AU_G+AU_IG)/AU_YER/au_rs0-1)+AU_Y_GAP*au_alpha_bG_y-AU_TAU_G_GAP+(AU_I_G_GAP+au_i_ss+au_tp_ss+AU_PITAR_DEV)/100*(AU_W_G_GAP(-1)+au_w_G_ss)*AU_YEN(-1)/AU_YEN-au_w_G_ss*(au_i_ss+au_tp_ss+AU_PITAR_DEV)/100*exp((-(AU_PITAR_DEV+au_g_y+au_pi_ss))/100)+au_w_c*AU_TAU_GST_GAP+au_w_bG_payg*AU_TAU_PAYG_GAP+au_w_bG_cit*AU_TAU_CIT_GAP+AU_REV_RES_GAP/100+res_AU_B_G;

[name='AU_B_H']
AU_B_H = au_w_c*(AU_Y_GAP-(AU_DLN_C-AU_G_QNM/100))-au_w_ih*(diff(log(AU_IH))-AU_G_QNM/100)+AU_I_H_GAP/100*(-(au_w_G_ss+au_w_F_ss+au_w_N_ss));

[name='AU_B_N']
AU_B_N = au_w_N_ss*AU_I_N_GAP/100;

[name='AU_W_F_GAP']
AU_W_F_GAP = AU_B_F+au_rho_wealth_smooth*AU_W_F_GAP(-1);

[name='AU_W_G_GAP']
AU_W_G_GAP = AU_B_G+(AU_W_G_GAP(-1)+au_w_G_ss)*AU_YEN(-1)/AU_YEN-au_w_G_ss*exp((-(AU_PITAR_DEV+au_g_y+au_pi_ss))/100)+res_AU_W_G;

[name='AU_W_H_GAP']
AU_W_H_GAP = AU_B_H+au_rho_wealth_smooth*AU_W_H_GAP(-1);

[name='AU_W_N_GAP']
AU_W_N_GAP = AU_B_N+au_rho_wealth_smooth*AU_W_N_GAP(-1);

[name='AU_B_G_RES']
AU_B_G_RES = AU_REV_RES_GAP/100-AU_TAU_G_RES+AU_YEN(-1)*(AU_I_G_GAP+au_i_ss+au_tp_ss+AU_PITAR_DEV)/100*AU_W_G_RES(-1)/AU_YEN;

[name='AU_W_G_RES']
AU_W_G_RES = AU_B_G_RES+AU_YEN(-1)*AU_W_G_RES(-1)/AU_YEN;

[name='AU_TAU_G_RES']
AU_TAU_G_RES = (1-au_rho_stab_1)*AU_TAU_G_RES(-1)+au_rho_stab_2*AU_B_G_RES+au_rho_stab_1*au_kappa_wG_stab*AU_W_G_RES(-1);

[name='AU_TR_H_FISC']
AU_TR_H_FISC = au_rho_tr*AU_TR_H_FISC(-1)+(1-au_rho_tr)*au_alpha_tr_tauG*(AU_TAU_G_GAP(-1)-AU_TAU_G_RES(-1))/au_tau_G_ss;

[name='AU_B_ROW']
AU_B_ROW = (-(AU_B_N+AU_B_H+AU_B_G+AU_B_F));

[name='AU_REV_RES_GAP']
AU_REV_RES_GAP = 100*au_chi_cit_gos*(AU_GOS_M/AU_YEN-au_gosm_y0)+100*au_chi_roy_vn*(AU_VN_M(-1)/AU_YEN(-1)-au_vnm_y0);

[name='AU_GOV_DEBT_RES']
AU_GOV_DEBT_RES = AU_GOV_DEBT_RES(-1)-AU_REV_RES_GAP;

[name='AU_TAU_CIT_GAP']
AU_TAU_CIT_GAP = au_rho_tau_CIT*AU_TAU_CIT_GAP(-1)+au_cit_ygap*AU_Y_GAP(-1)+res_fisc_taucit;

[name='AU_CP_GAP']
AU_CP_GAP = au_rho_cp*AU_CP_GAP(-1)-AU_W_G_GAP(-1)*au_phi_db-au_phi_df*AU_B_G(-1);

[name='AU_YF_F']
AU_YF_F = au_w_F_ss*AU_I_F_GAP/100-AU_TAU_F_GAP;

[name='AU_YF_G']
AU_YF_G = au_w_G_ss*AU_I_G_GAP/100;

[name='AU_YF_H']
AU_YF_H = AU_TAU_G_GAP+AU_TAU_N_GAP+AU_TAU_F_GAP+AU_I_H_GAP/100*(-(au_w_G_ss+au_w_F_ss+au_w_N_ss));

[name='AU_YF_N']
AU_YF_N = au_w_N_ss*AU_I_N_GAP/100-AU_TAU_N_GAP;

[name='AU_I_DEP_GAP']
AU_I_DEP_GAP = au_rho_idep*AU_I_DEP_GAP(-1)+(1-au_rho_idep)*(au_omega_dep*(AU_I_AU-au_i_ss-AU_PITAR_EFF)+AU_I10Y_GAP*(1-au_omega_dep))+res_AU_I_DEP;

[name='AU_DEP_INC_GAP']
AU_DEP_INC_GAP = au_rho_dep_inc*AU_DEP_INC_GAP(-1)+AU_I_DEP_GAP*(1-au_rho_dep_inc)*au_dep2y_ss+res_AU_DEP_INC;

[name='AU_BLR_HAT']
AU_BLR_HAT = au_rho_blr*AU_BLR_HAT(-1)+(1-au_rho_blr)*(AU_I_LH-au_lh_anchor-AU_PITAR_EFF)+res_AU_BLR;

[name='AU_MAPI_HAT']
AU_MAPI_HAT = au_rho_mapi*AU_MAPI_HAT(-1)+(1-au_rho_mapi)*AU_PH_GAP+res_AU_MAPI;

[name='AU_MAPU_HAT']
AU_MAPU_HAT = au_rho_mapu*AU_MAPU_HAT(-1)+(1-au_rho_mapu)*(diff(log(AU_IH))-au_g_ih/100)+res_AU_MAPU;

[name='AU_DY_BAR_GAP']
AU_DY_BAR_GAP = AU_DY_BAR_GAP(-1)+res_AU_DY_BAR;

[name='AU_TO_GAP']
AU_TO_GAP = au_rho_to*AU_TO_GAP(-1)+au_a_to_ph*AU_DLN_PH(-1)-au_a_to_stamp*AU_TAU_STAMP_GAP(-1)-au_a_to_r*AU_I_GAP(-1)/100+res_AU_TO;

[name='AU_D2Y_GAP']
AU_D2Y_GAP = au_rho_d2y*AU_D2Y_GAP(-1)+AU_TO_GAP(-1)*au_a_d2y_to+res_AU_D2Y;

[name='AU_WT_H_REAL_GAP']
AU_WT_H_REAL_GAP = AU_WB_L+au_alpha_wth_payg*AU_TAU_PAYG_GAP(-1)+res_AU_WT_H;

[name='AU_TR_H_REAL_GAP']
AU_TR_H_REAL_GAP = (1-au_rho_tr)*au_alpha_tr_tauG*(AU_TAU_G_GAP(-1)-AU_TAU_G_RES(-1))/au_tau_G_ss+au_rho_tr*AU_TR_H_REAL_GAP(-1)+au_alpha_tr_u*AU_U_GAP(-1)/100+AU_TAU_PAYG_GAP(-1)*au_alpha_tr_payg+res_AU_TR_H;

[name='AU_PROP_H_REAL_GAP']
AU_PROP_H_REAL_GAP = log(AU_PROP_HR)-AU_NSTAR_L-AU_EFF_L-AU_LSUP_L+AU_NSUP_L-au_prop_launch+res_AU_PROP_H;

[name='AU_S_H_GAP']
AU_S_H_GAP = AU_WT_H_REAL_GAP*au_w_sav_l+AU_TR_H_REAL_GAP*au_w_sav_t+AU_PROP_H_REAL_GAP*au_w_sav_p+AU_TAU_PAYG_GAP*(au_w_sav_p+au_w_sav_l+au_w_sav_t)*au_dis_tax-au_c_share_sav*(log(AU_HH_COR)-AU_HH_OCOR_L);

[name='AU_YH_INC_AGG']
AU_YH_INC_AGG = log((au_w_sav_l*exp(AU_WT_H_REAL_GAP)+au_w_sav_t*exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC)+au_w_sav_p*exp(AU_PROP_H_REAL_GAP))/(au_w_sav_p+au_w_sav_l+au_w_sav_t));

[name='AU_YH_DIS_REP']
AU_YH_DIS_REP = log(exp(AU_YH_INC_AGG)+au_w_sav_t*(exp(AU_TR_H_REAL_GAP)-exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC))/(au_w_sav_p+au_w_sav_l+au_w_sav_t))+AU_TAU_PAYG_GAP*au_dis_tax;

[name='AU_DSR_GAP']
AU_DSR_GAP = au_rho_dsr*AU_DSR_GAP(-1)+(AU_I_LH-au_lh_anchor-AU_PITAR_EFF)*(1-au_rho_dsr)*au_d2y_ss+AU_D2Y_GAP*au_kappa_dsr_d2y+res_AU_DSR;

[name='AU_FWSTOCK_GAP']
AU_FWSTOCK_GAP = (1-au_theta_fw)*AU_FWSTOCK_GAP(-1)+au_s_fw*AU_S_H_GAP(-1)+AU_Y_GAP(-1)*au_alpha_fw_y+AU_I_GAP(-1)/100*au_alpha_fw_i+au_fw_ve*(AU_I_COE_GAP-AU_I_COE_GAP(-1))+au_fw_vb*(AU_I10Y_GAP-AU_I10Y_GAP(-1))+res_AU_FW;

[name='AU_WEALTH_GAP']
AU_WEALTH_GAP = au_rho_wlth*AU_WEALTH_GAP(-1)+(1-au_rho_wlth)*(au_kappa_ph*AU_PH_GAP(-1)+au_kappa_ihq*(log(AU_IH(-1))-AU_IH_O(-1))-au_kappa_nwy*AU_YH_DIS_REP(-1)-AU_D2Y_GAP(-1)*au_kappa_debt+AU_FWSTOCK_GAP(-1)*au_kappa_fw)+res_AU_WEALTH;

[name='AU_POT_TREND']
AU_POT_TREND = au_g_y/100+AU_POT_TREND(-1);

[name='AU_NMK_RESID']
AU_NMK_RESID = AU_NMK_TREND+AU_NMK_RESID(-1)+res_AU_NMK_RESID;

[name='AU_DLN_G_REP']
AU_DLN_G_REP = diff(log(AU_G))*100;

[name='AU_G_DEM_GAP']
AU_G_DEM_GAP = AU_G_DEM_GAP(-1)+100*(diff(log(AU_G))-au_g_g/100);

[name='AU_EPS_NMK']
AU_EPS_NMK = AU_YHAT_NMK_GAP-au_rho_nmk*AU_YHAT_NMK_GAP(-1)-au_beta_nmk_xed*AU_YHAT_US/100-au_beta_nmk_c*AU_YHAT_NM_DEM(-1);

[name='AU_QN_NMK_L']
AU_QN_NMK_L = AU_NMK_RESID+AU_K_G_L(-1)*au_kappa_qk_g+(1-au_kappa_qk_g)*(au_g_y/100+AU_YSTAR_L(-1))+au_g_y*au_kappa_qk_g/100;

[name='AU_YHAT_NMK_DEM']
AU_YHAT_NMK_DEM = au_yhat_nmkdem_const+AU_Q_NMK_DEM_L-AU_QN_NMK_L*au_w_qn_nmk;

[name='AU_Q_NMK_L']
AU_Q_NMK_L = AU_QN_NMK_L+AU_YHAT_NMK_DEM/au_w_qn_nmk;

[name='AU_DLN_Q_NMK']
AU_DLN_Q_NMK = AU_Q_NMK_L-AU_Q_NMK_L(-1);

