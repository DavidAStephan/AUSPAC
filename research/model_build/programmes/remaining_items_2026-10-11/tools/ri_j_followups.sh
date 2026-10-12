#!/bin/zsh
# ri_j_followups.sh -- ROW RI.J hand acts that need MATLAB, after ri_j_live.sh ends: the calibrated-leg sensitivity probe (now six legs:
# the NFA loading added, DISCLOSURES line 32) and the sector probe (Check SEC). One MATLAB at a time. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; EV=$REPO/research/model_build/programmes/remaining_items_2026-10-11/evidence/ri_j/live; LOG=$EV/followups.log; : > $LOG
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
echo "FOLLOWUPS START $(date '+%H:%M:%S')" >> $LOG
( cd $REPO && $M -batch "run('auspac/probes/run_calibrated_leg_sensitivity.m')" > $EV/calibrated_leg.log 2>&1 )   # the battery's own call
grep -h "DONE" $REPO/auspac/probes/calibrated_leg_sensitivity_report.txt >> $LOG 2>&1 || echo "calibrated-leg: no DONE token" >> $LOG
( cd $REPO && zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1 ); python3 $REPO/auspac/aux/check_sector_layer.py 2>&1 | tail -1 >> $LOG
echo "FOLLOWUPS END $(date '+%H:%M:%S')" >> $LOG
