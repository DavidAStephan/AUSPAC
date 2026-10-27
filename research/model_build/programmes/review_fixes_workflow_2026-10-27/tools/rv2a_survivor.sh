#!/bin/zsh
# rv2a_survivor.sh -- PROGRAMME RV batch A after RV2AL1's D0 KILL (overnight term 5): RV2.3 (the two-stock AU_KB identity) is attributed the
# NEW R0 row (bisect_d0.log: RV2.3 alone -0.050239, RV2.2 alone -0.049572, record -0.0496) and reverted; the survivor RV2.2 (US-block bridges)
# is RE-SCREENED in the clone, then landed live: revert RV2.3 -> pilot (blob = the clone's) -> export -> recal -> LANDING BATTERY RV2AL2 ->
# landing examples -> sector probe -> sweep. One MATLAB at a time; a STOP halts.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/review_fixes_workflow_2026-10-27
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/rv2a/AUSPAC
EV=$P/evidence/rv2a; LOG=$EV/survivor.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "RV2A SURVIVOR: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO; git show HEAD:auspac/probes/class_table_report.txt > $EV/record_class_table_1f2de835.txt
say "RV2A SURVIVOR START $(date '+%m-%d %H:%M:%S') | swap $(sysctl -n vm.swapusage)"
# ---- clone = record + RV2.2 only
cd $C; for f in financial.mod financial.m mining.mod mining.m; do cp $EV/bisect_both/$f auspac/blocks/$f; done
git checkout HEAD -- auspac/blocks/supply.mod auspac/gates/pilot_gate.m
grep -q "ROW RV2.3" auspac/blocks/supply.mod && stop "clone still carries RV2.3"; grep -q "ROW RV2.2" auspac/blocks/financial.mod || stop "clone lacks RV2.2"
SCREEN_RECORD_CT=$EV/record_class_table_1f2de835.txt zsh auspac/run_screen.sh RV22 > $EV/screen_rv22.log 2>&1
cat $EV/screen_rv22.log >> $LOG
grep -q "ROW SCREEN RV22: PASS" $EV/screen_rv22.log || stop "the RV2.2 re-screen did not PASS (read screen_rv22.log)"
CB=$(git hash-object auspac/model/consumption_joint.mod); say "clone (RV2.2 only) blob $CB"
# ---- live: revert RV2.3 only (RV2.2's four files stay as applied)
cd $REPO; git checkout HEAD -- auspac/blocks/supply.mod auspac/gates/pilot_gate.m
grep -q "ROW RV2.3" auspac/blocks/supply.mod && stop "live still carries RV2.3"; grep -q "ROW RV2.2" auspac/blocks/financial.mod || stop "live lacks RV2.2"
$M -batch "run('auspac/run_pilot.m')" > $EV/survivor_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/survivor_pilot.log && stop "live PILOT: ABORTED"
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "live pilot gate"
LB=$(git hash-object auspac/model/consumption_joint.mod); say "live joint blob $LB"; [[ $LB == $CB ]] || stop "live blob differs from the clone's"
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/survivor_export.log 2>&1; python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
zsh auspac/run_unconditional.sh 200 > $EV/survivor_recal.log 2>&1; python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "live Check RC"
git ls-files --error-unmatch auspac/ledger/RV2AL2.done > /dev/null 2>&1 && stop "tag RV2AL2 already tracked"
say "---- $(date '+%H:%M:%S') LANDING BATTERY RV2AL2 | swap $(sysctl -n vm.swapusage)"
zsh auspac/run_step_fast.sh RV2AL2 > $EV/battery_RV2AL2.log 2>&1
[ -f auspac/ledger/RV2AL2.done ] || stop "no RV2AL2.done (read battery_RV2AL2.log)"
grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY\|GUARD SWEEP" auspac/ledger/RV2AL2.done | cut -c1-240 >> $LOG
say "---- $(date '+%H:%M:%S') landing examples + sector probe"
for s in auspac/scenario/specs/EXAMPLE_*.json; do nm=$(python3 -c "import json;print(json.load(open('$s'))['name'])"); zsh auspac/scenario/run_scenario.sh $s > $EV/ex2_$nm.log 2>&1; say "$nm: $(head -1 auspac/scenario/out/$nm/report.txt | cut -c1-120)"; done
zsh auspac/run_sector_probe.sh > $EV/sector_probe2.log 2>&1; python3 auspac/aux/check_sector_layer.py >> $LOG 2>&1
zsh auspac/aux/run_guard_sweep.sh 2>&1 | tail -6 >> $LOG
say "RV2A SURVIVOR END $(date '+%m-%d %H:%M:%S')"
