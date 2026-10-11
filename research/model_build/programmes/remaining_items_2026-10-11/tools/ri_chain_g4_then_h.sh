#!/bin/zsh
# waits for G4's scoring line, then runs the RI.H phase close (one MATLAB at a time)
B=/Users/davidstephan/Documents/AUSPAC/research/forecasting/forecast_evaluation_2026-10-01/runs/ri_g4/batch.log
until grep -q "^scored" $B 2>/dev/null; do sleep 60; done
zsh /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/remaining_items_2026-10-11/tools/ri_h_close.sh
