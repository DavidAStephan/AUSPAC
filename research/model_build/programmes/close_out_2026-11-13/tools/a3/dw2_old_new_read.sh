#!/bin/zsh
# dw2_old_new_read.sh -- ROW DW2 (2026-11-19): the dwelling block's MCE paths after the exchange-rate and cost-push shocks, WITH the row (the live
# tree's generator and solve) and WITHOUT it (the two files of commit 0f8cc97ce put into the dev workspace only), on the same launch calibration.
# A READ in the dev workspace: why the appreciation arm's dwelling peak is LOWER with the row (+0.854 -> +0.825 in the class table) when the
# shock quarter's own effect goes the other way. The workspace's two files are put back at the end. Nothing in the live tree is written but evidence.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/dw2
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
cd $LIVE; source auspac/aux/auspac_env.sh
for f in auspac/model/consumption_joint.mod auspac/model/build_joint_mce.m auspac/model/pf_solve_auspac.m auspac/parity/rebase_calibration.txt; do
  cmp -s $LIVE/$f $WS/$f || { say "STOP: the workspace's $f is not the live one"; exit 1; }
done
DWL=AU_IH,AU_KH,AU_IH_O,AU_IH_TARGET,AU_IH_HAT,AU_DLN_PH,AU_PH_GAP,AU_PH_EQ,AU_HD_GAP,AU_I_GAP,AU_PI_GAP,AU_PIE_DW,AU_Y_GAP,AU_YER,AU_UC_TREND,PE_MCE_AU_IH,AU_HH_COR,AU_S_GAP
RUN() {
  ( cd $WS/auspac/model && env PF_SETUP_CACHE=1 RD_OUT=$EV/$1.csv RD_IMPULSES=$LIVE/auspac/probes/class_table_report.txt RD_CERTS=eps_s,eps_pQ_nm RD_VARS=$DWL RD_REGIMES=MCE RD_RT=200 RD_MT=100 RD_ALLQ= RD_SETS=base \
      caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools/a3'); addpath('../probes'); a3_reads" > $EV/$1.log 2>&1 )
  say "$1: $(grep -c 'A3 READS: DONE' $EV/$1.log) done | $(wc -l < $EV/$1.csv) csv lines"
}
RUN s_pq_new
git -C $LIVE show 0f8cc97ce:auspac/model/build_joint_mce.m > $WS/auspac/model/build_joint_mce.m
git -C $LIVE show 0f8cc97ce:auspac/model/pf_solve_auspac.m > $WS/auspac/model/pf_solve_auspac.m
grep -c AU_PIE_DW $WS/auspac/model/build_joint_mce.m $WS/auspac/model/pf_solve_auspac.m
RUN s_pq_old
cp $LIVE/auspac/model/build_joint_mce.m $WS/auspac/model/build_joint_mce.m; cp $LIVE/auspac/model/pf_solve_auspac.m $WS/auspac/model/pf_solve_auspac.m
say "workspace files put back: $(cmp -s $LIVE/auspac/model/build_joint_mce.m $WS/auspac/model/build_joint_mce.m && echo same) $(cmp -s $LIVE/auspac/model/pf_solve_auspac.m $WS/auspac/model/pf_solve_auspac.m && echo same)"
