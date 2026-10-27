#!/bin/zsh
# rv2a_live.sh -- PROGRAMME RV batch A WITHOUT RV1.3 (the screen's W3E-R control did not fire with it; bisected): live apply --no-rv13 ->
# pilot (blob = the clone's) -> export -> recalibration -> LANDING BATTERY RV2AL1 -> landing examples -> sector probe -> sweep. A STOP halts.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/review_fixes_workflow_2026-10-27
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/rv2a/AUSPAC
EV=$P/evidence/rv2a; LOG=$EV/live.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "RV2A LIVE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
CB=$(git hash-object $C/auspac/model/consumption_joint.mod)
say "RV2A LIVE START $(date '+%m-%d %H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | clone blob $CB | swap $(sysctl -n vm.swapusage)"
python3 $P/apply_RV2A.py --root $REPO/auspac --no-rv13 >> $LOG 2>&1 || stop "live apply"
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "live PILOT: ABORTED"
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "live pilot gate"
LB=$(git hash-object auspac/model/consumption_joint.mod); say "live joint blob $LB"; [[ $LB == $CB ]] || stop "live blob differs from the clone's"
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/live_export.log 2>&1; python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
zsh auspac/run_unconditional.sh 200 > $EV/live_recal.log 2>&1; python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "live Check RC"
say "---- $(date '+%H:%M:%S') LANDING BATTERY RV2AL1 | swap $(sysctl -n vm.swapusage)"
zsh auspac/run_step_fast.sh RV2AL1 > $EV/battery_RV2AL1.log 2>&1
[ -f auspac/ledger/RV2AL1.done ] || stop "no RV2AL1.done (read battery_RV2AL1.log)"
grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY\|GUARD SWEEP" auspac/ledger/RV2AL1.done | cut -c1-240 >> $LOG
say "---- $(date '+%H:%M:%S') landing examples + sector probe"
for s in auspac/scenario/specs/EXAMPLE_*.json; do nm=$(python3 -c "import json;print(json.load(open('$s'))['name'])"); zsh auspac/scenario/run_scenario.sh $s > $EV/ex_$nm.log 2>&1; say "$nm: $(head -1 auspac/scenario/out/$nm/report.txt | cut -c1-120)"; done
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1; python3 auspac/aux/check_sector_layer.py >> $LOG 2>&1
zsh auspac/aux/run_guard_sweep.sh 2>&1 | tail -6 >> $LOG
say "RV2A LIVE END $(date '+%m-%d %H:%M:%S')"
