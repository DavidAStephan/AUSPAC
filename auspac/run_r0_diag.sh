#!/bin/zsh
source "$(cd "$(dirname "$0")" && pwd)/./aux/auspac_env.sh"   # ROW DB7.1: the one config file (AUSPAC_MATLAB, AUSPAC_DYNARE, AUSPAC_ROOT)
# run_r0_diag.sh -- Tier 0 launcher for r0_supply_diag (R73). Env passes straight through: R0D_ARM R0D_SET R0D_TAG R0D_EXTRA R0D_IMPULSE R0D_GRID R0D_T.
#   R0D_ARM=temp R0D_IMPULSE=res_AU_PQ_NM:0.01 R0D_TAG=pq zsh auspac/run_r0_diag.sh
auspac_keepawake
cd "$(dirname "$0")/model" || exit 1
"$AUSPAC_MATLAB" -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); r0_supply_diag" > "../probes/r0_diag_${R0D_TAG:-base}.log" 2>&1
tail -1 "../probes/r0_supply_diag_${R0D_TAG:-base}.txt"
