#!/bin/zsh
# run_neer_batches.sh -- ROW MW1.2 (R149, register §1.-701): the nominal-rate-held '_neer' arms of comparator_arms_probe.m.
# R0 first in one process (it also writes neer_pins.mat, the forward regimes' warm start), then MCE and HY in short separate
# processes of three arms (run_batches.sh's reason: one long process segfaulted after three MCE arms). Sequential, never concurrent.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC
HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
LOG=$HERE/batch_logs; mkdir -p $LOG
M=/Applications/MATLAB_R2026a.app/bin/matlab
export PF_SETUP_CACHE=1
run_batch() {   # $1 regimes  $2 suffix  $3 arms
  echo "[$(date '+%H:%M:%S')] batch $2 ($1): $3"
  COMPARM_REGIMES=$1 COMPARM_SUFFIX=$2 COMPARM_ONLY=$3 caffeinate -i $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); addpath('$HERE'); cd('$REPO/dd_twin/model'); comparator_arms_probe" > $LOG/$2.log 2>&1
  echo "[$(date '+%H:%M:%S')] batch $2 exit $? : $(grep -c 'NEER-PIN iters' $HERE/comparator_arms_report_$2.txt 2>/dev/null) pinned, $(grep -c 'FAILED\|REFUSED' $HERE/comparator_arms_report_$2.txt 2>/dev/null) failed"
}
N1="mon_100bp_fxfix_neer,mon_100bp_16q_ruleoff_neer,mon_100bp_ant20_neer"
N2="fisc_1pct_sustained_fxfix_neer,fisc_1pct_ant20_fxfix_neer,fisc_1pct_rho09_ruleoff_neer"
N3="fisc_1pct_16q_ruleoff_neer,wdr_1pct_rho09_ruleoff_neer,wdr_ar09_1pctgdp_fxfix_neer"
N4="wdr_1pct_16q_ruleoff_neer,oil_10pct_8q_ruleoff_neer,oil_10pct_sustained_fxfix_neer"
N5="oil_10pct_ant20_fxfix_neer,tp_100bp_rho091_ruleoff_neer,tp_100bp_16q_ruleoff_neer"
N6="prod_1pct_sustained_fxfix_neer,prod_1pct_ant20_fxfix_neer,prod_1pct_phased_ruleoff_neer"
N7="costpush_1pct_ruleoff_neer,cons_1pctgdp_fxfix_neer,inv_1pctgdp_fxfix_neer"
N8="fx_10pct_8q_ruleoff_neer,fx_10pct_16q_ruleoff_fxfix_neer"
ALL="$N1,$N2,$N3,$N4,$N5,$N6,$N7,$N8"
[[ "${SKIP_R0:-0}" == 1 ]] || run_batch R0 neer_r0 "$ALL"
for b in 1 2 3 4 5 6 7 8; do run_batch MCE neer_mce_$b "${(P)${:-N$b}}"; done
for b in 1 2 3 4 5 6 7 8; do run_batch HY  neer_hy_$b  "${(P)${:-N$b}}"; done
echo "[$(date '+%H:%M:%S')] ALL NEER BATCHES DONE"
