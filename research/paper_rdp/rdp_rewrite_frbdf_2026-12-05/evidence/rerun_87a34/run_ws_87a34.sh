#!/bin/zsh
# run_ws_87a34.sh <script name> [logname] -- the referee runs M1-M3 re-run on 87a34d84bad6 (rerun_87a34, 2026-12-14). A COPY of
# referee_runs/run_ws.sh with one change: the outputs (REF_OUT, the log, mat/) go to rerun_87a34/referee/, never over the 2026-12-07/08 files;
# the probe scripts themselves are read UNCHANGED from referee_runs/. ONE MATLAB session on the SCRATCH CLONE (REF_WS; no live file is written),
# CWD = <clone>/auspac/model, the script called by name. Judge by the script's 'REF Mx:' token.
HERE="$(cd "$(dirname "$0")" && pwd)"; LIVE=/Users/davidstephan/Documents/AUSPAC
PROBES=$LIVE/research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/referee_runs; OUT=$HERE/referee; mkdir -p $OUT/mat
WS=${REF_WS:?set REF_WS to the clone root}
case "$WS" in $LIVE*) echo "REF_WS may not be inside the repository"; exit 1;; esac
unset AUSPAC_ROOT; source $WS/auspac/aux/auspac_env.sh   # AUSPAC_ROOT = the clone
[ "$AUSPAC_ROOT" = "$WS" ] || { echo "AUSPAC_ROOT is $AUSPAC_ROOT, not the clone"; exit 1; }
export REF_OUT=$OUT REF_REPORT=$LIVE/auspac/probes/class_table_report.txt REF_PATHS=$LIVE/auspac/probes/class_table_paths.csv
cd $WS/auspac/model && caffeinate -ims "$AUSPAC_MATLAB" -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); addpath('$PROBES'); $1" > $OUT/${2:-$1}.log 2>&1
grep -h "^REF " $OUT/${2:-$1}.log | tail -5
