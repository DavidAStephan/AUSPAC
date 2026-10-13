#!/bin/zsh
# sp_c_live.sh -- ROW SP.C (C1 v2 + C2 + v3) ON THE LIVE TREE after the clone battery SPCC2 read NO KILL on re-score (PREREG_SP_C1.md §7,
# register §1.-812). apply (three scripts) -> pilot (gate ALL PASS; joint blob = the clone's 24b23076) -> EXPORT the model object (BEFORE the PF
# leg: the sequencing fix, §1.-812) -> recalibration + Check RC -> landing battery SPCL1. The hand acts (C3) follow by hand. A STOP halts.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13; EV=$P/evidence/sp_c/live
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$EV/live_chain.log; : > $LOG
stop() { echo "SP.C LIVE: STOP -- $1 $(date '+%H:%M:%S')" >> $LOG; exit 1; }
cd $REPO
echo "SP.C LIVE START $(date '+%H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)" >> $LOG
for a in apply_SP_C1.py apply_SP_C2.py apply_SP_C1v3.py; do python3 $P/$a >> $LOG 2>&1 || stop "apply $a"; done
echo "---- $(date '+%H:%M:%S') PILOT (live)" >> $LOG
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "PILOT: ABORTED"
grep -h "^PILOT GATE" auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "pilot gate"
B=$(git hash-object auspac/model/consumption_joint.mod); echo "live joint blob $B (clone 24b23076597f)" >> $LOG; [[ $B == 24b23076597f* ]] || stop "live blob differs from the clone's"
grep -h "employment ROW SP.C1 v2\|supply ROW SP.C1" $EV/live_pilot.log | cut -c1-240 >> $LOG
echo "---- $(date '+%H:%M:%S') export the model object (BEFORE the PF leg)" >> $LOG
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/live_export.log 2>&1; python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
echo "---- $(date '+%H:%M:%S') recalibration (live) + Check RC" >> $LOG
zsh auspac/run_unconditional.sh 200 > $EV/live_recal.log 2>&1
python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "Check RC"
echo "---- $(date '+%H:%M:%S') LANDING BATTERY SPCL1 | swap $(sysctl -n vm.swapusage)" >> $LOG
zsh auspac/run_step_fast.sh SPCL1 > $EV/live_battery_SPCL1.log 2>&1
[ -f auspac/ledger/SPCL1.done ] || stop "no SPCL1.done"
grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY" auspac/ledger/SPCL1.done | cut -c1-220 >> $LOG
echo "SP.C LIVE END $(date '+%H:%M:%S')" >> $LOG
