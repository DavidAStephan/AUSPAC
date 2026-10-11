#!/bin/zsh
# ri_b_live.sh -- ROW RI.B ON THE LIVE TREE after the clone battery RIBC3 read NO KILL with every leg complete (PREREG_RI_B.md §3; dw1_live.sh's
# pattern). apply -> pilot (gate ALL PASS; R0 blob unchanged) -> forward build, both files byte-identical to the clone's -> Check RC -> landing
# battery RIBL1 -> guard sweep -> the landing examples -> the comparator sentinel. A STOP halts with 'RI.B LIVE: STOP'; no revert here (hand act).
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/remaining_items_2026-10-11; EV=$P/evidence/ri_b/live; mkdir -p $EV
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/ribc/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab; LOG=$EV/live_chain.log; : > $LOG
stop() { echo "RI.B LIVE: STOP -- $1 $(date '+%H:%M:%S')" >> $LOG; exit 1; }
cd $REPO
echo "RI.B LIVE START $(date '+%H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)" >> $LOG
python3 $P/apply_RI_B.py >> $LOG 2>&1 || stop "apply"
echo "---- $(date '+%H:%M:%S') PILOT (live)" >> $LOG
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "PILOT: ABORTED"
grep -h "^PILOT GATE" auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "pilot gate"
B=$(git hash-object auspac/model/consumption_joint.mod); echo "live R0 blob $B" >> $LOG; [[ $B == 56c8b9d48061* ]] || stop "R0 blob moved"
( cd auspac/model && $M -batch "addpath('$DYN'); i1 = build_joint_mce(); i2 = build_joint_mce(struct('mode','hybrid','fin',true)); disp('RIB FORWARD BUILT')" > $EV/live_build_fwd.log 2>&1 )
grep -q "RIB FORWARD BUILT" $EV/live_build_fwd.log || stop "forward build"
for R in mce hyb; do cmp -s auspac/model/consumption_joint_$R.mod $C/auspac/model/consumption_joint_$R.mod && echo "C1 live $R == clone: true" >> $LOG || stop "live $R differs from the clone's"; done
python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "Check RC"
echo "battery key live $(python3 auspac/aux/battery_key.py --key) (clone RIBC3 42b703455615fed6871e9d33b973d948d2e88f65)" >> $LOG
echo "---- $(date '+%H:%M:%S') LANDING BATTERY RIBL1 | swap $(sysctl -n vm.swapusage)" >> $LOG
zsh auspac/run_step_fast.sh RIBL1 > $EV/live_battery_RIBL1.log 2>&1
[ -f auspac/ledger/RIBL1.done ] || stop "no RIBL1.done"
grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY" auspac/ledger/RIBL1.done | cut -c1-200 >> $LOG
grep -q "THREE-REGIME SCOREBOARD: NO KILL" auspac/ledger/RIBL1.done || stop "battery KILL"
echo "---- $(date '+%H:%M:%S') guard sweep" >> $LOG
zsh auspac/aux/run_guard_sweep.sh > $EV/live_sweep.log 2>&1; tail -1 $EV/live_sweep.log >> $LOG; grep "^  !" $EV/live_sweep.log | cut -c1-170 >> $LOG
echo "---- $(date '+%H:%M:%S') the landing examples" >> $LOG
for s in $REPO/auspac/scenario/specs/EXAMPLE_*.json; do n=$(basename $s .json); zsh auspac/scenario/run_scenario.sh $s > $EV/live_example_$n.log 2>&1; echo "$n: $(grep -h '^SCENARIO\|RUN FAILED\|REFUSED' $EV/live_example_$n.log | tail -1 | cut -c1-140)" >> $LOG; done
echo "---- $(date '+%H:%M:%S') comparator sentinel RIBL1" >> $LOG
( cd research/comparators/comparator_overlays_2026-09-29 && zsh run_rerun_sentinel.sh RIBL1 > $EV/live_sentinel.log 2>&1 && python3 sentinel_compare.py RIBL1 > $EV/sentinel_compare_RIBL1.txt 2>&1 ); tail -5 $EV/sentinel_compare_RIBL1.txt >> $LOG
echo "RI.B LIVE END $(date '+%H:%M:%S') | swap $(sysctl -n vm.swapusage)" >> $LOG
