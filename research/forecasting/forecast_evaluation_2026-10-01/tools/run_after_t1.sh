#!/bin/zsh
# queued 2026-10-01 after amendment A2: wait for the running batch (T2 as-built, T0, T1), then re-run T2 under A2, T2-F, the conditional run.
FE=/Users/davidstephan/Documents/AUSPAC/research/forecasting/forecast_evaluation_2026-10-01
caffeinate -i -w $$ &
until grep -q "batch done" $FE/runs/exante/batch.log; do sleep 30; done
zsh $FE/tools/run_batch.sh T2
zsh $FE/tools/run_t2f.sh
zsh $FE/tools/run_cond.sh
echo "queue done $(date '+%F %T')" >> $FE/runs/exante/batch.log
