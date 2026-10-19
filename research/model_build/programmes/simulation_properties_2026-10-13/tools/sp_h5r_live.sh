#!/bin/zsh
# sp_h5r_live.sh -- ROW SP.H5R (R288: H5 with the accumulating A$ income objects at the equilibrium real rate; the live tree already carries H5) ON THE LIVE TREE after its
# clone (PREREG_SP_H5R.md; register §1.-924). apply -> pilot (gate ALL PASS; joint blob = the clone's) -> export (BEFORE the PF leg, §1.-812) -> recalibration
# + Check RC -> landing battery SPH5RL1. The hand acts follow by hand. A STOP halts.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13; EV=$P/evidence/sp_h5/live_h5r
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$EV/live_chain.log; : > $LOG
stop() { echo "SP.H5R LIVE: STOP -- $1 $(date '+%H:%M:%S')" >> $LOG; exit 1; }
cd $REPO
CLONE_BLOB=${1:?clone joint blob}
echo "SP.H5R LIVE START $(date '+%H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)" >> $LOG
python3 $P/apply_SP_H5R.py >> $LOG 2>&1 || stop "apply"
echo "---- $(date '+%H:%M:%S') PILOT (live)" >> $LOG
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "PILOT: ABORTED"
grep -h "^PILOT GATE" auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "pilot gate"
B=$(git hash-object auspac/model/consumption_joint.mod); echo "live joint blob $B (clone $CLONE_BLOB)" >> $LOG; [ "$B" = "$CLONE_BLOB" ] || stop "live blob differs from the clone's"
grep -h "^au_pcom_norm = \|^au_pcom_aud_norm = \|^au_gosm_y0 = " auspac/model/consumption_joint.mod >> $LOG
echo "---- $(date '+%H:%M:%S') export the model object (BEFORE the PF leg)" >> $LOG
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/live_export.log 2>&1; python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
echo "---- $(date '+%H:%M:%S') recalibration (live) + Check RC" >> $LOG
zsh auspac/run_unconditional.sh 200 > $EV/live_recal.log 2>&1
python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "Check RC"
echo "---- $(date '+%H:%M:%S') LANDING BATTERY SPH5RL1 | swap $(sysctl -n vm.swapusage)" >> $LOG
zsh auspac/run_step_fast.sh SPH5RL1 > $EV/live_battery_SPH5RL1.log 2>&1
[ -f auspac/ledger/SPH5RL1.done ] || stop "no SPH5RL1.done"
grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY" auspac/ledger/SPH5RL1.done | cut -c1-220 >> $LOG
echo "SP.H5R LIVE END $(date '+%H:%M:%S')" >> $LOG
