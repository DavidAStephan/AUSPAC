#!/usr/bin/env python3
"""make_ig7a_t0_scratch.py -- ROW IG7a Tier 0 (ROW_IG7A_SPEC.md), DIAGNOSIS ONLY. One scratch copy ig7a.mod of the model of record
(consumption_joint.mod is READ only). Switch au_ig7_on: 0 = the record (CPI-deflated AU_HH_DIR, YSTAR-netted AU_WB_L, the ported proxy);
1 = IG7a (consumption-deflator AU_HH_DIR, AU_WB_L netted by trend employment + trend productivity, AU_WT_H_REAL_GAP = AU_WB_L + PAYG leg).
The dbase history for the flow variant is patched by ig7a_t0_diag.m (IG7a-D: AU_PADJ_C time-varying so the deflator is the ABS HFCE IPD)."""
import pathlib, sys
MODEL = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin' / 'model'
s = (MODEL / 'consumption_joint.mod').read_text()
R = [('\tAU_HH_DIR =  AU_COE / AU_PQ + res_AU_HH_DIR;\n',
      '\tAU_HH_DIR =  AU_COE / (au_ig7_on*exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100) + (1-au_ig7_on)*AU_PQ) + res_AU_HH_DIR;\n'),
     ('\tAU_WB_L =  log(AU_HH_DIR)-AU_YSTAR_L-au_wb_l_launch;\n',
      '\tAU_WB_L =  log(AU_HH_DIR) - au_ig7_on*(AU_NSTAR_L+AU_PROD_LAB) - (1-au_ig7_on)*AU_YSTAR_L - au_wb_l_launch;\n'),
     ('\tAU_WT_H_REAL_GAP =  au_rho_wth*AU_WT_H_REAL_GAP(-1)+AU_Y_GAP(-1)*au_alpha_wth_y+au_alpha_wth_u*AU_U_GAP(-1)/100+au_alpha_wth_payg*AU_TAU_PAYG_GAP(-1)+res_AU_WT_H;\n',
      '\tAU_WT_H_REAL_GAP =  au_ig7_on*(AU_WB_L + au_alpha_wth_payg*AU_TAU_PAYG_GAP(-1)) + (1-au_ig7_on)*(au_rho_wth*AU_WT_H_REAL_GAP(-1)+AU_Y_GAP(-1)*au_alpha_wth_y+au_alpha_wth_u*AU_U_GAP(-1)/100+au_alpha_wth_payg*AU_TAU_PAYG_GAP(-1))+res_AU_WT_H;\n'),
     ('au_b_ecm_pc*(AU_P_QNM_L(-1)*(1-au_pc_omega)+AU_P_M_L(-1)*au_pc_omega-AU_P_C_L(-1)-au_pc_lvl0)',
      'au_b_ecm_pc*((AU_P_QNM_L(-1)-au_pcfix*AU_P_STAR_L(-1))*(1-au_pc_omega)+AU_P_M_L(-1)*au_pc_omega-AU_P_C_L(-1)-au_pc_lvl0)'),
     ('\tAU_P_QNM_L =  100*diff(log(AU_PQ_NM))+AU_P_QNM_L(-1);\n',
      '\tAU_P_QNM_L =  100*diff(log(AU_PQ_NM))+AU_P_QNM_L(-1) - au_qnmfix*(AU_PIBAR-au_piss_au-AU_PITAR_DEV);\n'),
     ('-AU_P_C_L(-1)-au_pc_lvl0)', '-AU_P_C_L(-1)-au_pc_lvl0-(1-au_pc_omega)*au_absfix*(AU_P_STAR_L(-1)-au_s0))'),
     ('au_b_ecm_pih*(AU_P_IH_STAR_L(-1)-AU_P_IH_L(-1))', 'au_b_ecm_pih*(AU_P_IH_STAR_L(-1)-AU_P_IH_L(-1)-au_pih_wq*au_absfix*(AU_P_STAR_L(-1)-au_s0))'),
     ('au_b_ecm_pib*(AU_P_IB_STAR_L(-1)-AU_P_IB_L(-1))', 'au_b_ecm_pib*(AU_P_IB_STAR_L(-1)-AU_P_IB_L(-1)-au_pib_wq*au_absfix*(AU_P_STAR_L(-1)-au_s0))'),
     ('au_b_ecm_px*(AU_P_X_STAR_L(-1)-AU_P_X_L(-1))', 'au_b_ecm_px*(AU_P_X_STAR_L(-1)-AU_P_X_L(-1)-au_absfix*(AU_P_STAR_L(-1)-au_s0))'),
     ('au_pmne_ecm*(AU_P_M_NE_STAR_L(-1)-AU_P_M_NE_L(-1))', 'au_pmne_ecm*(AU_P_M_NE_STAR_L(-1)-AU_P_M_NE_L(-1)-au_absfix*(AU_P_STAR_L(-1)-au_s0))'),
     ('au_pme_ecm*(AU_P_M_E_STAR_L(-1)-AU_P_M_E_L(-1))', 'au_pme_ecm*(AU_P_M_E_STAR_L(-1)-AU_P_M_E_L(-1)-au_absfix*(AU_P_STAR_L(-1)-au_s0))'),
     ('au_food_ecm*(AU_P_FOOD_STAR_L(-1)-AU_P_FOOD_L(-1))', 'au_food_ecm*(AU_P_FOOD_STAR_L(-1)-AU_P_FOOD_L(-1)-au_absfix*(AU_P_STAR_L(-1)-au_s0))'),
     ('(1-au_en_rho)*(AU_P_EN_STAR_L-AU_P_EN_STAR_L(-1)-AU_PIBAR)+au_en_ecm*(AU_P_EN_STAR_L(-1)-AU_P_EN_L(-1))',
      '(1-au_en_rho)*(AU_P_EN_STAR_L-AU_P_EN_STAR_L(-1)-AU_PIBAR+au_absfix*au_en_omega*(AU_P_STAR_L-AU_P_STAR_L(-1)))+au_en_ecm*(AU_P_EN_STAR_L(-1)-AU_P_EN_L(-1)-(1-au_en_omega)*au_absfix*(AU_P_STAR_L(-1)-au_s0))'),
     ('AU_RP_K =  AU_P_IB_L-AU_P_QNM_L-au_rpk_launch;', 'AU_RP_K =  AU_P_IB_L+au_absfix*(AU_P_STAR_L-au_s0)-AU_P_QNM_L-au_rpk_launch;'),
     ('AU_RPM_NE_GAP =  (AU_P_M_NE_L-AU_P_QNM_L)/100;', 'AU_RPM_NE_GAP =  (AU_P_M_NE_L+au_absfix*(AU_P_STAR_L-au_s0)-AU_P_QNM_L)/100;'),
     ('AU_RPM_E_GAP =  (AU_P_M_E_L-AU_P_QNM_L)/100;', 'AU_RPM_E_GAP =  (AU_P_M_E_L+au_absfix*(AU_P_STAR_L-au_s0)-AU_P_QNM_L)/100;'),
     ('\nparameters\n', '\nparameters\n\tau_ig7_on\n\tau_pcfix\n\tau_qnmfix\n\tau_absfix\n\tau_s0\n'),
     ('\nmodel;\n', '\nau_ig7_on = 0;   // IG7a-T0 SCRATCH: set by ig7a_t0_diag.m\nau_pcfix = 0;   // IG7a-T0b DIAGNOSIS: the AU_PI_C level-EC compares like with like\nau_absfix = 0; au_s0 = 0;   // IG7a-T0d DIAGNOSIS (case D): actual-level comparisons; au_s0 = AU_P_STAR_L at launch, set by the driver\nau_qnmfix = 0;   // IG7a-T0c DIAGNOSIS: AU_P_QNM_L on the net-of-anchor convention (production :2211 trends at pi_ss_au)\nmodel;\n')]
for a, b in R:
    if s.count(a) != 1: sys.exit('make_ig7a_t0_scratch: anchor found %d times: %r' % (s.count(a), a[:60]))
    s = s.replace(a, b)
(MODEL / 'ig7a.mod').write_text(s); print('make_ig7a_t0_scratch: wrote ig7a.mod')
