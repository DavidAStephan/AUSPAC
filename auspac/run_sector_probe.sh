#!/bin/zsh
source "$(cd "$(dirname "$0")" && pwd)/./aux/auspac_env.sh"   # ROW DB7.1: the one config file (AUSPAC_MATLAB, AUSPAC_DYNARE, AUSPAC_ROOT)
# run_sector_probe.sh -- the multi-industry layer's R0 instrument (auspac/probes/sector_layer_probe.m), one MATLAB batch, seconds.
cd "$(dirname "$0")/.."
auspac_keepawake
"$AUSPAC_MATLAB" -batch "addpath('$AUSPAC_DYNARE'); dynare_config; r=fullfile(pwd,'auspac'); addpath(r); addpath([r '/parity']); addpath([r '/probes']); cd([r '/model']); sector_layer_probe; io_account_probe; ca_account_probe; exit" 2>&1 | grep -iE "Error|rror using|Unrecognized|sector_layer_probe ->" | head -6
cat auspac/probes/sector_layer_report.txt
