#!/bin/zsh
# dw1_live.sh CLONE_BLOB -- ROW DW1 ON THE LIVE TREE after the clone passed (db5_3_live.sh's pattern): record copy -> apply -> pilot (STOP P1;
# the live joint blob must equal the clone's) -> recalibration + Check RC (STOP P4) -> T0B vs the record copy (C-Q1 STOP) -> mini (STOP P6)
# -> landing battery DW1L1 (D0-D5) -> guard sweep -> the landing examples -> the fuel arm on the landed model (purpose exhibit) -> the
# comparator sentinel. A STOP halts with 'DW1 LIVE: STOP'; the tree is NOT reverted by this script (a revert is a hand act).
set -u
CLONE_BLOB=$1
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07; EV=$DB/evidence/dw1
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad; REC=$SCR/dw1_record/auspac
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab; LOG=$EV/live_chain.log; : > "$LOG"
stop() { echo "DW1 LIVE: STOP -- $1 $(date '+%H:%M:%S')" >> "$LOG"; exit 1; }
cd "$REPO"
echo "DW1 LIVE START $(date '+%H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | swap: $(sysctl -n vm.swapusage)" >> "$LOG"
rm -rf "$SCR/dw1_record"; mkdir -p "$SCR/dw1_record"; rsync -a --exclude "*.log" --exclude "ledger/" --exclude "scenario/out/" "$REPO/auspac/" "$REC/"; cp -R "$REPO/data" "$SCR/dw1_record/data"; echo "record copy at $REC" >> "$LOG"
python3 "$DB/apply_DW1.py" >> "$LOG" 2>&1 || stop "apply"
echo "---- $(date '+%H:%M:%S') PILOT (live)" >> "$LOG"
$M -batch "run('auspac/run_pilot.m')" > "$EV/live_pilot.log" 2>&1
grep -q "PILOT: ABORTED" "$EV/live_pilot.log" && stop "P1 PILOT: ABORTED"
grep -h "PILOT GATE" auspac/gates/pilot_gate_report.txt >> "$LOG"; grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "P1 gate"
B=$(git hash-object auspac/model/consumption_joint.mod); echo "live joint blob: $B (clone $CLONE_BLOB)" >> "$LOG"; [ "$B" = "$CLONE_BLOB" ] || stop "live blob differs from the clone's"
echo "---- $(date '+%H:%M:%S') recalibration (live) + Check RC" >> "$LOG"
zsh auspac/run_unconditional.sh 200 > "$EV/live_recal.log" 2>&1; grep -h "REBASE_YUP" "$EV/live_recal.log" | tail -1 >> "$LOG"
python3 auspac/aux/check_rebase_calibration.py >> "$LOG" 2>&1 || stop "P4 Check RC"
echo "---- $(date '+%H:%M:%S') T0B (record copy vs live, after recalibration)" >> "$LOG"
$M -batch "addpath('$DB/tools'); dw1_t0b('$REC', '$REPO/auspac', '$EV/t0b_live.txt', 'live tree after recalibration, vs the record copy')" > "$EV/live_t0b.log" 2>&1
grep -h "C-Q1\|trough" "$EV/t0b_live.txt" >> "$LOG"; grep -q "DW1 T0B: DONE" "$EV/t0b_live.txt" || stop "T0B did not finish"
grep -q "C-Q1 verdict: PASS" "$EV/t0b_live.txt" || stop "C-Q1 after recalibration"
echo "---- $(date '+%H:%M:%S') mini (live)" >> "$LOG"
zsh auspac/run_mini.sh DW1 > "$EV/live_mini.log" 2>&1
grep -h "LR NEUTRALITY PROBE\|ABSENT\|NOT SOLVED\|UNSOLVED" "$EV/live_mini.log" | tail -3 >> "$LOG"; grep -h "FAIL" "$EV/live_mini.log" | grep "^   " >> "$LOG"
grep -q "LR NEUTRALITY PROBE" "$EV/live_mini.log" || stop "P6 mini did not finish"
echo "---- $(date '+%H:%M:%S') LANDING BATTERY DW1L1 | swap: $(sysctl -n vm.swapusage)" >> "$LOG"
zsh auspac/run_step_fast.sh DW1L1 > "$EV/live_battery_DW1L1.log" 2>&1
[ -f auspac/ledger/DW1L1.done ] || stop "P7 no DW1L1.done"
grep -h "KILL\|SCOREBOARD\|BATTERY TIER\|BATTERY KEY" auspac/ledger/DW1L1.done | head -8 >> "$LOG"
echo "---- $(date '+%H:%M:%S') guard sweep" >> "$LOG"
zsh auspac/aux/run_guard_sweep.sh > "$EV/live_sweep.log" 2>&1; tail -3 "$EV/live_sweep.log" >> "$LOG"
echo "---- $(date '+%H:%M:%S') the landing examples" >> "$LOG"
for s in $REPO/auspac/scenario/specs/EXAMPLE_*.json; do zsh auspac/scenario/run_scenario.sh $s > "$EV/live_example_$(basename $s .json).log" 2>&1; echo "$(basename $s): $(grep -h '^SCENARIO\|RUN FAILED\|REFUSED' "$EV/live_example_$(basename $s .json).log" | tail -1 | cut -c1-120)" >> "$LOG"; done
echo "---- $(date '+%H:%M:%S') the fuel arm on the landed model (purpose exhibit, R0/HY/MCE)" >> "$LOG"
( cd "$REPO/auspac/model" && IRP_ARM="comp:oil_10pct_8q_ruleoff" IRP_REGIMES="R0,HY,MCE" IRP_TAG="dw1landed_fuel" $M -batch "addpath('$DYN'); dynare_config; addpath('$REPO/auspac/model'); addpath('$DB/tools'); ir_probe" > "$EV/live_fuel.log" 2>&1 )
tail -1 "$DB/evidence/probe/dw1landed_fuel/STAMP.txt" >> "$LOG"
echo "---- $(date '+%H:%M:%S') comparator sentinel DW1L1" >> "$LOG"
( cd research/comparators/comparator_overlays_2026-09-29 && zsh run_rerun_sentinel.sh DW1L1 > "$EV/live_sentinel.log" 2>&1 && python3 sentinel_compare.py DW1L1 > "$EV/sentinel_compare_DW1L1.txt" 2>&1 ); tail -5 "$EV/sentinel_compare_DW1L1.txt" >> "$LOG" 2>/dev/null
echo "DW1 LIVE END $(date '+%H:%M:%S') | swap: $(sysctl -n vm.swapusage)" >> "$LOG"
