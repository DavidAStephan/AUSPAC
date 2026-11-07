#!/bin/zsh
# isb_land.sh -- programme IS batch B (PREREG_ISB.md Addendum C, C5): rows IS6 + IS8 LANDED on the live tree after the clone chain's Tier 0 bars and the row screen PASS:
# apply --live, pilot + gate, joint-vs-clone, export, recalibration + Check RC, one landing battery (an UNUSED tag). The rx_land2.sh recipe. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/industry_setup_2026-11-06
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; TAG=${IS_TAG:-ISBL1}; CJ=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/353c7fe1-402e-4e17-b93f-70f561a67c68/scratchpad/isb2/AUSPAC/auspac/model/consumption_joint.mod
EV=$P/evidence/isb_land; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "ISB LAND: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "ISB LAND START $(date '+%m-%d %H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
python3 $P/tools/apply_ISB2.py --root $REPO >> $LOG 2>&1 || stop "apply_ISB2"
git diff --stat >> $LOG
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -h "ROW IS\|CHECK C" $EV/live_pilot.log | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "PILOT: ABORTED"
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "pilot gate"
say "live joint blob $(git hash-object auspac/model/consumption_joint.mod)"
diff <(sed 's://.*$::' auspac/model/consumption_joint.mod) <(sed 's://.*$::' $CJ) > $EV/joint_vs_clone.txt; say "joint vs clone, comments stripped: $(wc -l < $EV/joint_vs_clone.txt) diff lines"
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/live_export.log 2>&1; python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
zsh auspac/run_unconditional.sh 200 > $EV/live_recal.log 2>&1; python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "Check RC"
say "---- $(date '+%H:%M:%S') LANDING BATTERY $TAG"
zsh auspac/run_step_fast.sh $TAG > $EV/battery_$TAG.log 2>&1
[ -f auspac/ledger/$TAG.done ] || stop "no $TAG.done (read battery_$TAG.log)"
grep -h "BATTERY TIER\|THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY\|GUARD SWEEP" auspac/ledger/$TAG.done | cut -c1-240 >> $LOG
say "ISB LAND END $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
