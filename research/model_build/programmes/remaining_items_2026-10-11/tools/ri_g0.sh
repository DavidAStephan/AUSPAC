#!/bin/zsh
# ri_g0.sh -- ROW RI.G step G0 (SCOPE_RI_G.md §3): the CONTROL, measured before any build -- T2 (recursive: every block re-estimated on data cut
# at the origin) on the record at every origin 2020Q2..2024Q2, with the forecast evaluation's own run_origin.sh (scratch clones; the main tree
# is never written, the script proves it). Output runs/ri_g0/T2/<origin>/; a summary of the failure class per origin.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; FE=$REPO/research/forecasting/forecast_evaluation_2026-10-01
P=$REPO/research/model_build/programmes/remaining_items_2026-10-11; LOG=$P/evidence/ri_g/g0_chain.log; mkdir -p $P/evidence/ri_g; : > $LOG
export FE_SCRATCH=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/fe_clones
export FE_RUNSET=ri_g0
echo "G0 START $(date '+%H:%M:%S') | record $(cd $REPO && git hash-object auspac/model/consumption_joint.mod)" >> $LOG
for O in 2020Q2 2020Q3 2020Q4 2021Q1 2021Q2 2021Q3 2021Q4 2022Q1 2022Q2 2022Q3 2022Q4 2023Q1 2023Q2 2023Q3 2023Q4 2024Q1 2024Q2; do
  zsh $FE/tools/run_origin.sh T2 $O > /dev/null 2>&1
  D=$FE/runs/ri_g0/T2/$O
  V=$(grep -h "^FE_DONE" $D/walls.txt 2>/dev/null | tail -1)
  F=$(grep -h "WALL1\|ABORTED\|Newton\|REST_DEM\|FAIL" $D/run_origin.log 2>/dev/null | head -2 | tr '\n' ' ' | cut -c1-220)
  echo "$O | ${V:-NO FE_DONE} | $F" >> $LOG
  rm -rf $FE_SCRATCH/T2_$O
done
echo "G0 END $(date '+%H:%M:%S')" >> $LOG
