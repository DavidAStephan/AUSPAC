#!/bin/zsh
# rv4_close.sh -- PROGRAMME RV phase close RV4 (T3; WORKFLOW_REVIEW_FIXES.md §7; under the principal's delegation of 2026-10-28 night): the PHASE examples on the live
# model (record RVFL1, e8eeaa56ced8), then the FULL comparator re-run, merged, summarised and overlaid; the close token RV4C1 is sealed BY CITATION after (R239).


REPO=/Users/davidstephan/Documents/AUSPAC; EV=$REPO/research/model_build/programmes/review_fixes_workflow_2026-10-27/evidence/rv4_close; LOG=$EV/close.log; : > $LOG
CMP=$REPO/research/comparators/comparator_overlays_2026-09-29
cd $REPO; echo "CLOSE START $(date '+%m-%d %H:%M:%S') | live blob $(git hash-object auspac/model/consumption_joint.mod) | $(python3 auspac/aux/battery_key.py | grep '^KEY')" >> $LOG
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1; python3 auspac/aux/check_sector_layer.py 2>&1 | tail -1 >> $LOG
for s in auspac/scenario/specs/PHASE_*.json auspac/scenario/specs/EXAMPLE_*.json; do n=$(basename $s .json); zsh auspac/scenario/run_scenario.sh $s > $EV/ex_$n.log 2>&1; echo "$n: $(grep -h '^SCENARIO\|^OPTIMAL CONTROL\|RUN FAILED\|REFUSED' $EV/ex_$n.log | tail -1 | cut -c1-140) $(date '+%H:%M')" >> $LOG; done
echo "---- $(date '+%H:%M:%S') FULL comparator re-run (run_rerun_ir10.sh)" >> $LOG
zsh $CMP/run_rerun_ir10.sh > $EV/comparator_rerun.log 2>&1; grep -h "COMPARATOR CHAIN" $EV/comparator_rerun.log >> $LOG
( cd $CMP && python3 merge_batches.py --only ir10_ > $EV/merge.log 2>&1 && python3 summarise_overlays.py > SUMMARY_peaks.md 2> $EV/summarise.log && python3 overlay_irfs.py > $EV/overlay.log 2>&1 ); echo "merge/summarise/overlay exit $? | $(tail -1 $EV/merge.log | cut -c1-120)" >> $LOG
echo "CLOSE END $(date '+%m-%d %H:%M:%S')" >> $LOG
