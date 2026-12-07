#!/bin/zsh
# run_clone.sh <step> -- open item runs R2/R3/R1(a-remint): ONE MATLAB session at a time, in the SCRATCH CLONE only (runs/clone), never the live tree.
# Steps:  pilot <log>          the pipeline's own pilot (run_pilot.m: bridge -> mint -> blocks -> build_joint -> pilot gate), CWD = clone root
#         panel <tag> <orderm> dev_panel MCE (T = 100) for eps_i and eps_s, AUSPAC_REF_ORDERM=<0|1>, CWD = clone/auspac/model
# Judge each by its token (PILOT GATE / DEV PANEL: DONE), never the exit code.
set -u
H="$(cd "$(dirname "$0")" && pwd)"; C=$H/clone; LOGS=$H/logs; mkdir -p $LOGS
unset AUSPAC_ROOT; source $C/auspac/aux/auspac_env.sh   # AUSPAC_ROOT = the clone
[ "$AUSPAC_ROOT" = "$C" ] || { echo "AUSPAC_ROOT is $AUSPAC_ROOT, not the clone"; exit 1; }
case $1 in
  pilot)
    cd $C && caffeinate -dims "$AUSPAC_MATLAB" -batch "run('auspac/run_pilot.m')" > $LOGS/$2.log 2>&1
    grep -h "PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | tail -2; echo "clone joint $(git -C $C hash-object auspac/model/consumption_joint.mod)";;
  panel)
    cd $C/auspac/model && env AUSPAC_REF_ORDERM=$3 DEV_OUT=$LOGS/R3_$2.csv DEV_PATHS=$LOGS/R3_$2_paths.txt DEV_IMPULSES=$C/auspac/probes/class_table_report.txt \
      DEV_REGIMES=MCE DEV_MT=${R3_MT:-100} DEV_CERTS=eps_i,eps_s caffeinate -dims "$AUSPAC_MATLAB" -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > $LOGS/R3_$2.log 2>&1
    grep -h "DEV PANEL: DONE\|R3 ORDER-M\|Error\|error" $LOGS/R3_$2.log | head -20;;
  *) echo "unknown step"; exit 1;;
esac
