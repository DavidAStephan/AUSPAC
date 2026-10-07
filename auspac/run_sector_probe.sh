#!/bin/zsh
# run_sector_probe.sh -- the multi-industry layer's R0 instrument (auspac/probes/sector_layer_probe.m), one MATLAB batch, seconds.
cd "$(dirname "$0")/.."
caffeinate -i -w $$ &
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; r=fullfile(pwd,'auspac'); addpath(r); addpath([r '/parity']); addpath([r '/probes']); cd([r '/model']); sector_layer_probe; exit" 2>&1 | grep -iE "Error|rror using|Unrecognized|sector_layer_probe ->" | head -6
cat auspac/probes/sector_layer_report.txt
