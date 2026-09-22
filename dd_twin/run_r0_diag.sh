#!/bin/zsh
# run_r0_diag.sh -- Tier 0 launcher for r0_supply_diag (R73). Env passes straight through: R0D_ARM R0D_SET R0D_TAG R0D_EXTRA R0D_IMPULSE R0D_GRID R0D_T.
#   R0D_ARM=temp R0D_IMPULSE=res_AU_PQ_NM:0.01 R0D_TAG=pq zsh dd_twin/run_r0_diag.sh
caffeinate -i -w $$ &
cd "$(dirname "$0")/model" || exit 1
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; addpath('../probes'); r0_supply_diag" > "../probes/r0_diag_${R0D_TAG:-base}.log" 2>&1
tail -1 "../probes/r0_supply_diag_${R0D_TAG:-base}.txt"
