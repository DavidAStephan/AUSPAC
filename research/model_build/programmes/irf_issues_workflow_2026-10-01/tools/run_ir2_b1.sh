#!/bin/zsh
# run_ir2_b1.sh -- IR2.B1 (M7): the employment host's dynamics on six arms, R0, one ir_probe run per switch set.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; T=$REPO/research/model_build/programmes/irf_issues_workflow_2026-10-01/tools
M=/Applications/MATLAB_R2026a.app/bin/matlab; D="addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); addpath('$T'); ir_probe"
ARMS=comp:costpush_1pct_ruleoff,prod_1pct_sustained_fxfix,inv_1pctgdp_fxfix,fisc_1pct_rho09_ruleoff,tp_100bp_rho091_ruleoff,mon_100bp
typeset -A SW
SW[b1_base]=""
SW[b1_L1pre]="au_n_pac_L1=0.557"       # the pre-LB1 lag (R153 landed LB1 knowing the trade-off: a MEASUREMENT, not a proposal)
SW[b1_dyfull]="au_n_dy=0.482"          # the growth leg at its full-sample estimate (pre-LB1)
SW[b1_ecmhalf]="au_ecm_pac_n=0.2517"   # the ECM speed halved
SW[b1_ecmdbl]="au_ecm_pac_n=1.0068"    # the ECM speed doubled
SW[b1_L1zero]="au_n_pac_L1=0"          # no growth persistence: the level-gap dynamics have real roots
cd $REPO/dd_twin/model
for tag in b1_base b1_L1pre b1_dyfull b1_ecmhalf b1_ecmdbl b1_L1zero; do
  echo "[$(date '+%H:%M:%S')] $tag [${SW[$tag]}]"
  IRP_ARM=$ARMS IRP_SET="${SW[$tag]}" IRP_TAG=$tag caffeinate -i $M -batch "$D" > $T/../evidence/probe/$tag.log 2>&1
  tail -1 $T/../evidence/probe/$tag/STAMP.txt
done
echo "[$(date '+%H:%M:%S')] B1 DONE"
