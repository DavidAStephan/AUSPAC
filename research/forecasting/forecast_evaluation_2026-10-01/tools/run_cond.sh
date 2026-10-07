#!/bin/zsh
# run_cond.sh -- the conditional run (PREREG §10, R157) on every origin whose T2 clone was kept by run_batch.sh: the T2 model and calibration
# of that origin, the same forecast, with the eight foreign/fiscal legs imposed by condition_path.m. Output runs/cond/T2/<origin>/.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; FE=$REPO/research/forecasting/forecast_evaluation_2026-10-01
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/e89b6c86-858e-4907-a701-40f64d212f8c/scratchpad/fe_clones
caffeinate -i -w $$ &
LOG=$FE/runs/cond/batch.log; mkdir -p $FE/runs/cond
for O in $(python3 -c "import sys; sys.path.insert(0,'$FE/tools'); import score; print(' '.join(score.origins_all()))"); do
  C=$SCR/T2_$O/AUSPAC; OUT=$FE/runs/cond/T2/$O
  if ! grep -q 'WALLS PASS' $FE/runs/exante/T2/$O/walls.txt 2>/dev/null || [[ ! -d $C ]]; then echo "$(date '+%F %T') $O skipped (no passing T2 run or no clone)" >> $LOG; continue; fi
  python3 $FE/tools/make_legs.py $O > /dev/null
  (cd $C && AUSPAC_DATA_END=$O FE_ORIGIN=$O FE_TIER=T2 FE_OUT=$OUT FE_LEGS=$OUT/legs.txt /Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('$FE/tools'); cd('auspac/model'); forecast_eval_origin" > $OUT/fe.log 2>&1)
  echo "$(date '+%F %T') $O: $(tail -1 $OUT/walls.txt | cut -c1-120)" >> $LOG
done
echo "cond done $(date '+%F %T')" >> $LOG
