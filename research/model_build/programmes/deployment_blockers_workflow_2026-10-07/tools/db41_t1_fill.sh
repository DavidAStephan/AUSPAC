#!/bin/zsh
# db41_t1_fill.sh -- RULING R200 (R-DB4.1 (c), register §1.-772): the 18 headline origins with no T2 run (16 solver-fragility origins,
# 2021Q4/2022Q1 on WALL1) run at T1 on the RECORD's estimates (8234b53d3a93; launch at the origin, rebase scalars re-fitted there),
# one origin at a time, runset db41 (runs/db41/T1/<origin>). Scored as a composite with the 25 T2 origins by tools/score_db41.py.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; FE=$REPO/research/forecasting/forecast_evaluation_2026-10-01
DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
export FE_RUNSET=db41 FE_SCRATCH=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad/fe_db41
LOG=$DB/evidence/db4/db41_T1/chain.log; echo "DB41 T1 FILL START $(date '+%F %T')" > "$LOG"
for o in 2010Q3 2011Q1 2011Q3 2012Q1 2012Q2 2013Q3 2014Q1 2021Q4 2022Q1 2022Q2 2022Q3 2022Q4 2023Q1 2023Q2 2023Q3 2023Q4 2024Q1 2024Q2; do
  zsh $FE/tools/run_origin.sh T1 $o > /dev/null 2>&1
  echo "[$(date '+%T')] $o: $(grep '^FE_DONE' $FE/runs/db41/T1/$o/walls.txt 2>/dev/null | tail -1 | cut -c1-150)" >> "$LOG"
  rm -rf "$FE_SCRATCH/T1_$o"
done
echo "DB41 T1 FILL END $(date '+%F %T')" >> "$LOG"
