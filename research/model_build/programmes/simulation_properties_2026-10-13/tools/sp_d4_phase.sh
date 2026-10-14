#!/bin/zsh
# sp_d4_phase.sh -- SP.D4: re-run the ten PHASE examples (band twins + optimal control) because DISCLOSURES.txt gained line 37 (Check SCN S8). Judge by tokens.
REPO=/Users/davidstephan/Documents/AUSPAC; EV=$REPO/research/model_build/programmes/simulation_properties_2026-10-13/evidence/sp_d/d4_live; LOG=$EV/phase.log; : > $LOG
cd $REPO; echo "PHASE START $(date '+%H:%M:%S')" >> $LOG
for s in auspac/scenario/specs/PHASE_*.json; do n=$(basename $s .json); zsh auspac/scenario/run_scenario.sh $s > $EV/phase_$n.log 2>&1; echo "$n: $(grep -h '^SCENARIO\|RUN FAILED\|REFUSED' $EV/phase_$n.log | tail -1 | cut -c1-140) $(date '+%H:%M')" >> $LOG; done
echo "PHASE END $(date '+%H:%M:%S')" >> $LOG
