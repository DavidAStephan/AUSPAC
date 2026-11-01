#!/bin/zsh
# ioc2_chain_b.sh -- row IOC2 PART B (R397, PREREG_IOC2.md; the screen passed): live apply, pilot, export, recalibration, LANDING BATTERY IOCL1, landing examples, sector probe, comparator sentinel, sweep. A STOP halts. Judge by tokens. The clone's candidate blob must reproduce.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/io_closure_workflow_2026-11-01
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; TAG=IOCL1; CB=734af4b5aa6bdd93fea075edeb8189d7f1b655eb
EV=$P/evidence/ioc2; LOG=$EV/chain_b.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "IOC2 CHAIN B: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "IOC2 CHAIN B START $(date '+%m-%d %H:%M:%S') | live blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
python3 $P/apply_IOC2.py --root $REPO/auspac >> $LOG 2>&1 || stop "live apply IOC2"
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
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1; python3 auspac/aux/check_sector_layer.py >> $LOG 2>&1; python3 auspac/aux/check_io_account.py --report >> $LOG 2>&1
say "---- $(date '+%H:%M:%S') comparator sentinel $TAG"
zsh research/comparators/comparator_overlays_2026-09-29/run_rerun_sentinel.sh $TAG > $EV/sentinel.log 2>&1
python3 research/comparators/comparator_overlays_2026-09-29/sentinel_compare.py $TAG > $EV/sentinel_compare.txt 2>&1; tail -5 $EV/sentinel_compare.txt >> $LOG
zsh auspac/aux/run_guard_sweep.sh > $EV/guard_sweep.txt 2>&1; grep '!\|GUARD SWEEP' $EV/guard_sweep.txt >> $LOG
say "IOC2 CHAIN B END $(date '+%m-%d %H:%M:%S')"
