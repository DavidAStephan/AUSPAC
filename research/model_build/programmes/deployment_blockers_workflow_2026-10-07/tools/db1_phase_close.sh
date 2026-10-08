#!/bin/zsh
# db1_phase_close.sh -- THE DB1 PHASE CLOSE (T3, auspac/BATTERY_TIERS.md §3-§4; register §1.-754/-757): on the record 8234b53d3a93 (DB1.4
# landed, DB5.6 closed disclosed), one MATLAB at a time, overnight-length (5-6 h):
#   (1) the RECORD-tier battery with BATTERY_TIER=close (run_step.sh DB1C1) -- moves Check SCN's record anchor to this token;
#   (2) the ten PHASE_* example reports (three band twins, seven optimal-control) on that record (Check SCN S3/S6/S8);
#   (3) the FULL comparator re-run (run_rerun_ir10.sh: every batch, three regimes), merge --only ir10_, overlays and summary regenerated;
#   (4) the guard sweep. Judge each leg by its own token/report, never the exit code.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
HERE=$REPO/research/comparators/comparator_overlays_2026-09-29; LOG=$DB/evidence/db1/phase_close_T3.log; : > "$LOG"
cd "$REPO"
echo "DB1 PHASE CLOSE (T3) START $(date '+%H:%M:%S') | model $(git hash-object auspac/model/consumption_joint.mod) | swap: $(sysctl -n vm.swapusage)" >> "$LOG"
echo "---- $(date '+%H:%M:%S') (1) record-tier battery DB1C1 (BATTERY_TIER=close)" >> "$LOG"
BATTERY_TIER=close zsh auspac/run_step.sh DB1C1 > "$DB/evidence/db1/phase_close_battery_DB1C1.log" 2>&1
for tok in auspac/ledger/DB1C1.done auspac/DB1C1.done; do [ -f $tok ] && { echo "token: $tok ($(date -r $tok '+%H:%M:%S'))" >> "$LOG"; grep -h "BATTERY TIER\|BATTERY KEY\|KILL\|SCOREBOARD:" $tok | head -6 >> "$LOG"; }; done
echo "---- $(date '+%H:%M:%S') (2) the ten PHASE_* example reports" >> "$LOG"
for s in $REPO/auspac/scenario/specs/PHASE_*.json; do n=$(basename $s .json); zsh auspac/scenario/run_scenario.sh $s > "$DB/evidence/db1/phase_close_example_$n.log" 2>&1; echo "[$(date '+%H:%M:%S')] $n: $(grep -h 'WALLS' "$DB/evidence/db1/phase_close_example_$n.log" | tail -1 | cut -c1-120)" >> "$LOG"; done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -1 | cut -c1-200 >> "$LOG"
echo "---- $(date '+%H:%M:%S') (3) the full comparator re-run (run_rerun_ir10.sh) | swap: $(sysctl -n vm.swapusage)" >> "$LOG"
zsh $HERE/run_rerun_ir10.sh > "$DB/evidence/db1/phase_close_comparator.log" 2>&1
grep -c "batch .* exit" "$DB/evidence/db1/phase_close_comparator.log" >> "$LOG"; grep -h "VERDICT OK" "$DB/evidence/db1/phase_close_comparator.log" | awk '{for(i=1;i<=NF;i++) if($i=="failed,") f+=$(i-1)} END{print "total failed rows across batches: " f+0}' >> "$LOG" 2>/dev/null
echo "EMPTY batches (DB9.2, §1.-767): $(grep -c 'VERDICT EMPTY' "$DB/evidence/db1/phase_close_comparator.log")" >> "$LOG"; grep -h "COMPARATOR CHAIN:" "$DB/evidence/db1/phase_close_comparator.log" >> "$LOG"
( cd $HERE && python3 merge_batches.py --only ir10_ > "$DB/evidence/db1/phase_close_merge.log" 2>&1 && python3 overlay_irfs.py > "$DB/evidence/db1/phase_close_overlays.log" 2>&1 && python3 summarise_overlays.py > "$DB/evidence/db1/phase_close_summary.log" 2>&1 ); tail -2 "$DB/evidence/db1/phase_close_merge.log" >> "$LOG"; tail -1 "$DB/evidence/db1/phase_close_overlays.log" >> "$LOG"; tail -1 "$DB/evidence/db1/phase_close_summary.log" >> "$LOG"
echo "---- $(date '+%H:%M:%S') (4) guard sweep" >> "$LOG"
zsh auspac/aux/run_guard_sweep.sh > "$DB/evidence/db1/phase_close_sweep.log" 2>&1; grep -c "PASS" "$DB/evidence/db1/phase_close_sweep.log" >> "$LOG"; grep -i "FAIL\|NOT MEASURED" "$DB/evidence/db1/phase_close_sweep.log" | cut -c1-160 >> "$LOG"
echo "DB1 PHASE CLOSE (T3) END $(date '+%H:%M:%S') | swap: $(sysctl -n vm.swapusage)" >> "$LOG"
