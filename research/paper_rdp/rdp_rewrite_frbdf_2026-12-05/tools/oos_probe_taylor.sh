#!/bin/zsh
# oos_probe_taylor.sh -- DEV PROBE (programme RW OOS re-run, register 1.-1244): T2 at two origins on a SCRATCH source copy with the R387
# Taylor-principle wall disabled, to learn what else breaks at early origins. Never the record; runs/rw_oos_probe only.
export FE_SCRATCH=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/6dbfea0c-982e-4158-bed0-6b56dea61167/scratchpad/fe_clones FE_RUNSET=rw_oos_probe FE_SRC=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/6dbfea0c-982e-4158-bed0-6b56dea61167/scratchpad/fe_src_taylor
FE=/Users/davidstephan/Documents/AUSPAC/research/forecasting/forecast_evaluation_2026-10-01
for O in 2010Q1 2022Q2; do
  zsh $FE/tools/run_origin.sh T2 $O > /dev/null 2>&1
  P=$FE/runs/rw_oos_probe/T2/$O
  echo "RESULT $O: $(grep -h '^FE_DONE' $P/walls.txt 2>/dev/null | tail -1) | $(grep -h '^elapsed' $P/run_origin.log | tail -1)"
  grep -n -m1 -A3 'PILOT: ABORTED' $P/pilot.log 2>/dev/null | cut -c1-300
done
