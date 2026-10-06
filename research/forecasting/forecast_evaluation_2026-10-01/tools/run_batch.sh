#!/bin/zsh
# run_batch.sh [TIERS...] -- every origin (58 + the record launch 2026Q2 for C1/C2), serially (8 GB machine), under caffeinate.
# Default order T2 (the headline, R156) then T0 (one MATLAB session) then T1. Progress: runs/${FE_RUNSET:-exante}/batch.log
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; FE=$REPO/research/forecasting/forecast_evaluation_2026-10-01; RS=${FE_RUNSET:-exante}
caffeinate -i -w $$ &
TIERS=($@); (( ${#TIERS} )) || TIERS=(T2 T0 T1)
ORGS=($(python3 -c "import sys; sys.path.insert(0,'$FE/tools'); import score; print(' '.join(score.origins_all()+['2026Q2']))"))
LOG=$FE/runs/$RS/batch.log; mkdir -p $FE/runs/$RS
echo "batch $RS ${TIERS[*]} | ${#ORGS} origins | start $(date '+%F %T')" >> $LOG
for T in $TIERS; do
  if [[ $T == T0 ]]; then
    zsh $FE/tools/run_origin.sh T0 ${(j:,:)ORGS} $FE/runs/$RS/T0 > /dev/null 2>&1
    echo "$(date '+%F %T') T0 all: $(grep -l 'WALLS PASS' $FE/runs/$RS/T0/*/walls.txt 2>/dev/null | wc -l | tr -d ' ') pass" >> $LOG
  else
    for O in $ORGS; do
      if [[ $T == T2 ]]; then FE_KEEP=1 zsh $FE/tools/run_origin.sh $T $O > /dev/null 2>&1; else zsh $FE/tools/run_origin.sh $T $O > /dev/null 2>&1; fi   # T2 clones kept for the P3 conditional run
      echo "$(date '+%F %T') $T $O: $(tail -1 $FE/runs/$RS/$T/$O/walls.txt 2>/dev/null | cut -c1-140)" >> $LOG
    done
  fi
done
echo "batch done $(date '+%F %T')" >> $LOG
