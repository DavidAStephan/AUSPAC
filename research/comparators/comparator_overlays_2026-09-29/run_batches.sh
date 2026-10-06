#!/bin/zsh
# run_batches.sh -- runs comparator_arms_probe.m in SHORT SEPARATE MATLAB processes (one per batch of arms and regime), because one
# long process segfaulted in the interpreter after three MCE arms (2026-09-29, matlab_crash_dump.2990-1). Sequential, never concurrent.
# Each batch writes auspac_ddform_<suffix>.csv + comparator_arms_report_<suffix>.txt; merge_batches.py stacks them.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC
HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
LOG=$HERE/batch_logs; mkdir -p $LOG
M=/Applications/MATLAB_R2026a.app/bin/matlab
export PF_SETUP_CACHE=1
run_batch() {   # $1 regimes  $2 suffix  $3 arms
  echo "[$(date '+%H:%M:%S')] batch $2 ($1): $3"
  COMPARM_REGIMES=$1 COMPARM_SUFFIX=$2 COMPARM_ONLY=$3 caffeinate -i $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); addpath('$HERE'); cd('$REPO/dd_twin/model'); comparator_arms_probe" > $LOG/$2.log 2>&1
  echo "[$(date '+%H:%M:%S')] batch $2 exit $? : $(grep -c 'relres' $HERE/comparator_arms_report_$2.txt 2>/dev/null) solved rows"
}
B_ENDO1="mon_100bp,mon_m100bp,mon_100bp_ant20"
B_ENDO2="wdr_1pct_permanent,tp_100bp_rho06,costpush_025_endo"
B_RF1="fx_10pct_8q_ruleoff,mon_100bp_16q_ruleoff,fisc_1pct_16q_ruleoff"
B_FX1="mon_100bp_fxfix,fisc_1pct_sustained_fxfix,fisc_1pct_ant20_fxfix"
B_FX2="wdr_ar09_1pctgdp_fxfix,oil_10pct_sustained_fxfix,oil_10pct_ant20_fxfix"
B_FX3="prod_1pct_sustained_fxfix,prod_1pct_ant20_fxfix,cons_1pctgdp_fxfix,inv_1pctgdp_fxfix"
B_RFX1="fisc_1pct_rho09_ruleoff,wdr_1pct_rho09_ruleoff,wdr_1pct_16q_ruleoff"
B_RFX2="fx_10pct_16q_ruleoff_fxfix,oil_10pct_8q_ruleoff,tp_100bp_rho091_ruleoff"
B_RFX3="tp_100bp_16q_ruleoff,prod_1pct_phased_ruleoff,costpush_1pct_ruleoff"
B_FG="fg_25bp_1q,fg_25bp_2q,fg_25bp_4q,fg_25bp_8q"
run_batch R0  r0fix   "fx_10pct_16q_ruleoff_fxfix"
for b in ENDO1 ENDO2 RF1 FX1 FX2 FX3 RFX1 RFX2 RFX3 FG; do
  run_batch MCE mce_$b "${(P)${:-B_$b}}"
done
for b in ENDO1 ENDO2 RF1 FX1 FX2 FX3 RFX1 RFX2 RFX3; do
  run_batch HY hy_$b "${(P)${:-B_$b}}"
done
echo "[$(date '+%H:%M:%S')] ALL BATCHES DONE"
