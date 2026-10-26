#!/bin/zsh
# sp_close5.sh -- the SP phase close SPMC3 after SP.DY1a + SP.LD2a + SP.LD3a (provisional, under the principal's delegation of 2026-10-25 night): the ten PHASE examples on the live model (Check SCN
# S3/S6/S8), then the FULL comparator re-run owed at a phase close (BATTERY_TIERS.md §4; DB9.2; not run at SPJC1), merged, summarised and overlaid.
# The close token is sealed afterwards BY CITATION (seal_phase_close.py, R239) if the live key still equals SPLD3AL1's. One MATLAB at a time; judge by tokens.
REPO=/Users/davidstephan/Documents/AUSPAC; EV=$REPO/research/model_build/programmes/simulation_properties_2026-10-13/evidence/sp_close5; LOG=$EV/close.log; : > $LOG
CMP=$REPO/research/comparators/comparator_overlays_2026-09-29
cd $REPO; echo "CLOSE START $(date '+%m-%d %H:%M:%S') | live blob $(git hash-object auspac/model/consumption_joint.mod) | $(python3 auspac/aux/battery_key.py | grep '^KEY')" >> $LOG
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1; python3 auspac/aux/check_sector_layer.py 2>&1 | tail -1 >> $LOG
for s in auspac/scenario/specs/PHASE_*.json auspac/scenario/specs/EXAMPLE_*.json; do n=$(basename $s .json); zsh auspac/scenario/run_scenario.sh $s > $EV/ex_$n.log 2>&1; echo "$n: $(grep -h '^SCENARIO\|^OPTIMAL CONTROL\|RUN FAILED\|REFUSED' $EV/ex_$n.log | tail -1 | cut -c1-140) $(date '+%H:%M')" >> $LOG; done
echo "---- $(date '+%H:%M:%S') FULL comparator re-run (run_rerun_ir10.sh)" >> $LOG
zsh $CMP/run_rerun_ir10.sh > $EV/comparator_rerun.log 2>&1; grep -h "COMPARATOR CHAIN" $EV/comparator_rerun.log >> $LOG
( cd $CMP && python3 merge_batches.py --only ir10_ > $EV/merge.log 2>&1 && python3 summarise_overlays.py > SUMMARY_peaks.md 2> $EV/summarise.log && python3 overlay_irfs.py > $EV/overlay.log 2>&1 ); echo "merge/summarise/overlay exit $? | $(tail -1 $EV/merge.log | cut -c1-120)" >> $LOG
echo "CLOSE END $(date '+%m-%d %H:%M:%S')" >> $LOG
