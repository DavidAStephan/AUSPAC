#!/bin/zsh
# run_ws.sh <script name> [logname] -- referee runs (2026-12-07): ONE MATLAB session on the SCRATCH CLONE of the tree (no file of the live tree is
# written), CWD = <clone>/auspac/model, the probe folder (this folder) on the path, the script called by name. Judge by the script's token.
HERE="$(cd "$(dirname "$0")" && pwd)"; LIVE=/Users/davidstephan/Documents/AUSPAC
WS=${REF_WS:?set REF_WS to the clone root}
source $WS/auspac/aux/auspac_env.sh   # AUSPAC_ROOT = the clone
export REF_OUT=$HERE REF_REPORT=$LIVE/auspac/probes/class_table_report.txt REF_PATHS=$LIVE/auspac/probes/class_table_paths.csv
cd $WS/auspac/model && caffeinate -ims "$AUSPAC_MATLAB" -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); addpath('$HERE'); $1" > $HERE/${2:-$1}.log 2>&1
grep -h "^REF " $HERE/${2:-$1}.log | tail -5
