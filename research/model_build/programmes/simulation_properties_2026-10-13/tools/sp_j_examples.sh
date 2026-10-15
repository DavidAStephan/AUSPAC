#!/bin/zsh
# sp_j_examples.sh -- SP.J landing + PHASE CLOSE: the eight landing examples, then the ten PHASE examples (Check SCN S8 owed since SP.D4), the
# sector probe. One MATLAB at a time. Judge by tokens.
REPO=/Users/davidstephan/Documents/AUSPAC; EV=$REPO/research/model_build/programmes/simulation_properties_2026-10-13/evidence/sp_j/live; LOG=$EV/examples.log; : > $LOG
cd $REPO; echo "EXAMPLES START $(date '+%H:%M:%S')" >> $LOG
for s in auspac/scenario/specs/EXAMPLE_*.json auspac/scenario/specs/PHASE_*.json; do n=$(basename $s .json); zsh auspac/scenario/run_scenario.sh $s > $EV/ex_$n.log 2>&1; echo "$n: $(grep -h '^SCENARIO\|RUN FAILED\|REFUSED' $EV/ex_$n.log | tail -1 | cut -c1-140) $(date '+%H:%M')" >> $LOG; done
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1; python3 auspac/aux/check_sector_layer.py 2>&1 | tail -1 >> $LOG
echo "EXAMPLES END $(date '+%H:%M:%S')" >> $LOG
