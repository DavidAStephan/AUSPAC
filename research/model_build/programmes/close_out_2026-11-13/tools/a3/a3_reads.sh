#!/bin/zsh
# a3_reads.sh -- programme A3 (2026-11-19): the three R0 / MCE reads on the A3F4 record the principal asked for ("agree, run the three reads").
# A READ: the live tree is copied to the dev workspace (run_dev.sh's own rsync lines) and tools/a3/a3_reads.m is run there three times.
#   READ 1  home-only supply rise (population, and home efficiency), R0 to 100 years: the non-mining investment block's paths and EVERY endogenous at Q200/300/400
#   READ 2  +100 bp, the term premium and believed trend inflation, R0 (T=200) and MCE (T=100): the non-mining investment block's paths
#   READ 3  the cost push, R0 and MCE, at the landed house-price loading and at the earlier one: the dwelling block's paths
# Evidence: evidence/a3/reads/. One MATLAB at a time; nothing in the live tree is written but that folder.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/reads; mkdir -p $EV
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
cd $LIVE; source auspac/aux/auspac_env.sh
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
cmp -s $LIVE/auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod || { say "STOP: the workspace joint is not the live joint"; exit 1; }
say "A3 READS START | joint $(git -C $LIVE hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
INV=AU_IB_NM,AU_KB_NM,AU_ELS_L,AU_IB_NM_O,AU_IB_NM_TARGET,AU_IB_NM_HAT,AU_Q_GAP,AU_RKB_GAP,AU_YHAT_NM,AU_YHAT_NM_DEM,AU_I_GAP,AU_I_GAP_LAG,AU_I10Y_GAP,AU_PIBAR,AU_PITAR_EFF,AU_RP_K,AU_CG_K,AU_TAU_CIT_GAP,AU_DF_G,AU_DLN_IB1,pe_ibnm_o,pe_ibhat,PE_MCE_AU_IB_NM,AU_YER,AU_Y_GAP,AU_S_GAP,AU_S_BAR,AU_KB_M,AU_IB_M,AU_NFA_GDP,AU_PI_GAP
DWL=AU_IH,AU_KH,AU_IH_O,AU_IH_TARGET,AU_IH_HAT,AU_DLN_PH,AU_PH_GAP,AU_PH_EQ,AU_HD_GAP,AU_I_GAP,AU_PI_GAP,AU_BS_PI_GAP,AU_Y_GAP,AU_YER,AU_POP_L,AU_ELS_L,AU_UC_TREND,AU_TAU_STAMP_GAP,pe_ih_o,pe_ih_hat,PE_MCE_AU_IH,AU_QM_GAP,AU_YHAT_NM,AU_YHAT_NMK_GAP,AU_YHAT_DW_GAP,AU_PIBAR,AU_HH_COR,AU_PQ_NM,AU_G_QNM
RUN() {   # $1 = label; the RD_* settings come from the environment of the call
  ( cd $WS/auspac/model && env PF_SETUP_CACHE=1 RD_OUT=$EV/$1.csv RD_IMPULSES=$LIVE/auspac/probes/class_table_report.txt caffeinate -dims $AUSPAC_MATLAB -batch \
      "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools/a3'); addpath('../probes'); a3_reads" > $EV/$1.log 2>&1 )
  say "$1: $(grep -c 'A3 READS: DONE' $EV/$1.log) done | $(grep -c 'AUSPAC_SIMUL_BW' $EV/$1.log) fallback line(s) | $(grep -c 'REFUSED\|NOT-MAPPED' $EV/$1.csv 2>/dev/null) refused | $(wc -l < $EV/$1.csv 2>/dev/null) csv lines"
}
export RD_CERTS=eps_pop_bar/B,eps_eff_bar RD_VARS=$INV RD_REGIMES=R0 RD_RT=400 RD_MT=100 RD_ALLQ="200 300 400" RD_SETS=base; RUN read1_home_supply
export RD_CERTS=eps_i,eps_tp,eps_pibar_au RD_VARS=$INV RD_REGIMES=R0,MCE RD_RT=200 RD_ALLQ= ; RUN read2_cost_of_capital
export RD_CERTS=eps_pQ_nm RD_VARS=$DWL RD_SETS="base;phr_old:au_alpha_ph_r=-0.1360440740202348"; RUN read3_cost_push
say "A3 READS END"
