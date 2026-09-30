#!/bin/zsh
# run_scenario.sh <spec.json> -- the dd-form model's scenario tool (row DH6.1) and its optimal-control runner (§1.-712). Refuses (C-STAMP) when the rebase calibration is STALE
# against the live model (Check RC) or the class table is older than the compiled model (trap 43), then runs scenario_run.m.
# SCN_DEV=1 skips ONLY the class-table stamp (tool development); such a report reads "SCENARIO <name>: DEV RUN" and never satisfies Check SCN.
# Judge the run by the first line of dd_twin/scenario/out/<name>/report.txt, never by the exit code (MATLAB segfaults at teardown).
set -u; caffeinate -i -w $$ &
cd "$(dirname "$0")/../.."
SPEC=$1; [ -f "$SPEC" ] || { echo "run_scenario: no spec $SPEC"; exit 2; }
python3 dd_twin/aux/check_rebase_calibration.py > /dev/null || { echo "run_scenario C-STAMP: REFUSED -- Check RC fails (calibration stale); run zsh dd_twin/run_unconditional.sh 200"; exit 3; }
# C-STAMP part 2 (content, not mtime -- register §1.-697, 2026-09-29): the class table must have scored THIS model. It records the model
# it scored (P5: "mod_sha1 entry=<12> exit=<12>"); an mtime test refused a class table of the identical model after a revert rewrote
# the file with the same bytes.
CT_SHA=$(sed -n 's/.*P5 PASS -- mod_sha1 entry=\([0-9a-f]*\) exit=\([0-9a-f]*\).*/\2/p' dd_twin/probes/class_table_report.txt | head -1)
LIVE_SHA=$(git hash-object dd_twin/model/consumption_joint.mod | cut -c1-12)
[ -z "${SCN_DEV:-}" ] && [ "$CT_SHA" != "$LIVE_SHA" ] && { echo "run_scenario C-STAMP: REFUSED -- class_table_report.txt scored model ${CT_SHA:-<none>}, the live consumption_joint.mod is $LIVE_SHA; the C-EQ/C-CT ties cannot be read"; exit 3; }
# A spec with "tool": "optcontrol" is an OPTIMAL-CONTROL run (optcontrol_run.m, register §1.-712), under the same C-STAMP.
TOOL=$(python3 -c "import json; print(json.load(open('$SPEC')).get('tool', 'scenario'))")
RUNNER=scenario_run; [ "$TOOL" = optcontrol ] && RUNNER=optcontrol_run
N=$(python3 -c "import json,sys; print(json.load(open('$SPEC'))['name'])"); REP=dd_twin/scenario/out/$N/report.txt
# C-FRESH (register §1.-712): the verdict printed below must be THIS run's. A run that crashed leaves the previous report on disk, and a
# closing `head -1` of it once read as WALLS PASS for three runs that had all failed. The full MATLAB log is kept for the error.
T0=$( [ -f "$REP" ] && stat -f %m "$REP" || echo 0 ); LOG=${TMPDIR:-/tmp}/run_scenario_$N.log
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('dd_twin/scenario'); $RUNNER('$SPEC')" > "$LOG" 2>&1
grep -E "^SCENARIO|^OPTIMAL CONTROL|^Error in" "$LOG" | head -5
T1=$( [ -f "$REP" ] && stat -f %m "$REP" || echo 0 )
[ "$T1" -gt "$T0" ] || { echo "run_scenario C-FRESH: RUN FAILED -- $REP was not rewritten; the error is above the segfault dump in $LOG"; exit 4; }
head -1 "$REP"
