#!/bin/zsh
# sp_m8_live.sh -- ROWS SP.M8 + SP.LA1 + SP.L4 (PREREG_SP_M8.md, PREREG_SP_LA1.md, PREREG_SP_L4.md; R311-R314; one battery for the batch, R284; SP.M6R
# aborted, M6 closed as data) ON THE LIVE TREE after its clone (register §1.-961..-968). apply -> pilot (gate ALL PASS; joint blob = the clone's) -> export (BEFORE the PF leg, §1.-812) -> recalibration
# + Check RC -> landing battery SPM8L1. The hand acts follow by hand. A STOP halts.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13; EV=$P/evidence/sp_m8/live; mkdir -p $EV
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$EV/live_chain.log; : > $LOG
stop() { echo "SP.M8 LIVE: STOP -- $1 $(date '+%H:%M:%S')" >> $LOG; exit 1; }
cd $REPO
CLONE_BLOB=${1:?clone joint blob}
echo "SP.M8 LIVE START $(date '+%H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)" >> $LOG
python3 $P/apply_SP_M8.py >> $LOG 2>&1 || stop "apply M8"; python3 $P/apply_SP_LA1.py >> $LOG 2>&1 || stop "apply L1"; python3 $P/apply_SP_L4.py >> $LOG 2>&1 || stop "apply L4"
echo "---- $(date '+%H:%M:%S') PILOT (live)" >> $LOG
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "PILOT: ABORTED"
grep -h "^PILOT GATE" auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "pilot gate"
B=$(git hash-object auspac/model/consumption_joint.mod); echo "live joint blob $B (clone $CLONE_BLOB)" >> $LOG; [ "$B" = "$CLONE_BLOB" ] || stop "live blob differs from the clone's"
grep -h "ROW SP.M8\|ROW SP.LA1\|ROW SP.L4\|au_rkb_ar_L1   =\|au_ecm_pac_m " $EV/live_pilot.log | sort -u | cut -c1-260 >> $LOG
echo "---- $(date '+%H:%M:%S') export the model object (BEFORE the PF leg)" >> $LOG
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/live_export.log 2>&1; python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
echo "---- $(date '+%H:%M:%S') recalibration (live) + Check RC" >> $LOG
zsh auspac/run_unconditional.sh 200 > $EV/live_recal.log 2>&1
python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "Check RC"
echo "---- $(date '+%H:%M:%S') LANDING BATTERY SPM8L1 | swap $(sysctl -n vm.swapusage)" >> $LOG
zsh auspac/run_step_fast.sh SPM8L1 > $EV/live_battery_SPM8L1.log 2>&1
[ -f auspac/ledger/SPM8L1.done ] || stop "no SPM8L1.done"
grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY" auspac/ledger/SPM8L1.done | cut -c1-220 >> $LOG
echo "SP.M8 LIVE END $(date '+%H:%M:%S')" >> $LOG
