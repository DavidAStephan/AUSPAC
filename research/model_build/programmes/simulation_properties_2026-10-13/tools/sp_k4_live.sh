#!/bin/zsh
# sp_j_live.sh -- ROW SP.K4 (R242-R246) ON THE LIVE TREE after the lean clone check + T=300 re-judgement (PREREG_SP_K4.md;
# register §1.-859/-860). apply -> pilot (gate ALL PASS; joint blob = the clone's f1b47f881a56) -> EXPORT the model object (BEFORE the PF
# leg: the sequencing fix, §1.-812) -> recalibration + Check RC -> landing battery SPK4L1. The hand acts (C3) follow by hand. A STOP halts.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13; EV=$P/evidence/sp_k/live
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$EV/live_chain.log; : > $LOG
stop() { echo "SP.K4 LIVE: STOP -- $1 $(date '+%H:%M:%S')" >> $LOG; exit 1; }
cd $REPO
echo "SP.K4 LIVE START $(date '+%H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)" >> $LOG
for a in apply_SP_K4.py; do python3 $P/$a >> $LOG 2>&1 || stop "apply $a"; done
echo "---- $(date '+%H:%M:%S') PILOT (live)" >> $LOG
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "PILOT: ABORTED"
grep -h "^PILOT GATE" auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "pilot gate"
B=$(git hash-object auspac/model/consumption_joint.mod); echo "live joint blob $B (clone f1b47f881a56)" >> $LOG; [[ $B == f1b47f881a56* ]] || stop "live blob differs from the clone's"
grep -h "au_binv_df" auspac/blocks/business_inv_block_report.txt | head -3 | cut -c1-240 >> $LOG
echo "---- $(date '+%H:%M:%S') export the model object (BEFORE the PF leg)" >> $LOG
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/live_export.log 2>&1; python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
echo "---- $(date '+%H:%M:%S') recalibration (live) + Check RC" >> $LOG
zsh auspac/run_unconditional.sh 200 > $EV/live_recal.log 2>&1
python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "Check RC"
echo "---- $(date '+%H:%M:%S') LANDING BATTERY SPK4L1 | swap $(sysctl -n vm.swapusage)" >> $LOG
zsh auspac/run_step_fast.sh SPK4L1 > $EV/live_battery_SPK4L1.log 2>&1
[ -f auspac/ledger/SPK4L1.done ] || stop "no SPK4L1.done"
grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY" auspac/ledger/SPK4L1.done | cut -c1-220 >> $LOG
echo "SP.K4 LIVE END $(date '+%H:%M:%S')" >> $LOG
