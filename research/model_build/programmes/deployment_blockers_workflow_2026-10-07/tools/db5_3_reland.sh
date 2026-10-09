#!/bin/zsh
# db5_3_reland.sh -- R203 (register §1.-775): DB5.3 RE-LANDED on the live tree (the identical change; the killed row now in the R143 family):
# apply -> pilot (STOP P1; blob must equal 77c2f1ad, the killed battery's model) -> recalibration + Check RC (STOP P4) -> landing battery DB5L2
# (D0-D5; the revert restored the record's reports, so they are regenerated on the landed model) -> guard sweep. Hand acts follow by hand.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07; EV=$DB/evidence/db5
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$EV/reland_chain_db53.log; : > "$LOG"; WANT=77c2f1ad926877221eadcebe3f44e65c5fc63d2f
stop() { echo "DB5.3 RELAND: STOP -- $1 $(date '+%H:%M:%S')" >> "$LOG"; exit 1; }
cd "$REPO"
echo "DB5.3 RELAND START $(date '+%H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | swap: $(sysctl -n vm.swapusage)" >> "$LOG"
python3 "$DB/apply_DB5_3.py" >> "$LOG" 2>&1 || stop "apply"
echo "---- $(date '+%H:%M:%S') PILOT" >> "$LOG"
$M -batch "run('auspac/run_pilot.m')" > "$EV/reland_pilot_db53.log" 2>&1
grep -q "PILOT: ABORTED" "$EV/reland_pilot_db53.log" && stop "P1 PILOT: ABORTED"
grep -h "PILOT GATE" auspac/gates/pilot_gate_report.txt >> "$LOG"; grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "P1 gate"
B=$(git hash-object auspac/model/consumption_joint.mod); echo "live joint blob: $B (want $WANT)" >> "$LOG"; [ "$B" = "$WANT" ] || stop "blob differs from the killed battery's model"
echo "---- $(date '+%H:%M:%S') recalibration + Check RC" >> "$LOG"
zsh auspac/run_unconditional.sh 200 > "$EV/reland_recal_db53.log" 2>&1
python3 auspac/aux/check_rebase_calibration.py >> "$LOG" 2>&1 || stop "P4 Check RC"
echo "---- $(date '+%H:%M:%S') LANDING BATTERY DB5L2 | swap: $(sysctl -n vm.swapusage)" >> "$LOG"
zsh auspac/run_step_fast.sh DB5L2 > "$EV/reland_battery_DB5L2.log" 2>&1
[ -f auspac/ledger/DB5L2.done ] || stop "P7 no DB5L2.done"
grep -h "THREE-REGIME SCOREBOARD:\|D0:\|D1:\|D3:\|D5:\|NEW FAILURE\|R96 FAMILY" auspac/ledger/DB5L2.done | head -10 | cut -c1-230 >> "$LOG"
echo "---- $(date '+%H:%M:%S') guard sweep" >> "$LOG"
zsh auspac/aux/run_guard_sweep.sh > "$EV/reland_sweep_db53.log" 2>&1; grep "^  !\|GUARD SWEEP" "$EV/reland_sweep_db53.log" | cut -c1-200 >> "$LOG"
echo "DB5.3 RELAND END $(date '+%H:%M:%S')" >> "$LOG"
