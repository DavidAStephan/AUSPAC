#!/bin/zsh
# rx_land2.sh (R411, §1.-1133: the D3 cell standing, a FRESH battery RXL2) -- row RX1 LANDED PROVISIONAL on the live tree (rulings R409/R410, register §1.-1131/-1132; PREREG_RX1.md + Addendum A), after the clone chain's Tier 0 bars PASS and
# the row screen: apply, pilot, joint-vs-clone, export, recalibration + Check RC, one landing battery RXL1 (the fwv_land.sh recipe). Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/rba_exchange_rate_2026-11-05
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; TAG=RXL2
EV=$P/evidence/rx1_land2; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "RX LAND: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "RX LAND START $(date '+%m-%d %H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
python3 $P/tools/apply_RX1.py --root $REPO --live >> $LOG 2>&1 || stop "apply_RX1"
python3 $P/tools/apply_R410.py --root $REPO --live >> $LOG 2>&1 || stop "apply_R410"   # R410 (§1.-1132): the W3E-R second plant
git diff --stat >> $LOG
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -h "ROW RX1" $EV/live_pilot.log | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "PILOT: ABORTED"
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "pilot gate"
say "live joint blob $(git hash-object auspac/model/consumption_joint.mod)"
diff <(sed 's://.*$::' auspac/model/consumption_joint.mod) <(sed 's://.*$::' /private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/rx/rx1_joint.mod) > $EV/joint_vs_clone.txt; say "joint vs clone, comments stripped: $(wc -l < $EV/joint_vs_clone.txt) diff lines"
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/live_export.log 2>&1; python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
zsh auspac/run_unconditional.sh 200 > $EV/live_recal.log 2>&1; python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "Check RC"
say "---- $(date '+%H:%M:%S') LANDING BATTERY $TAG"
zsh auspac/run_step_fast.sh $TAG > $EV/battery_$TAG.log 2>&1
[ -f auspac/ledger/$TAG.done ] || stop "no $TAG.done (read battery_$TAG.log)"
grep -h "BATTERY TIER\|THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY\|GUARD SWEEP" auspac/ledger/$TAG.done | cut -c1-240 >> $LOG
say "RX LAND END $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
