#!/bin/zsh
# oos_dev.sh ORIGIN -- one T2 origin into runs/rw_oos_dev (programme RW OOS re-run, register 1.-1244): the early-sample debugging loop.
export FE_SCRATCH=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/6dbfea0c-982e-4158-bed0-6b56dea61167/scratchpad/fe_clones FE_RUNSET=rw_oos_dev
unset FE_SRC FE_LEGS FE_DATA FE_KEEP
FE=/Users/davidstephan/Documents/AUSPAC/research/forecasting/forecast_evaluation_2026-10-01
zsh $FE/tools/run_origin.sh T2 $1 > /dev/null 2>&1
P=$FE/runs/rw_oos_dev/T2/$1
echo "RESULT $1: $(grep -h '^FE_DONE' $P/walls.txt 2>/dev/null | tail -1) | $(grep -h '^elapsed' $P/run_origin.log | tail -1)"
grep -n -m1 -A4 'PILOT: ABORTED' $P/pilot.log 2>/dev/null | cut -c1-300
grep -h -m3 -E '^Error|^Caused by|assert' $P/fe.log $P/uc.log 2>/dev/null | cut -c1-300
