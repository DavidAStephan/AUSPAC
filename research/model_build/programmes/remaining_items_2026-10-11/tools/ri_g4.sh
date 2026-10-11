#!/bin/zsh
# ri_g4.sh -- ROW RI.G step G4 (PREREG_RI_G.md §2): T2 at every origin of the forecast evaluation (score.origins_all(), 58) plus the record
# launch 2026Q2 (control C1) on the LANDED record (RIGL1, joint ddd53e54144d), with the evaluation's own run_origin.sh; clones NOT kept (disk).
# Then the UNCHANGED scorer: score.py --runset ri_g4 --tiers T2. Progress: runs/ri_g4/batch.log.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; FE=$REPO/research/forecasting/forecast_evaluation_2026-10-01
export FE_SCRATCH=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/fe_clones
export FE_RUNSET=ri_g4; unset FE_SRC FE_KEEP
ORGS=($(python3 -c "import sys; sys.path.insert(0,'$FE/tools'); import score; print(' '.join(score.origins_all()+['2026Q2']))"))
LOG=$FE/runs/ri_g4/batch.log; mkdir -p $FE/runs/ri_g4
echo "batch ri_g4 T2 | ${#ORGS} origins | record $(cd $REPO && git hash-object auspac/model/consumption_joint.mod) | start $(date '+%F %T')" >> $LOG
for O in $ORGS; do
  zsh $FE/tools/run_origin.sh T2 $O > /dev/null 2>&1
  echo "$(date '+%F %T') T2 $O: $(grep -h '^FE_DONE' $FE/runs/ri_g4/T2/$O/walls.txt 2>/dev/null | tail -1 | cut -c1-140)" >> $LOG
  rm -rf $FE_SCRATCH/T2_$O
done
echo "batch done $(date '+%F %T')" >> $LOG
( cd $FE && python3 tools/score.py --runset ri_g4 --tiers T2 > $FE/runs/ri_g4/score.log 2>&1 )
echo "scored $(date '+%F %T')" >> $LOG
