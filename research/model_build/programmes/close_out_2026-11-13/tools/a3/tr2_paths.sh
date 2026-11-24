#!/bin/zsh
# tr2_paths.sh -- BATCH TR2: the dev panel's R0 PATHS (DEV_PATHS, a fixed quarter grid) for the record joint and for the workspace pilot's candidate
# joint, so a peak statistic that changed sign can be read against its path. Workspace only; evidence/a3/tr2/paths_{record,variant}.txt.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/tr2
cd $LIVE; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
for v in record variant; do
  [ $v = record ] && cp $LIVE/auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod || cp $TR2_CAND $WS/auspac/model/consumption_joint.mod
  : > $EV/paths_$v.txt
  ( cd $WS/auspac/model && env PF_SETUP_CACHE=1 DEV_OUT=$WS/devcache/tr2_paths_$v.csv DEV_PATHS=$EV/paths_$v.txt DEV_IMPULSES=$LIVE/auspac/probes/class_table_report.txt DEV_REGIMES=R0 DEV_RT=200 DEV_MT=100 \
      DEV_CERTS=${TR2_CERTS:-eps_tot_perm,eps_i,eps_s,eps_g} $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > $EV/paths_$v.log 2>&1 )
  echo "$v: $(grep -c 'DEV PANEL: DONE' $EV/paths_$v.log) token; joint $(git hash-object $WS/auspac/model/consumption_joint.mod | cut -c1-12); $(grep -c . $EV/paths_$v.txt) path lines"
done
