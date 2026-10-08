#!/bin/zsh
# db1_4b_live_resume.sh -- resumes db1_4b_live.sh from the T0 read after the record copy gained its sibling data/ (the first run
# stopped at 07:19:57: auspac_baseline reads ../data/io_bridge_coefficients.csv). The pilot, Check MJ, recalibration and Check RC above stand.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad; REC=$SCR/db1_4b_record/auspac
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$DB/evidence/db1/live_chain_b.log
stop() { echo "DB1.4b LIVE: STOP -- $1 $(date '+%H:%M:%S')" >> "$LOG"; exit 1; }
cd "$REPO"
LOG=$DB/evidence/db1/live_chain_b.log; echo "---- RESUME $(date '+%H:%M:%S') from the T0 read (record copy now $REC with sibling data/)" >> "$LOG"
echo "---- $(date '+%H:%M:%S') T0 read (record copy vs live, after recalibration)" >> "$LOG"
$M -batch "addpath('$DB/tools'); db1_4_t0('$REC', '$REPO/auspac', '$DB/evidence/db1/t0_db1_4b_live.txt', 'live tree after recalibration, vs the record copy')" > "$DB/evidence/db1/live_t0_b.log" 2>&1
grep "C-Q1:" "$DB/evidence/db1/t0_db1_4b_live.txt" >> "$LOG"; grep -q "DB1.4 T0: DONE" "$DB/evidence/db1/t0_db1_4b_live.txt" || stop "T0 did not finish"
echo "---- $(date '+%H:%M:%S') mini (live)" >> "$LOG"
zsh auspac/run_mini.sh DB1_4b > "$DB/evidence/db1/live_mini_b.log" 2>&1
grep -h "LR NEUTRALITY PROBE\|ABSENT\|NOT SOLVED\|UNSOLVED" "$DB/evidence/db1/live_mini_b.log" | tail -3 >> "$LOG"; grep -h "FAIL" "$DB/evidence/db1/live_mini_b.log" | grep "^   " >> "$LOG"
grep -q "LR NEUTRALITY PROBE" "$DB/evidence/db1/live_mini_b.log" || stop "P6 mini did not finish"
echo "---- $(date '+%H:%M:%S') LANDING BATTERY DB1L1 | swap: $(sysctl -n vm.swapusage)" >> "$LOG"
zsh auspac/run_step_fast.sh DB1L1 > "$DB/evidence/db1/live_battery_DB1L1.log" 2>&1
[ -f auspac/ledger/DB1L1.done ] || stop "P7 no DB1L1.done"
grep -h "KILL\|SCOREBOARD\|BATTERY TIER\|BATTERY KEY" auspac/ledger/DB1L1.done | head -8 >> "$LOG"
echo "---- $(date '+%H:%M:%S') guard sweep" >> "$LOG"
zsh auspac/aux/run_guard_sweep.sh > "$DB/evidence/db1/live_sweep_b.log" 2>&1; tail -3 "$DB/evidence/db1/live_sweep_b.log" >> "$LOG"
echo "---- $(date '+%H:%M:%S') the six landing examples" >> "$LOG"
for s in $REPO/auspac/scenario/specs/EXAMPLE_*.json; do zsh auspac/scenario/run_scenario.sh $s > "$DB/evidence/db1/live_example_$(basename $s .json).log" 2>&1; echo "$(basename $s): $(grep -h 'C-EQ\|C-CT\|WALLS' "$DB/evidence/db1/live_example_$(basename $s .json).log" | tail -2 | tr '\n' ' ')" >> "$LOG"; done
echo "---- $(date '+%H:%M:%S') comparator sentinel DB1L1" >> "$LOG"
( cd research/comparators/comparator_overlays_2026-09-29 && zsh run_rerun_sentinel.sh DB1L1 > "$DB/evidence/db1/live_sentinel_b.log" 2>&1 && python3 sentinel_compare.py DB1L1 > "$DB/evidence/db1/sentinel_compare_DB1L1.txt" 2>&1 ); tail -5 "$DB/evidence/db1/sentinel_compare_DB1L1.txt" >> "$LOG"
echo "DB1.4b LIVE END $(date '+%H:%M:%S') | swap: $(sysctl -n vm.swapusage)" >> "$LOG"
