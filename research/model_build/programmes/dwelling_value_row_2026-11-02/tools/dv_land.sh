#!/bin/zsh
# dv_land.sh -- row DV (R403, PREREG.md Addendum A): live apply, pilot, export, recalibration, LANDING BATTERY DVL1, landing examples, sector and account checks, sentinel, sweep. A STOP halts. Judge each leg by its own token.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/dwelling_value_row_2026-11-02; HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; TAG=DVL1; CB=43d1771b820a893a75dda24622978c90bdb5a6d0
EV=$P/evidence/land; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "DV LAND: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "DV LAND START $(date '+%m-%d %H:%M:%S') | live blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
python3 $P/apply_DV.py --root $REPO/auspac >> $LOG 2>&1 || stop "live apply"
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
grep -h "BATTERY TIER\|THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY\|GUARD SWEEP" auspac/ledger/$TAG.done | cut -c1-240 >> $LOG
grep -q "THREE-REGIME SCOREBOARD: NO KILL" auspac/ledger/$TAG.done || stop "$TAG is not NO KILL (read every D-row)"
say "BLOB after battery: $(git hash-object auspac/model/consumption_joint.mod)"
say "---- $(date '+%H:%M:%S') landing examples"
for s in auspac/scenario/specs/EXAMPLE_*.json; do n=$(basename $s .json); zsh auspac/scenario/run_scenario.sh $s > $EV/ex_$n.log 2>&1; say "[$(date '+%H:%M:%S')] $n: $(head -1 auspac/scenario/out/$(python3 -c "import json;print(json.load(open('$s'))['name'])")/report.txt | cut -c1-120)"; done
say "---- $(date '+%H:%M:%S') sector probe, account"
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1; python3 auspac/aux/check_sector_layer.py >> $LOG 2>&1; python3 auspac/aux/check_io_account.py --report >> $LOG 2>&1
say "---- $(date '+%H:%M:%S') comparator sentinel $TAG"
zsh $HERE/run_rerun_sentinel.sh $TAG > $EV/sentinel.log 2>&1
python3 $HERE/sentinel_compare.py $TAG > $EV/sentinel_compare.txt 2>&1; tail -4 $EV/sentinel_compare.txt >> $LOG
say "---- $(date '+%H:%M:%S') guard sweep"
zsh auspac/aux/run_guard_sweep.sh > $EV/guard_sweep.txt 2>&1; grep '!\|GUARD SWEEP' $EV/guard_sweep.txt | cut -c1-200 >> $LOG
say "DV LAND END $(date '+%m-%d %H:%M:%S') | swap $(sysctl -n vm.swapusage)"
