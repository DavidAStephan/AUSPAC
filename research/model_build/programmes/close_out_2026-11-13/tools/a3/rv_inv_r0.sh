#!/bin/zsh
# rv_inv_r0.sh -- THE INVESTIGATION RULING R468 ASKS FOR (2026-11-23): why does forward wall W3e fail with the wage slope of row WK? R0 reads only, on the
# LIVE joint model (nothing is written under auspac/): the response PATHS to the permanent +10 % commodity rise (the wall's own shock) under parameter
# overrides applied after the compile (shock_dump_probe's SD_SET; the launch calibration is not re-run, both paths carry the override).
#   usage: zsh rv_inv_r0.sh <label> [name=value,...]     -> evidence/a3/rv/inv_r0_<label>.txt
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/rv
LAB=$1; SET=${2:-}
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
cd $LIVE; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh; cd auspac/model
export SD_IMP=$LIVE/auspac/probes/class_table_report.txt SD_CERTS=eps_tot_perm SD_Q=${SD_Q:-4,12,20,40,80,120,200,300,400} SD_OUT=$EV/inv_r0_$LAB.txt SD_SET=$SET
export SD_VARS=${SD_VARS:-AU_U_GAP,AU_Y_GAP,AU_PI_GAP_TAR,AU_PIBAR,AU_I_GAP,AU_PV_I,AU_I10Y_GAP,AU_RKB_GAP,AU_S_GAP,AU_S_BAR,AU_HH_COR,AU_IB,AU_IH,AU_X,AU_M,AU_W,AU_PQ,AU_RW_L,AU_NFA_GDP,AU_KB_NM}
export SD_DIF=AU_U_GAP,AU_Y_GAP,AU_PI_GAP_TAR,AU_PIBAR,AU_PV_I,AU_I_GAP,AU_I10Y_GAP,AU_RKB_GAP,AU_S_GAP,AU_S_BAR,AU_RW_L,AU_NFA_GDP,AU_KB_NM
caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$LIVE/auspac'); addpath(auspac_paths('dynare')); addpath('$P/tools/a3'); shock_dump_probe" > $EV/inv_r0_$LAB.log 2>&1
grep -q "SHOCK DUMP: DONE" $EV/inv_r0_$LAB.log || { echo "$LAB: NOT MEASURED"; tail -5 $EV/inv_r0_$LAB.log | cut -c1-200; exit 1; }   # the token of THIS run's log, not of a report left on disk
echo "[$(date '+%H:%M:%S')] $LAB ($SET): $(head -1 $SD_OUT | cut -c1-170)"
