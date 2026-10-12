#!/bin/zsh
# ri_j_live.sh -- ROW RI.J ON THE LIVE TREE after the clone battery RIJC1 read NO KILL with every leg complete (PREREG_RI_J.md §3; ri_g_live.sh's
# pattern). apply -> pilot (gate ALL PASS; the joint blob equals the clone RI.J state copy 8c272d6b) -> Check RC -> landing
# battery RIJL1 -> guard sweep -> the landing examples -> the comparator sentinel. A STOP halts with 'RI.J LIVE: STOP'; no revert here (hand act).
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/remaining_items_2026-10-11; EV=$P/evidence/ri_j/live; mkdir -p $EV
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/rijc/RIJ
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab; LOG=$EV/live_chain.log; : > $LOG
stop() { echo "RI.J LIVE: STOP -- $1 $(date '+%H:%M:%S')" >> $LOG; exit 1; }
cd $REPO
echo "RI.J LIVE START $(date '+%H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)" >> $LOG
python3 $P/apply_RI_J.py >> $LOG 2>&1 || stop "apply"
echo "---- $(date '+%H:%M:%S') PILOT (live)" >> $LOG
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "PILOT: ABORTED"
grep -h "^PILOT GATE" auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "pilot gate"
B=$(git hash-object auspac/model/consumption_joint.mod); CB=$(git hash-object $C/auspac/model/consumption_joint.mod); echo "live joint blob $B (clone $CB)" >> $LOG; [ "$B" = "$CB" ] || stop "live blob differs from the clone's"
echo "---- $(date '+%H:%M:%S') recalibration (live) + Check RC" >> $LOG
zsh auspac/run_unconditional.sh 200 > $EV/live_recal.log 2>&1
python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "Check RC"
echo "battery key live $(python3 auspac/aux/battery_key.py --key) (clone RIJC1 2ad2b24e443b3e640619164d03ee5f18d794248f)" >> $LOG
echo "---- $(date '+%H:%M:%S') LANDING BATTERY RIJL1 | swap $(sysctl -n vm.swapusage)" >> $LOG
zsh auspac/run_step_fast.sh RIJL1 > $EV/live_battery_RIJL1.log 2>&1
[ -f auspac/ledger/RIJL1.done ] || stop "no RIJL1.done"
grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY" auspac/ledger/RIJL1.done | cut -c1-200 >> $LOG
grep -q "THREE-REGIME SCOREBOARD: NO KILL" auspac/ledger/RIJL1.done || stop "battery KILL"
echo "---- $(date '+%H:%M:%S') guard sweep" >> $LOG
zsh auspac/aux/run_guard_sweep.sh > $EV/live_sweep.log 2>&1; tail -1 $EV/live_sweep.log >> $LOG; grep "^  !" $EV/live_sweep.log | cut -c1-170 >> $LOG
echo "---- $(date '+%H:%M:%S') the landing examples" >> $LOG
for s in $REPO/auspac/scenario/specs/EXAMPLE_*.json; do n=$(basename $s .json); zsh auspac/scenario/run_scenario.sh $s > $EV/live_example_$n.log 2>&1; echo "$n: $(grep -h '^SCENARIO\|RUN FAILED\|REFUSED' $EV/live_example_$n.log | tail -1 | cut -c1-140)" >> $LOG; done
echo "---- $(date '+%H:%M:%S') comparator sentinel RIJL1" >> $LOG
( cd research/comparators/comparator_overlays_2026-09-29 && zsh run_rerun_sentinel.sh RIJL1 > $EV/live_sentinel.log 2>&1 && python3 sentinel_compare.py RIJL1 > $EV/sentinel_compare_RIJL1.txt 2>&1 ); tail -5 $EV/sentinel_compare_RIJL1.txt >> $LOG
echo "RI.J LIVE END $(date '+%H:%M:%S') | swap $(sysctl -n vm.swapusage)" >> $LOG
