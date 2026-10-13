#!/bin/zsh
# sp_c_followups.sh -- SP.C hand acts that need MATLAB, after SPCL1: the sector probe (Check SEC), the eight landing examples (Check SCN),
# the comparator sentinel SPCL1. One MATLAB at a time. Judge by tokens.
REPO=/Users/davidstephan/Documents/AUSPAC; EV=$REPO/research/model_build/programmes/simulation_properties_2026-10-13/evidence/sp_c/live; LOG=$EV/followups.log; : > $LOG
cd $REPO; echo "FOLLOWUPS START $(date '+%H:%M:%S')" >> $LOG
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1; python3 auspac/aux/check_sector_layer.py 2>&1 | tail -1 >> $LOG
for s in auspac/scenario/specs/EXAMPLE_*.json; do n=$(basename $s .json); zsh auspac/scenario/run_scenario.sh $s > $EV/example_$n.log 2>&1; echo "$n: $(grep -h '^SCENARIO\|RUN FAILED\|REFUSED' $EV/example_$n.log | tail -1 | cut -c1-140)" >> $LOG; done
( cd research/comparators/comparator_overlays_2026-09-29 && zsh run_rerun_sentinel.sh SPCL1 > $EV/sentinel.log 2>&1 && python3 sentinel_compare.py SPCL1 > $EV/sentinel_compare_SPCL1.txt 2>&1 ); tail -2 $EV/sentinel_compare_SPCL1.txt >> $LOG
echo "FOLLOWUPS END $(date '+%H:%M:%S')" >> $LOG
