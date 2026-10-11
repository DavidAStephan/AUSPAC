#!/bin/zsh
# ri_h_close.sh -- ROW RI.H (programme RI phase close) on the final record (RIGL1, joint ddd53e54144d, Amendments 12-13): the db1_phase_close.sh legs
# unchanged, one MATLAB at a time, overnight-length (6-7 h):
#   (1) the RECORD-tier battery with BATTERY_TIER=close (run_step.sh RIHC1) -- moves Check SCN's record anchor to this token;
#   (2) the ten PHASE_* example reports (three band twins, seven optimal-control) on that record (Check SCN S3/S6/S8);
#   (3) the FULL comparator re-run (run_rerun_ir10.sh: every batch, three regimes), merge --only ir10_, overlays and summary regenerated;
#   (4) the guard sweep. Judge each leg by its own token/report, never the exit code.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/remaining_items_2026-10-11
HERE=$REPO/research/comparators/comparator_overlays_2026-09-29; LOG=$DB/evidence/ri_h/close_T3.log; : > "$LOG"
cd "$REPO"
echo "RI.H PHASE CLOSE START $(date '+%H:%M:%S') | model $(git hash-object auspac/model/consumption_joint.mod) | swap: $(sysctl -n vm.swapusage)" >> "$LOG"
echo "---- $(date '+%H:%M:%S') (1) record-tier battery RIHC1 (BATTERY_TIER=close)" >> "$LOG"
BATTERY_TIER=close zsh auspac/run_step.sh RIHC1 > "$DB/evidence/ri_h/close_battery_RIHC1.log" 2>&1
for tok in auspac/ledger/RIHC1.done auspac/RIHC1.done; do [ -f $tok ] && { echo "token: $tok ($(date -r $tok '+%H:%M:%S'))" >> "$LOG"; grep -h "BATTERY TIER\|BATTERY KEY\|KILL\|SCOREBOARD:" $tok | head -6 >> "$LOG"; }; done
echo "---- $(date '+%H:%M:%S') (2) the ten PHASE_* example reports" >> "$LOG"
for s in $REPO/auspac/scenario/specs/PHASE_*.json; do n=$(basename $s .json); zsh auspac/scenario/run_scenario.sh $s > "$DB/evidence/ri_h/close_example_$n.log" 2>&1; echo "[$(date '+%H:%M:%S')] $n: $(grep -h 'WALLS' "$DB/evidence/ri_h/close_example_$n.log" | tail -1 | cut -c1-120)" >> "$LOG"; done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -1 | cut -c1-200 >> "$LOG"
echo "---- $(date '+%H:%M:%S') (3) the full comparator re-run (run_rerun_ir10.sh) | swap: $(sysctl -n vm.swapusage)" >> "$LOG"
zsh $HERE/run_rerun_ir10.sh > "$DB/evidence/ri_h/close_comparator.log" 2>&1
grep -c "batch .* exit" "$DB/evidence/ri_h/close_comparator.log" >> "$LOG"; grep -h "VERDICT OK" "$DB/evidence/ri_h/close_comparator.log" | awk '{for(i=1;i<=NF;i++) if($i=="failed,") f+=$(i-1)} END{print "total failed rows across batches: " f+0}' >> "$LOG" 2>/dev/null
echo "EMPTY batches (DB9.2, §1.-767): $(grep -c 'VERDICT EMPTY' "$DB/evidence/ri_h/close_comparator.log")" >> "$LOG"; grep -h "COMPARATOR CHAIN:" "$DB/evidence/ri_h/close_comparator.log" >> "$LOG"
( cd $HERE && python3 merge_batches.py --only ir10_ > "$DB/evidence/ri_h/close_merge.log" 2>&1 && python3 overlay_irfs.py > "$DB/evidence/ri_h/close_overlays.log" 2>&1 && python3 summarise_overlays.py > "$DB/evidence/ri_h/close_summary.log" 2>&1 ); tail -2 "$DB/evidence/ri_h/close_merge.log" >> "$LOG"; tail -1 "$DB/evidence/ri_h/close_overlays.log" >> "$LOG"; tail -1 "$DB/evidence/ri_h/close_summary.log" >> "$LOG"
echo "---- $(date '+%H:%M:%S') (4) guard sweep" >> "$LOG"
zsh auspac/aux/run_guard_sweep.sh > "$DB/evidence/ri_h/close_sweep.log" 2>&1; grep -c "PASS" "$DB/evidence/ri_h/close_sweep.log" >> "$LOG"; grep -i "FAIL\|NOT MEASURED" "$DB/evidence/ri_h/close_sweep.log" | cut -c1-160 >> "$LOG"
echo "RI.H PHASE CLOSE END $(date '+%H:%M:%S') | swap: $(sysctl -n vm.swapusage)" >> "$LOG"
