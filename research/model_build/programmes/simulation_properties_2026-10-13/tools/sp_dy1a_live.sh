#!/bin/zsh
# sp_dy1a_live.sh -- ROW SP.DY1a (PREREG_SP_DY1a.md; R335) ON THE LIVE TREE after its clone: apply, pilot (from its LOG), blob = the clone's, export,
# recalibration + Check RC, the row read, the landing battery SPDY1AL1. The hand acts follow by hand. A STOP halts.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13; EV=$P/evidence/sp_dy1a/live; mkdir -p $EV
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$EV/live_chain.log; : > $LOG
stop() { echo "SP.DY1a LIVE: STOP -- $1 $(date '+%H:%M:%S')" >> $LOG; exit 1; }
cd $REPO
CLONE_BLOB=${1:?clone joint blob}
echo "SP.DY1a LIVE START $(date '+%H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)" >> $LOG
python3 $P/apply_SP_DY1a.py >> $LOG 2>&1 || stop "apply"
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "PILOT: ABORTED"
grep -q "PILOT GATE: ALL PASS" $EV/live_pilot.log || stop "the pilot log carries no ALL PASS"
B=$(git hash-object auspac/model/consumption_joint.mod); echo "live joint blob $B (clone $CLONE_BLOB)" >> $LOG; [ "$B" = "$CLONE_BLOB" ] || stop "live blob differs from the clone's"
grep -h "ROW SP.DY1a" $EV/live_pilot.log | sort -u | cut -c1-240 >> $LOG
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/live_export.log 2>&1; python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
zsh auspac/run_unconditional.sh 200 > $EV/live_recal.log 2>&1
python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "Check RC"
$M -batch "addpath('$P/tools'); sp_dy1a_read('$EV/read_live.txt', '$REPO/auspac')" > $EV/read_live.log 2>&1
grep "^eps_\|^W-\|^SP_DY1a WALLS" $EV/read_live.txt >> $LOG; grep -q "SP_DY1a WALLS: PASS" $EV/read_live.txt || stop "row walls"
echo "---- $(date '+%H:%M:%S') LANDING BATTERY SPDY1AL1 | swap $(sysctl -n vm.swapusage)" >> $LOG
zsh auspac/run_step_fast.sh SPDY1AL1 > $EV/live_battery_SPDY1AL1.log 2>&1
[ -f auspac/ledger/SPDY1AL1.done ] || stop "no SPDY1AL1.done"
grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY" auspac/ledger/SPDY1AL1.done | cut -c1-220 >> $LOG
echo "SP.DY1a LIVE END $(date '+%H:%M:%S')" >> $LOG
