#!/bin/zsh
# run_scenario.sh <spec.json> -- the dd-form model's scenario tool (row DH6.1). Refuses (C-STAMP) when the rebase calibration is STALE
# against the live model (Check RC) or the class table is older than the compiled model (trap 43), then runs scenario_run.m.
# SCN_DEV=1 skips ONLY the class-table stamp (tool development); such a report reads "SCENARIO <name>: DEV RUN" and never satisfies Check SCN.
# Judge the run by the first line of dd_twin/scenario/out/<name>/report.txt, never by the exit code (MATLAB segfaults at teardown).
set -u; caffeinate -i -w $$ &
cd "$(dirname "$0")/../.."
SPEC=$1; [ -f "$SPEC" ] || { echo "run_scenario: no spec $SPEC"; exit 2; }
python3 dd_twin/aux/check_rebase_calibration.py > /dev/null || { echo "run_scenario C-STAMP: REFUSED -- Check RC fails (calibration stale); run zsh dd_twin/run_unconditional.sh 200"; exit 3; }
[ -z "${SCN_DEV:-}" ] && [ dd_twin/probes/class_table_report.txt -ot dd_twin/model/consumption_joint.mod ] && { echo "run_scenario C-STAMP: REFUSED -- class_table_report.txt is older than consumption_joint.mod; the C-EQ tie cannot be read"; exit 3; }
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('dd_twin/scenario'); scenario_run('$SPEC')" 2>&1 | grep -E "^SCENARIO|Error" 
N=$(python3 -c "import json,sys; print(json.load(open('$SPEC'))['name'])"); head -1 dd_twin/scenario/out/$N/report.txt
