#!/bin/zsh
# db5_3_live.sh CLONE_BLOB -- ROW DB5.3 (R202) ON THE LIVE TREE after Tier 0 PASS in the clone (PREREG_DB5_3.md §2), db1_4b_live.sh's pattern:
# record copy -> apply -> pilot (STOP P1; the live joint blob must equal the clone's) -> recalibration + Check RC (STOP P4) -> T0 vs the
# record copy (C-Q1 again, after recalibration) -> mini (STOP P6) -> landing battery DB5L1 (D0-D5) -> guard sweep -> the seven landing
# examples -> the fuel arm on the landed model (the purpose exhibit) -> the comparator sentinel. A STOP halts with 'DB5.3 LIVE: STOP';
# the tree is NOT reverted by this script (a revert is a hand act).
set -u
CLONE_BLOB=$1
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07; EV=$DB/evidence/db5
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad; REC=$SCR/db5_3_record/auspac
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab; LOG=$EV/live_chain_db53.log; : > "$LOG"
stop() { echo "DB5.3 LIVE: STOP -- $1 $(date '+%H:%M:%S')" >> "$LOG"; exit 1; }
cd "$REPO"
echo "DB5.3 LIVE START $(date '+%H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | swap: $(sysctl -n vm.swapusage)" >> "$LOG"
rm -rf "$SCR/db5_3_record"; mkdir -p "$SCR/db5_3_record"; rsync -a --exclude "*.log" --exclude "ledger/" "$REPO/auspac/" "$REC/"; cp -R "$REPO/data" "$SCR/db5_3_record/data"; echo "record copy at $REC" >> "$LOG"
python3 "$DB/apply_DB5_3.py" >> "$LOG" 2>&1 || stop "apply"
echo "---- $(date '+%H:%M:%S') PILOT (live)" >> "$LOG"
$M -batch "run('auspac/run_pilot.m')" > "$EV/live_pilot_db53.log" 2>&1
grep -q "PILOT: ABORTED" "$EV/live_pilot_db53.log" && stop "P1 PILOT: ABORTED"
grep -h "PILOT GATE" auspac/gates/pilot_gate_report.txt >> "$LOG"; grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "P1 gate"
B=$(git hash-object auspac/model/consumption_joint.mod); echo "live joint blob: $B (clone $CLONE_BLOB)" >> "$LOG"; [ "$B" = "$CLONE_BLOB" ] || stop "live blob differs from the clone's"
echo "---- $(date '+%H:%M:%S') recalibration (live) + Check RC" >> "$LOG"
zsh auspac/run_unconditional.sh 200 > "$EV/live_recal_db53.log" 2>&1; grep -h "REBASE_YUP" "$EV/live_recal_db53.log" | tail -1 >> "$LOG"
python3 auspac/aux/check_rebase_calibration.py >> "$LOG" 2>&1 || stop "P4 Check RC"
echo "---- $(date '+%H:%M:%S') T0 read (record copy vs live, after recalibration)" >> "$LOG"
$M -batch "addpath('$DB/tools'); db5_3_t0('$REC', '$REPO/auspac', '$EV/t0_db5_3_live.txt', 'live tree after recalibration, vs the record copy')" > "$EV/live_t0_db53.log" 2>&1
grep -h "C-Q1\|baseline call\|EXPORT CONTROL" "$EV/t0_db5_3_live.txt" >> "$LOG"; grep -q "DB5.3 T0: DONE" "$EV/t0_db5_3_live.txt" || stop "T0 did not finish"
echo "---- $(date '+%H:%M:%S') mini (live)" >> "$LOG"
zsh auspac/run_mini.sh DB5_3 > "$EV/live_mini_db53.log" 2>&1
grep -h "LR NEUTRALITY PROBE\|ABSENT\|NOT SOLVED\|UNSOLVED" "$EV/live_mini_db53.log" | tail -3 >> "$LOG"; grep -h "FAIL" "$EV/live_mini_db53.log" | grep "^   " >> "$LOG"
grep -q "LR NEUTRALITY PROBE" "$EV/live_mini_db53.log" || stop "P6 mini did not finish"
echo "---- $(date '+%H:%M:%S') LANDING BATTERY DB5L1 | swap: $(sysctl -n vm.swapusage)" >> "$LOG"
zsh auspac/run_step_fast.sh DB5L1 > "$EV/live_battery_DB5L1.log" 2>&1
[ -f auspac/ledger/DB5L1.done ] || stop "P7 no DB5L1.done"
grep -h "KILL\|SCOREBOARD\|BATTERY TIER\|BATTERY KEY" auspac/ledger/DB5L1.done | head -8 >> "$LOG"
echo "---- $(date '+%H:%M:%S') guard sweep" >> "$LOG"
zsh auspac/aux/run_guard_sweep.sh > "$EV/live_sweep_db53.log" 2>&1; tail -12 "$EV/live_sweep_db53.log" >> "$LOG"
echo "---- $(date '+%H:%M:%S') the seven landing examples" >> "$LOG"
for s in $REPO/auspac/scenario/specs/EXAMPLE_*.json; do zsh auspac/scenario/run_scenario.sh $s > "$EV/live_example_$(basename $s .json).log" 2>&1; echo "$(basename $s): $(grep -h '^SCENARIO\|RUN FAILED\|REFUSED' "$EV/live_example_$(basename $s .json).log" | tail -1 | cut -c1-120)" >> "$LOG"; done
echo "---- $(date '+%H:%M:%S') the fuel arm on the landed model (purpose exhibit)" >> "$LOG"
( cd "$REPO/auspac/model" && IRP_ARM="comp:oil_10pct_8q_ruleoff" IRP_REGIMES="R0,HY,MCE" IRP_TAG="db53landed_fuel" $M -batch "addpath('$DYN'); dynare_config; addpath('$REPO/auspac/model'); addpath('$DB/tools'); ir_probe" > "$EV/fuel_landed_db53.log" 2>&1 )
python3 "$DB/tools/db5_3_fuel.py" db53landed_fuel db53live_fuel > "$EV/purpose_db53_landed.txt" 2>&1; grep -h "PURPOSE\|CONTROL\|NO-SHOCK" "$EV/purpose_db53_landed.txt" >> "$LOG"
echo "---- $(date '+%H:%M:%S') comparator sentinel DB5L1" >> "$LOG"
( cd research/comparators/comparator_overlays_2026-09-29 && zsh run_rerun_sentinel.sh DB5L1 > "$EV/live_sentinel_db53.log" 2>&1 && python3 sentinel_compare.py DB5L1 > "$EV/sentinel_compare_DB5L1.txt" 2>&1 ); tail -5 "$EV/sentinel_compare_DB5L1.txt" >> "$LOG" 2>&1
echo "DB5.3 LIVE END $(date '+%H:%M:%S') | swap: $(sysctl -n vm.swapusage)" >> "$LOG"
