#!/bin/zsh
# run_rerun_record.sh -- ROW MW7.1 (register §1.-701..-711): re-run EVERY comparator arm (the 32 originals and the 23 '_neer' clones) on the
# model of record after rows UC1 (L168A) and LB1 (L169A). R0 in one process (all arms; it also refreshes neer_pins.mat), then MCE and HY in
# short separate processes (run_batches.sh's reason). Suffix 'rec169_*'. Sequential, never concurrent. merge_batches.py stacks the output.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC
HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
LOG=$HERE/batch_logs; mkdir -p $LOG
M=/Applications/MATLAB_R2026a.app/bin/matlab
export PF_SETUP_CACHE=1
run_batch() {
  echo "[$(date '+%H:%M:%S')] batch $2 ($1): ${3:-ALL}"
  COMPARM_REGIMES=$1 COMPARM_SUFFIX=$2 COMPARM_ONLY=${3:-} caffeinate -i $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); addpath('$HERE'); cd('$REPO/dd_twin/model'); comparator_arms_probe" > $LOG/$2.log 2>&1
  echo "[$(date '+%H:%M:%S')] batch $2 exit $? : $(grep -c 'relres\|^R0 ' $HERE/comparator_arms_report_$2.txt 2>/dev/null) rows, $(grep -c 'FAILED\|REFUSED\|ABSENT' $HERE/comparator_arms_report_$2.txt 2>/dev/null) failed"
}
typeset -A B
B[ENDO1]="mon_100bp,mon_m100bp,mon_100bp_ant20"; B[ENDO2]="wdr_1pct_permanent,tp_100bp_rho06,costpush_025_endo"
B[RF1]="fx_10pct_8q_ruleoff,mon_100bp_16q_ruleoff,fisc_1pct_16q_ruleoff"; B[FX1]="mon_100bp_fxfix,fisc_1pct_sustained_fxfix,fisc_1pct_ant20_fxfix"
B[FX2]="wdr_ar09_1pctgdp_fxfix,oil_10pct_sustained_fxfix,oil_10pct_ant20_fxfix"; B[FX3]="prod_1pct_sustained_fxfix,prod_1pct_ant20_fxfix,cons_1pctgdp_fxfix,inv_1pctgdp_fxfix"
B[RFX1]="fisc_1pct_rho09_ruleoff,wdr_1pct_rho09_ruleoff,wdr_1pct_16q_ruleoff"; B[RFX2]="fx_10pct_16q_ruleoff_fxfix,oil_10pct_8q_ruleoff,tp_100bp_rho091_ruleoff"
B[RFX3]="tp_100bp_16q_ruleoff,prod_1pct_phased_ruleoff,costpush_1pct_ruleoff"; B[FG]="fg_25bp_1q,fg_25bp_2q,fg_25bp_4q,fg_25bp_8q"
B[N1]="mon_100bp_fxfix_neer,mon_100bp_16q_ruleoff_neer,mon_100bp_ant20_neer"; B[N2]="fisc_1pct_sustained_fxfix_neer,fisc_1pct_ant20_fxfix_neer,fisc_1pct_rho09_ruleoff_neer"
B[N3]="fisc_1pct_16q_ruleoff_neer,wdr_1pct_rho09_ruleoff_neer,wdr_ar09_1pctgdp_fxfix_neer"; B[N4]="wdr_1pct_16q_ruleoff_neer,oil_10pct_8q_ruleoff_neer,oil_10pct_sustained_fxfix_neer"
B[N5]="oil_10pct_ant20_fxfix_neer,tp_100bp_rho091_ruleoff_neer,tp_100bp_16q_ruleoff_neer"; B[N6]="prod_1pct_sustained_fxfix_neer,prod_1pct_ant20_fxfix_neer,prod_1pct_phased_ruleoff_neer"
B[N7]="costpush_1pct_ruleoff_neer,cons_1pctgdp_fxfix_neer,inv_1pctgdp_fxfix_neer"; B[N8]="fx_10pct_8q_ruleoff_neer,fx_10pct_16q_ruleoff_fxfix_neer"
run_batch R0 rec169_r0
for b in ENDO1 ENDO2 RF1 FX1 FX2 FX3 RFX1 RFX2 RFX3 FG N1 N2 N3 N4 N5 N6 N7 N8; do run_batch MCE rec169_mce_$b "${B[$b]}"; done
for b in ENDO1 ENDO2 RF1 FX1 FX2 FX3 RFX1 RFX2 RFX3 N1 N2 N3 N4 N5 N6 N7 N8; do run_batch HY rec169_hy_$b "${B[$b]}"; done
echo "[$(date '+%H:%M:%S')] ALL RECORD BATCHES DONE"
