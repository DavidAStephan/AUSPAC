#!/bin/zsh
# dw2_wdr_read.sh -- ROW DW2 (2026-11-19): the light battery DW2L1 printed a SIGN line on the MCE dwelling cell of the world-demand shock
# (+0.0341 @Q49 on the record, -0.0341 @Q20 with the row). A READ of that cell's whole path at the class table's horizon (T = 200), in the dev
# workspace on a copy of the live tree, to say whether the path moved or the largest-move statistic changed quarter between two near-equal extremes.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/dw2
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
cd $LIVE; source auspac/aux/auspac_env.sh
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
cmp -s $LIVE/auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod || { say "STOP: the workspace joint is not the live joint"; exit 1; }
export RD_CERTS=eps_wdr RD_VARS=AU_IH,AU_DLN_PH,AU_PH_GAP,AU_PI_GAP,AU_PIE_DW,AU_I_GAP,AU_Y_GAP,AU_UC_TREND RD_REGIMES=MCE RD_RT=200 RD_MT=200 RD_ALLQ= RD_SETS=base
( cd $WS/auspac/model && env PF_SETUP_CACHE=1 RD_OUT=$EV/wdr_mce_T200.csv RD_IMPULSES=$LIVE/auspac/probes/class_table_report.txt caffeinate -ims $AUSPAC_MATLAB -batch \
    "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools/a3'); addpath('../probes'); a3_reads" > $EV/wdr_mce_T200.log 2>&1 )
say "wdr read: $(grep -c 'A3 READS: DONE' $EV/wdr_mce_T200.log) done | $(wc -l < $EV/wdr_mce_T200.csv) csv lines"
