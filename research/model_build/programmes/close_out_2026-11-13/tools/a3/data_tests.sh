#!/bin/zsh
# data_tests.sh [name ...] -- programme A3: the data tests of the five groups, one MATLAB at a time (about a minute each). With no argument
# runs all. Reports go to evidence/a3/<name>.txt (written by each script), consoles to evidence/a3/<name>.log. Judge by the DONE token.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13; T=$P/tools/a3; E=$P/evidence/a3; mkdir -p $E
cd $REPO; source auspac/aux/auspac_env.sh; WS=${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}
pgrep -f MATLAB_R2026a > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
ALL=(fiscal_ig_t0 inv_stock_t0 cl_hours_rw_t0 cl_consumption_t0 pr_import_deflator_t0 pr_gst_t0 tr_exports_t0)
[ $# -gt 0 ] && ALL=("$@")
for n in $ALL; do
  if [ $n = cl_consumption_t0 ]; then   # wants CWD = the dev workspace's auspac/model on the RECORD joint
    rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $WS/auspac/
    ( cd $WS/auspac/model && caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); addpath('$T'); $n" > $E/$n.log 2>&1 )
  else
    ( cd auspac/blocks && caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$T'); $n" > $E/$n.log 2>&1 )
  fi
  echo "[$(date '+%H:%M:%S')] $n: $(grep -v '^$' $E/$n.log | grep -v 'Abnormal\|MATLAB is exiting\|^ *$' | tail -1 | cut -c1-200)"
done
