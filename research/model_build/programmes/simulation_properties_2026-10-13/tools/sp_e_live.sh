#!/bin/zsh
# sp_e_live.sh -- ROW SP.E (R226) ON THE LIVE TREE after the lean clone check (PREREG_SP_E.md §2;
# register §1.-827). apply -> pilot (gate ALL PASS; joint blob = the clone's 4bc31083) -> EXPORT the model object (BEFORE the PF
# leg: the sequencing fix, §1.-812) -> recalibration + Check RC -> landing battery SPEL1. The hand acts (C3) follow by hand. A STOP halts.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13; EV=$P/evidence/sp_e/live
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$EV/live_chain.log; : > $LOG
stop() { echo "SP.E LIVE: STOP -- $1 $(date '+%H:%M:%S')" >> $LOG; exit 1; }
cd $REPO
echo "SP.E LIVE START $(date '+%H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)" >> $LOG
for a in apply_SP_E.py; do python3 $P/$a >> $LOG 2>&1 || stop "apply $a"; done
echo "---- $(date '+%H:%M:%S') PILOT (live)" >> $LOG
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "PILOT: ABORTED"
grep -h "^PILOT GATE" auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "pilot gate"
B=$(git hash-object auspac/model/consumption_joint.mod); echo "live joint blob $B (clone 4bc310837426)" >> $LOG; [[ $B == 4bc310837426* ]] || stop "live blob differs from the clone's"
grep -h "au_consumption_tar_const" auspac/blocks/consumption_block_report.txt | cut -c1-240 >> $LOG
echo "---- $(date '+%H:%M:%S') export the model object (BEFORE the PF leg)" >> $LOG
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/live_export.log 2>&1; python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
echo "---- $(date '+%H:%M:%S') recalibration (live) + Check RC" >> $LOG
zsh auspac/run_unconditional.sh 200 > $EV/live_recal.log 2>&1
python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "Check RC"
echo "---- $(date '+%H:%M:%S') LANDING BATTERY SPEL1 | swap $(sysctl -n vm.swapusage)" >> $LOG
zsh auspac/run_step_fast.sh SPEL1 > $EV/live_battery_SPEL1.log 2>&1
[ -f auspac/ledger/SPEL1.done ] || stop "no SPEL1.done"
grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY" auspac/ledger/SPEL1.done | cut -c1-220 >> $LOG
echo "SP.E LIVE END $(date '+%H:%M:%S')" >> $LOG
