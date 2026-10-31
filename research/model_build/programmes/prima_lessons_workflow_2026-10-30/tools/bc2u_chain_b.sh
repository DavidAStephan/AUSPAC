#!/bin/zsh
# bc2u_chain_b.sh -- row BC2.U PART B, under R394 + R395 (register §1.-1098, the principal: "approve both"): live apply, pilot, export, recalibration, LANDING BATTERY BCUL1,
# landing examples, sector probe, comparator sentinel, sweep. Derived from rvx2_chain.sh's live half. A STOP halts. Judge by tokens. The clone's candidate blob must reproduce.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/prima_lessons_workflow_2026-10-30
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; TAG=BCUL1; CB=3c8f01f2de49f6c5557826f6306b7770c284949a
EV=$P/evidence/bc2u_row; LOG=$EV/chain_b.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "BC2U CHAIN B: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "BC2U CHAIN B START $(date '+%m-%d %H:%M:%S') | live blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
python3 $P/apply_BC2U.py --root $REPO/auspac >> $LOG 2>&1 || stop "live apply BC2.U"
python3 $P/apply_R394_R395.py --root $REPO/auspac >> $LOG 2>&1 || stop "live apply R394/R395"
python3 auspac/aux/check_lr_neutrality.py --selftest 2>&1 | tail -1 >> $LOG
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "live PILOT: ABORTED"
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "live pilot gate"
LB=$(git hash-object auspac/model/consumption_joint.mod); say "live joint blob $LB"; [[ $LB == $CB ]] || stop "live blob differs from the clone's"
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/live_export.log 2>&1; python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
zsh auspac/run_unconditional.sh 200 > $EV/live_recal.log 2>&1; python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "live Check RC"
python3 auspac/aux/check_unread_params.py >> $LOG 2>&1
say "---- $(date '+%H:%M:%S') LANDING BATTERY $TAG | swap $(sysctl -n vm.swapusage)"
zsh auspac/run_step_fast.sh $TAG > $EV/battery_$TAG.log 2>&1
[ -f auspac/ledger/$TAG.done ] || stop "no $TAG.done (read battery_$TAG.log)"
grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY\|GUARD SWEEP" auspac/ledger/$TAG.done | cut -c1-240 >> $LOG
grep -q "THREE-REGIME SCOREBOARD: NO KILL" auspac/ledger/$TAG.done || stop "$TAG is not NO KILL (read every D-row)"
say "---- $(date '+%H:%M:%S') landing examples + sector probe"
for s in auspac/scenario/specs/EXAMPLE_*.json; do zsh auspac/scenario/run_scenario.sh $s > $EV/ex_$(basename $s .json).log 2>&1; head -1 auspac/scenario/out/$(python3 -c "import json,sys;print(json.load(open('$s'))['name'])")/report.txt | cut -c1-140 >> $LOG; done
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1; python3 auspac/aux/check_sector_layer.py >> $LOG 2>&1
say "---- $(date '+%H:%M:%S') comparator sentinel $TAG"
zsh research/comparators/comparator_overlays_2026-09-29/run_rerun_sentinel.sh $TAG > $EV/sentinel.log 2>&1
python3 research/comparators/comparator_overlays_2026-09-29/sentinel_compare.py $TAG > $EV/sentinel_compare.txt 2>&1; tail -5 $EV/sentinel_compare.txt >> $LOG
zsh auspac/aux/run_guard_sweep.sh > $EV/guard_sweep.txt 2>&1; grep '!\|GUARD SWEEP' $EV/guard_sweep.txt >> $LOG
say "BC2U CHAIN B END $(date '+%m-%d %H:%M:%S')"
