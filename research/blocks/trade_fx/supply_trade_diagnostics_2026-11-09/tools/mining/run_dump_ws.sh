#!/bin/zsh
# Dump the LEVELS of every endogenous for the supply/trade arms on the live record (workspace copy of the comparator probe; nothing live edited).
# Usage: OUT=<dir> REGS=R0[,MCE,HY] zsh run_dump.sh
REPO=/Users/davidstephan/Documents/AUSPAC; HERE=$REPO/research/comparators/comparator_overlays_2026-09-29; M=/Applications/MATLAB_R2026a.app/bin/matlab
O=${OUT:?set OUT}; mkdir -p $O/probe; cp $HERE/comparator_arms_probe.m $O/probe/;
python3 $REPO/research/blocks/trade_fx/supply_trade_diagnostics_2026-11-09/tools/add_arms.py $O/probe/comparator_arms_probe.m
ARMS=${ARMS:-prod_perm_endo,prod_perm_fiscfix,prod_1pct_phased_ruleoff,prod_1pct_phased_ruleoff_neerw,wdr_1pct_permanent,wdr_1pct_rho09_ruleoff}
COMPARM_REGIMES=${REGS:-R0} COMPARM_ONLY=$ARMS COMPARM_OUTDIR=$O/out COMPARM_DUMP=$O/dump COMPARM_SUFFIX=diag \
  caffeinate -dims $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); addpath('$O/probe'); cd('${MODEL_ROOT:-$REPO}/auspac/model'); comparator_arms_probe" > $O/run.log 2>&1
grep -h 'COMPARATOR ARMS PROBE: DONE' $O/out/comparator_arms_report_diag.txt || echo INCOMPLETE
