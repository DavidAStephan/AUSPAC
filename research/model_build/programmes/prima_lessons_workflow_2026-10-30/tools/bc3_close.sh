#!/bin/zsh
# bc3_close.sh -- Programme BC phase close BC3 (T3, BATTERY_TIERS.md §3), one MATLAB at a time, overnight-length. The model is the RVXL3
# record (0b951ee2b478; BC1.1 changed policy.m's parameterisation only, so the identity key moved and a citation seal is impossible):
#   (1) the close-tier battery BCC1 (BATTERY_TIER=close run_step_fast.sh) -- moves Check SCN's record anchor;
#   (2) the landing examples and the ten PHASE_* reports (Check SCN S3/S6/S8: the PHASE reports carry the current disclosure count);
#   (3) the sector probe; (4) the FULL comparator re-run (run_rerun_ir10.sh), merge, overlays, summary, Glance export;
#   (5) the guard sweep. Judge each leg by its own token/report, never the exit code.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/prima_lessons_workflow_2026-10-30
HERE=$REPO/research/comparators/comparator_overlays_2026-09-29; EV=$P/evidence/bc3; mkdir -p $EV; LOG=$EV/close.log; : > $LOG; TAG=BCC1
cd $REPO
say() { echo "$*" >> $LOG; }
git ls-files auspac/ledger | grep -q "$TAG" && { say "STOP: tag $TAG used"; exit 1; }
say "BC3 CLOSE START $(date '+%m-%d %H:%M:%S') | model $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
say "---- $(date '+%H:%M:%S') (1) close-tier battery $TAG"
BATTERY_TIER=close zsh auspac/run_step_fast.sh $TAG > $EV/battery_$TAG.log 2>&1
if [ -f auspac/ledger/$TAG.done ]; then grep -h "BATTERY TIER\|BATTERY KEY\|THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|GUARD SWEEP" auspac/ledger/$TAG.done | cut -c1-240 >> $LOG; else say "NO $TAG.done (read battery_$TAG.log)"; fi
grep -q "THREE-REGIME SCOREBOARD: NO KILL" auspac/ledger/$TAG.done 2>/dev/null || { say "BC3 CLOSE: STOP -- $TAG is not NO KILL"; exit 1; }
say "BLOB after battery: $(git hash-object auspac/model/consumption_joint.mod)"
say "---- $(date '+%H:%M:%S') (2) landing + PHASE example reports"
for s in auspac/scenario/specs/EXAMPLE_*.json auspac/scenario/specs/PHASE_*.json; do n=$(basename $s .json); zsh auspac/scenario/run_scenario.sh $s > $EV/ex_$n.log 2>&1; say "[$(date '+%H:%M:%S')] $n: $(head -1 auspac/scenario/out/$(python3 -c "import json;print(json.load(open('$s'))['name'])")/report.txt 2>/dev/null | cut -c1-120)"; done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -1 | cut -c1-200 >> $LOG
say "---- $(date '+%H:%M:%S') (3) sector probe"
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1; python3 auspac/aux/check_sector_layer.py >> $LOG 2>&1
say "---- $(date '+%H:%M:%S') (4) full comparator re-run | swap $(sysctl -n vm.swapusage)"
zsh $HERE/run_rerun_ir10.sh > $EV/comparator.log 2>&1
grep -h "VERDICT OK" $EV/comparator.log | awk '{for(i=1;i<=NF;i++) if($i=="failed,") f+=$(i-1)} END{print "total failed rows across batches: " f+0}' >> $LOG
say "EMPTY batches: $(grep -c 'VERDICT EMPTY' $EV/comparator.log)"; grep -h "COMPARATOR CHAIN:" $EV/comparator.log >> $LOG
( cd $HERE && python3 merge_batches.py --only ir10_ > $EV/merge.log 2>&1 && python3 overlay_irfs.py > $EV/overlays.log 2>&1 && python3 summarise_overlays.py > $EV/summary.log 2>&1 && python3 glance_irfs.py > $EV/glance.log 2>&1 ); say "merge/overlays/summary/glance exit $?"; tail -2 $EV/glance.log >> $LOG
say "---- $(date '+%H:%M:%S') (5) guard sweep"
zsh auspac/aux/run_guard_sweep.sh > $EV/sweep.txt 2>&1; grep '!\|GUARD SWEEP' $EV/sweep.txt | cut -c1-200 >> $LOG
say "BC3 CLOSE END $(date '+%m-%d %H:%M:%S') | swap $(sysctl -n vm.swapusage)"
