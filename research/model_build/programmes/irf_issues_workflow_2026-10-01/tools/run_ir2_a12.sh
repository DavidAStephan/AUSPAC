#!/bin/zsh
# run_ir2_a12.sh -- IR2.A1 (M1) + IR2.A2 (M2) channel switches, R0, one ir_probe run per switch set (step 4 of the IR2 protocol).
# Arms: prod_1pct_sustained_fxfix (M1 target), mon_100bp (M2 target), costpush_gdpd1pp_fiscfix (A1 control), cons_1pctgdp_fxfix (A2 control).
# Every switch is a post-compile M_.params override on BOTH paths (IRP_SET); one hypothesis per switch. Judge by each STAMP.txt's
# 'IR_PROBE: DONE' and the dump mtimes, never the exit code. Sequential (one MATLAB at a time).
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; T=$REPO/research/model_build/programmes/irf_issues_workflow_2026-10-01/tools
M=/Applications/MATLAB_R2026a.app/bin/matlab; D="addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); addpath('$T'); ir_probe"
ARMS=comp:prod_1pct_sustained_fxfix,mon_100bp,costpush_gdpd1pp_fiscfix,cons_1pctgdp_fxfix
typeset -A SW
SW[a12_base]=""
SW[a12_ulc0]="au_pq_ulc_sr=0"          # H1-a: the ULC-growth (PIW_GAP) leg of the price host
SW[a12_wprod1]="au_w_prod_sr=1"        # H1-d: wages pass productivity through fully on impact (no catch-up)
SW[a12_ecmpq0]="au_ecm_pac_pq=0"       # H1-b / H2-b: the price host's ECM to the target-path price level (the anchor, §1.-491)
SW[a12_ppp0]="au_lambda_ppp=0"         # H2-a: the PPP correction in AU_E_L
SW[a12_rer0]="au_pq_rer=0"             # H1-c: the real-exchange-rate leg of the price host
SW[a12_taypi0]="au_taylor_pi_r=0"      # H2-d: the rule's inflation term
SW[a12_nL1pre]="au_n_pac_L1=0.557"     # H2-c: the pre-LB1 employment lag (a MEASUREMENT, not a proposal to revert R153)
cd $REPO/dd_twin/model
for tag in a12_base a12_ulc0 a12_wprod1 a12_ecmpq0 a12_ppp0 a12_rer0 a12_taypi0 a12_nL1pre; do
  echo "[$(date '+%H:%M:%S')] $tag [${SW[$tag]}]"
  IRP_ARM=$ARMS IRP_SET="${SW[$tag]}" IRP_TAG=$tag caffeinate -i $M -batch "$D" > $T/../evidence/probe/$tag.log 2>&1
  tail -1 $T/../evidence/probe/$tag/STAMP.txt
done
echo "[$(date '+%H:%M:%S')] A12 DONE"
