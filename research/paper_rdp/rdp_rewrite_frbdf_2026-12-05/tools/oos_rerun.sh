#!/bin/zsh
# oos_rerun.sh [ORIGINS...] -- programme RW (register §1.-1244), at the principal's request 2026-12-05 ("re-run the out-of-sample evaluation
# on the model of record"). The pre-registered recursive tier T2 (R156) on the model of record (joint f6c35d675e6f), exactly as row RI.G's
# ri_g4.sh ran it on 2026-10-12 (§1.-797): the evaluation's own run_origin.sh T2 at score.origins_all() (58) + 2026Q2 (control C1), clones
# removed after each origin (disk), then the UNCHANGED scorer score.py --runset rw_oos --tiers T2. Progress: runs/rw_oos/batch.log.
# With ORIGINS given, only those run (the 2026Q2 smoke test keeps its clone for check_c1.py) and nothing is scored.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; FE=$REPO/research/forecasting/forecast_evaluation_2026-10-01
export FE_SCRATCH=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/6dbfea0c-982e-4158-bed0-6b56dea61167/scratchpad/fe_clones
export FE_RUNSET=rw_oos; unset FE_SRC FE_LEGS FE_DATA
ORGS=($@); SMOKE=1
(( ${#ORGS} )) || { SMOKE=0; ORGS=($(python3 -c "import sys; sys.path.insert(0,'$FE/tools'); import score; print(' '.join(score.origins_all()+['2026Q2']))")); }
LOG=$FE/runs/rw_oos/batch.log; mkdir -p $FE/runs/rw_oos
echo "batch rw_oos T2 | ${#ORGS} origins | record $(cd $REPO && git hash-object auspac/model/consumption_joint.mod) | start $(date '+%F %T')" >> $LOG
for O in $ORGS; do
  if [[ $SMOKE == 1 ]]; then FE_KEEP=1 zsh $FE/tools/run_origin.sh T2 $O > /dev/null 2>&1; else zsh $FE/tools/run_origin.sh T2 $O > /dev/null 2>&1; fi
  echo "$(date '+%F %T') T2 $O: $(grep -h '^FE_DONE' $FE/runs/rw_oos/T2/$O/walls.txt 2>/dev/null | tail -1 | cut -c1-140) | $(grep -h '^elapsed' $FE/runs/rw_oos/T2/$O/run_origin.log 2>/dev/null | tail -1)" >> $LOG
  [[ $SMOKE == 1 ]] || rm -rf $FE_SCRATCH/T2_$O
done
echo "batch done $(date '+%F %T')" >> $LOG
if [[ $SMOKE == 0 ]]; then
  ( cd $FE && python3 tools/score.py --runset rw_oos --tiers T2 > $FE/runs/rw_oos/score.log 2>&1 )
  python3 $FE/tools/check_c1.py $FE/runs/rw_oos/T2/2026Q2 >> $LOG 2>&1
  echo "scored $(date '+%F %T')" >> $LOG
fi
