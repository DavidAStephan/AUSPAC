#!/bin/zsh
# sp_ld5a_exhibits.sh -- the batch landing's MATLAB hand acts after SPLD5AL1 (one MATLAB at a time): the sector probe (Check SEC), the eight landing
# examples (Check SCN S3), the comparator sentinel (BATTERY_TIERS.md §4). Each report judged by its own token, not the exit code.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; EV=$REPO/research/model_build/programmes/simulation_properties_2026-10-13/evidence/sp_ld5a/live; LOG=$EV/exhibits.log; : > $LOG
cd $REPO
echo "EXHIBITS START $(date '+%H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)" >> $LOG
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1; python3 auspac/aux/check_sector_layer.py 2>&1 | tail -1 >> $LOG
for s in auspac/scenario/specs/EXAMPLE_*.json; do
  zsh auspac/scenario/run_scenario.sh $s > $EV/example_$(basename $s .json).log 2>&1
  echo "$(date '+%H:%M:%S') $(basename $s): $(grep -h -m1 -E 'WALLS: (PASS|FAIL)|ALL WALLS' $EV/example_$(basename $s .json).log | cut -c1-120)" >> $LOG
done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -1 >> $LOG
zsh research/comparators/comparator_overlays_2026-09-29/run_rerun_sentinel.sh SPLD5AL1 > $EV/sentinel.log 2>&1
python3 research/comparators/comparator_overlays_2026-09-29/sentinel_compare.py SPLD5AL1 > $EV/sentinel_compare.txt 2>&1; tail -5 $EV/sentinel_compare.txt >> $LOG
echo "EXHIBITS END $(date '+%H:%M:%S')" >> $LOG
