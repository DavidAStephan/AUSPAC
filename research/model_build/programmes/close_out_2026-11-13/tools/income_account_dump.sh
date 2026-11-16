#!/bin/zsh
# income_account_dump.sh <TAG> -- programme CO (2026-11-16). The R0 response of the income-account variables to a permanent 10 % commodity-price
# rise on the LIVE joint, shock minus the no-shock path (tools/irf_vars.m; a read, nothing in the model or the record is touched).
# Output evidence/income_flows/totperm_income_account_<TAG>.txt, the table of evidence/income_flows/EMMA_AUSM_INCOME_FLOWS.md on a new joint.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13; TAG=$1
source $REPO/auspac/aux/auspac_env.sh
pgrep -f MATLAB_R2026a > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
V="AU_YEN,AU_GDPI_N,AU_COE,AU_GOS_M,AU_GOS_NM,AU_GOS_NMK,AU_GOS_AG,AU_VN_DW,AU_TLS_N,AU_PROPN,AU_VN_M,AU_GOS_DIST,AU_OWN_N,AU_INC_OUT_GAP,AU_REV_RES_GAP,AU_TAU_G_GAP,AU_TAU_G_RES,AU_B_G,AU_B_G_RES,AU_W_G_GAP,AU_W_G_RES,AU_TR_H_REAL_GAP,AU_TR_H_FISC,AU_PROP_H_REAL_GAP,AU_WT_H_REAL_GAP,AU_YH_DIS_REP,AU_TAU_PAYG_GAP,log:AU_HH_COR,log:AU_G,log:AU_YER,AU_P_C_L,AU_NFA_GDP"
(cd $REPO/auspac/model && AUSPAC_ROOT=$REPO IV_TAG=$TAG IV_T=200 IV_Q="8 20 40 80 200" IV_EXO="res_AU_PCOM_BAR:0.1,res_AU_PCOM_STEP:0.1" IV_VARS="$V" \
  IV_OUT=$P/evidence/income_flows/totperm_income_account_$TAG.txt caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); addpath('$P/tools'); irf_vars" \
  > $P/evidence/income_flows/totperm_income_account_$TAG.log 2>&1)
cat $P/evidence/income_flows/totperm_income_account_$TAG.txt
