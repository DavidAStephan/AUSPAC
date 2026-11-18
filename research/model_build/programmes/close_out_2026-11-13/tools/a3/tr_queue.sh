#!/bin/zsh
# tr_queue.sh -- programme A3, group TRADE: the dev-tier runs and path probes of specs/a3/TRADE.md section 6, one MATLAB at a time.
# Each run's console goes to evidence/a3/; the queue's own log is evidence/a3/tr_queue.log. Not scoreable.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13; T=$P/tools/a3; E=$P/evidence/a3; mkdir -p $E
cd $REPO; source auspac/aux/auspac_env.sh; WS=${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}
Q=$E/tr_queue.log; : > $Q; say() { echo "[$(date '+%H:%M:%S')] $*" >> $Q; }
pgrep -f MATLAB_R2026a > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
dev() {   # $1 label, rest: env assignments
  local L=$1; shift
  env DEV_MCE=1 DEV_PATHS=$E/${L}_paths.txt "$@" caffeinate -dims zsh auspac/run_dev.sh $L > $E/tierD_$L.txt 2>&1
  local V=$(ls -t $WS/auspac/ledger/logs/DEV_${L}_*_v1.csv 2>/dev/null | head -1); [ -n "$V" ] && cp $V $E/${L}_panel.csv
  say "$L: $(grep 'DEV PANEL DIFF:\|STOP\|did not finish' $E/tierD_$L.txt | tail -1 | cut -c1-160) | $(grep 'LR NEUTRALITY PROBE' $E/tierD_$L.txt | tail -1 | cut -c1-120)"
}
probe() {   # $1 label, rest: env assignments for tr_ws_run.sh
  local L=$1; shift
  env "$@" caffeinate -dims zsh $T/tr_ws_run.sh $L > $E/TRW_$L.txt 2>&1; say "probe $L: $(tail -1 $E/TRW_$L.txt | cut -c1-140)"
}
REC=$WS/devcache/record_$(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)_R200_M100_R0MCE_all.csv
YUS='yus_pair:res_AU_YHAT_US=1/res+res_bs_yhat_us=1/res;yus_live:res_AU_YHAT_US=1/res'
say "TR QUEUE START"
# X1: the R0 present value's US-gap leg
dev TRX1N TR_UIP_MODE=null DEV_PATCH=$T/dev_patch_tr_uip.py DEV_SKIP_LR=1
python3 $T/cl_csv_exact.py $REC $E/TRX1N_panel.csv > $E/TRX1N_exact.txt 2>&1; say "TRX1N exact: $(tail -1 $E/TRX1N_exact.txt | cut -c1-160)"
dev TRX1 DEV_PATCH=$T/dev_patch_tr_uip.py DEV_SKIP_LR=1
python3 $T/cl_csv_exact.py $REC $E/TRX1_panel.csv > $E/TRX1_exact.txt 2>&1; say "TRX1 exact: $(tail -1 $E/TRX1_exact.txt | cut -c1-160)"
probe TRX1P TRA_REGIMES=R0,MCE TRA_ARMS="$YUS" TRA_VARS='AU_PV_I_UIP,AU_S_GAP,AU_S_BAR,AU_I_US,AU_I_GAP,AU_YHAT_US,AU_BS_YHAT_US,log:AU_X,log:AU_YER,AU_PI_GAP' TR_PATCH=$T/dev_patch_tr_uip.py
# T4: the US-gap term in non-resource exports at zero
dev TRT4 DEV_SET="au_x_us=0" DEV_SKIP_LR=1
probe TRT4P TR_SET="au_x_us=0" TRA_REGIMES=R0,MCE TRA_ARMS="$YUS" TRA_VARS='log:AU_X_NR,log:AU_X,log:AU_YER,AU_S_GAP'
# T3: the linked world-demand arm (a read on the record)
probe TRT3 TR_NOVARIANT=1 TRA_REGIMES=R0,MCE TRA_ARMS='wdr:AU_WDR_L=0.01/level;yus_pair:res_AU_YHAT_US=1/res+res_bs_yhat_us=1/res;yus_live:res_AU_YHAT_US=1/res;wdr_temp:AU_WDR_L=0.01/decay/0.8057;link_perm:AU_WDR_L=0.01/level+res_AU_YHAT_US=1/res+res_bs_yhat_us=1/res;link_temp:AU_WDR_L=0.01/decay/0.8057+res_AU_YHAT_US=1/res+res_bs_yhat_us=1/res' TRA_VARS='log:AU_X,log:AU_X_NR,log:AU_X_RES,log:AU_YER,log:AU_HH_COR,AU_S_GAP,AU_S_BAR,x100:AU_PCOM_L,AU_I_US,AU_I_GAP,AU_PV_I_UIP,x100:AU_QM_GAP'
# T2: the non-resource target at the estimated elasticity and speeds (the trend is a constant in deviations), with and without the US-gap term
CT=eps_s,eps_wdr,eps_i,eps_tot_perm,eps_g,eps_eff_bar
dev TRG1 DEV_SET="au_xnr_gamma=0.5357,au_ecm_pac_x=0.1825,au_x_pac_L1=-0.227,au_x_do=0.294" DEV_CERTS=$CT DEV_LR_ARMS=eps_s,eps_pop_bar_B,eps_eff_bar,eps_tot_perm
dev TRG2 DEV_SET="au_xnr_gamma=0.5357,au_ecm_pac_x=0.1825,au_x_pac_L1=-0.227,au_x_do=0.294,au_x_us=0" DEV_CERTS=$CT DEV_LR_ARMS=eps_s,eps_pop_bar_B,eps_eff_bar,eps_tot_perm
cp auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod
say "TR QUEUE END"
