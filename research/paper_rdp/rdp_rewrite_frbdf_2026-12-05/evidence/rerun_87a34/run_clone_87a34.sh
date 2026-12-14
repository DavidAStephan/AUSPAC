#!/bin/zsh
# run_clone_87a34.sh <step> ... -- the clone steps of the 87a34d84bad6 re-run (rerun_87a34, 2026-12-14). A COPY of open_items/runs/run_clone.sh
# with three changes: the clone is RR_CLONE (a scratch clone under ~/AUSPAC_rerun87/, made by rerun_chain.sh's mk_clone), the logs go to
# RR_LOGS, and a 'pfgates' step is added (the perfect-foresight gate set, run_pf_gates_only.m, as row BV3's bv3_ws_read.sh ran it).
# ONE MATLAB session at a time, in the SCRATCH CLONE only, never the live tree.
# Steps:  pilot <log>             the pipeline's own pilot (run_pilot.m: bridge -> mint -> blocks -> build_joint -> pilot gate), CWD = clone root
#         panel <tag> <orderm>    dev_panel MCE (T = 100) for eps_i and eps_s, AUSPAC_REF_ORDERM=<0|1>, CWD = clone/auspac/model
#         pfgates <log>           run_pf_gates_only.m (PF_SETUP_CACHE=1), CWD = clone root; the report is clone/auspac/gates/pf_gates_auspac_report.txt
# Judge each by its token (PILOT GATE / PILOT: ABORTED, DEV PANEL: DONE, the report's final 'PF GATES (auspac' line), never the exit code.
set -u
C=${RR_CLONE:?set RR_CLONE to the scratch clone root}; LOGS=${RR_LOGS:?set RR_LOGS}; mkdir -p $LOGS
case "$C" in /Users/davidstephan/Documents/AUSPAC*) echo "RR_CLONE may not be inside the repository"; exit 1;; esac
unset AUSPAC_ROOT; source $C/auspac/aux/auspac_env.sh   # AUSPAC_ROOT = the clone
[ "$AUSPAC_ROOT" = "$C" ] || { echo "AUSPAC_ROOT is $AUSPAC_ROOT, not the clone"; exit 1; }
case $1 in
  pilot)
    rm -f $C/auspac/gates/pilot_gate_report.txt   # only this pilot's report can pass
    ( cd $C && caffeinate -ims "$AUSPAC_MATLAB" -batch "run('auspac/run_pilot.m')" > $LOGS/$2.log 2>&1 )
    grep -h "PILOT GATE" $C/auspac/gates/pilot_gate_report.txt 2>/dev/null | tail -2; grep -h "PILOT: ABORTED" $LOGS/$2.log | head -2
    echo "clone joint $(git hash-object $C/auspac/model/consumption_joint.mod)";;
  panel)
    ( cd $C/auspac/model && env AUSPAC_REF_ORDERM=$3 DEV_OUT=$LOGS/R3_$2.csv DEV_PATHS=$LOGS/R3_$2_paths.txt DEV_IMPULSES=$C/auspac/probes/class_table_report.txt \
      DEV_REGIMES=MCE DEV_MT=${R3_MT:-100} DEV_CERTS=eps_i,eps_s caffeinate -ims "$AUSPAC_MATLAB" -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); dev_panel" > $LOGS/R3_$2.log 2>&1 )
    grep -h "DEV PANEL: DONE\|R3 ORDER-M\|Error\|error" $LOGS/R3_$2.log | head -20;;
  pfgates)
    rm -f $C/auspac/gates/pf_gates_auspac_report.txt
    ( cd $C && env PF_SETUP_CACHE=1 caffeinate -ims "$AUSPAC_MATLAB" -batch "run('auspac/probes/run_pf_gates_only.m')" > $LOGS/$2.log 2>&1 )
    grep -h "^PF GATES (auspac\|WALL W1 \|WALL W2 \|WALL W3e" $C/auspac/gates/pf_gates_auspac_report.txt 2>/dev/null | cut -c1-200;;
  *) echo "unknown step"; exit 1;;
esac
