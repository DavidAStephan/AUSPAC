#!/bin/zsh
# run_ir2_a12_fwd.sh -- IR2.A1/A2: the R0-named switches (base, anchor off, ULC leg off) in MCE and HY on the M1 and M2 arms.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; T=$REPO/research/model_build/programmes/irf_issues_workflow_2026-10-01/tools
M=/Applications/MATLAB_R2026a.app/bin/matlab; D="addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); addpath('$T'); ir_probe"
export PF_SETUP_CACHE=1
typeset -A SW; SW[a12f_base]=""; SW[a12f_ecmpq0]="au_ecm_pac_pq=0"; SW[a12f_ulc0]="au_pq_ulc_sr=0"
cd $REPO/dd_twin/model
for tag in a12f_base a12f_ecmpq0 a12f_ulc0; do
  echo "[$(date '+%H:%M:%S')] $tag [${SW[$tag]}]"
  IRP_ARM=comp:prod_1pct_sustained_fxfix,mon_100bp IRP_REGIMES=MCE,HY IRP_SET="${SW[$tag]}" IRP_TAG=$tag caffeinate -i $M -batch "$D" > $T/../evidence/probe/$tag.log 2>&1
  tail -2 $T/../evidence/probe/$tag/STAMP.txt
done
echo "[$(date '+%H:%M:%S')] A12F DONE"
