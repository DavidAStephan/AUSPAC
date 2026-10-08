#!/bin/zsh
# run_rerun_ir10.sh -- ROW IR10.2 (a copy of run_rerun_ir1.sh, suffix ir10_; the C8 fix is in the probe since IR5.1). Was: ROW IR1.7 (research/model_build/programmes/irf_issues_workflow_2026-10-01, R160/R161): re-run EVERY comparator arm on the record L169A
# under the IR1 instrument (window-pin '_neerw' clones, fiscal hold, re-sizing, G pin, IR1.4 variables). Same pattern as
# run_rerun_record.sh: R0 in one process (all arms; it writes neer_pins.mat, which the forward batches warm-start from), then MCE and HY
# in short separate processes. Suffix 'ir10_*'. Sequential, never concurrent. Then: python3 merge_batches.py --only ir10_
# Judge each batch by its report rows and its FAILED/REFUSED/ABSENT count, never by the exit code.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC
HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
LOG=$HERE/batch_logs; mkdir -p $LOG
M=/Applications/MATLAB_R2026a.app/bin/matlab
export PF_SETUP_CACHE=1
# DB9.2 (register §1.-767): a batch that wrote NO rows or no DONE token prints VERDICT EMPTY -- an incomplete artefact is not a measurement
# (the W5 MCE batch wrote 0 rows under paging at the DB1 phase close and the "0 failed" tally missed it, §1.-761); the closing summary counts them.
run_batch() {
  echo "[$(date '+%H:%M:%S')] batch $2 ($1): ${3:-ALL}"
  COMPARM_REGIMES=$1 COMPARM_SUFFIX=$2 COMPARM_ONLY=${3:-} caffeinate -i $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); addpath('$HERE'); cd('$REPO/auspac/model'); comparator_arms_probe" > $LOG/$2.log 2>&1
  echo "[$(date '+%H:%M:%S')] batch $2 exit $? : $(grep -c 'relres\|^R0 ' $HERE/comparator_arms_report_$2.txt 2>/dev/null) rows, $(grep -c 'FAILED\|REFUSED\|ABSENT' $HERE/comparator_arms_report_$2.txt 2>/dev/null) failed, DONE=$(grep -c 'COMPARATOR ARMS PROBE: DONE' $HERE/comparator_arms_report_$2.txt 2>/dev/null) | VERDICT $( r=$(grep -c 'relres\|^R0 ' $HERE/comparator_arms_report_$2.txt 2>/dev/null); d=$(grep -c 'COMPARATOR ARMS PROBE: DONE' $HERE/comparator_arms_report_$2.txt 2>/dev/null); if [ "${r:-0}" = 0 ] || [ "${d:-0}" = 0 ]; then echo EMPTY; else echo OK; fi )"
}
typeset -A B
B[ENDO1]="mon_100bp,mon_m100bp,mon_100bp_ant20"; B[ENDO2]="wdr_1pct_permanent,tp_100bp_rho06,costpush_gdpd1pp_fiscfix"
B[RF1]="fx_10pct_8q_ruleoff,mon_100bp_16q_ruleoff,fisc_1pct_16q_ruleoff"; B[FX1]="mon_100bp_fxfix,fisc_1pct_sustained_fxfix,fisc_1pct_ant20_fxfix"
B[FX2]="wdr_ar09_1pctgdp_fxfix,oil_10pct_sustained_fxfix,oil_10pct_ant20_fxfix"; B[FX3]="prod_1pct_sustained_fxfix,prod_1pct_ant20_fxfix,cons_1pctgdp_fxfix,inv_1pctgdp_fxfix"
B[RFX1]="fisc_1pct_rho09_ruleoff,wdr_1pct_rho09_ruleoff,wdr_1pct_16q_ruleoff"; B[RFX2]="fx_10pct_16q_ruleoff_fxfix,oil_10pct_8q_ruleoff,tp_100bp_rho091_ruleoff,tp_100bp_rho080_ruleoff"
B[RFX3]="tp_100bp_16q_ruleoff,prod_1pct_phased_ruleoff,costpush_1pct_ruleoff"; B[FG]="fg_25bp_1q,fg_25bp_2q,fg_25bp_4q,fg_25bp_8q"
N1="mon_100bp_fxfix_neer,mon_100bp_16q_ruleoff_neer,mon_100bp_ant20_neer"; N2="fisc_1pct_sustained_fxfix_neer,fisc_1pct_ant20_fxfix_neer,fisc_1pct_rho09_ruleoff_neer"
N3="fisc_1pct_16q_ruleoff_neer,wdr_1pct_rho09_ruleoff_neer,wdr_ar09_1pctgdp_fxfix_neer"; N4="wdr_1pct_16q_ruleoff_neer,oil_10pct_8q_ruleoff_neer,oil_10pct_sustained_fxfix_neer"
N5="oil_10pct_ant20_fxfix_neer,tp_100bp_rho091_ruleoff_neer,tp_100bp_16q_ruleoff_neer"; N6="prod_1pct_sustained_fxfix_neer,prod_1pct_ant20_fxfix_neer,prod_1pct_phased_ruleoff_neer"
N7="costpush_1pct_ruleoff_neer,cons_1pctgdp_fxfix_neer,inv_1pctgdp_fxfix_neer"; N8="fx_10pct_8q_ruleoff_neer,fx_10pct_16q_ruleoff_fxfix_neer"
N9="wdr_1pct_permanent_neer,tp_100bp_rho080_ruleoff_neer"
for i in 1 2 3 4 5 6 7 8 9; do eval "B[N$i]=\$N$i"; eval "B[W$i]=\${N$i//_neer/_neerw}"; done
# R164 (2026-10-06, register §1.-719): from the cycle after IR1 the 100-quarter '_neer' batches (N1-N9) are not run; set IR1_WITH_NEER=1
# to reproduce IR1's side-by-side cycle. The R0 batch still solves every arm (it is one process).
ORDER=(ENDO1 ENDO2 RF1 FX1 FX2 FX3 RFX1 RFX2 RFX3 W1 W2 W3 W4 W5 W6 W7 W8 W9)
[[ "${IR1_WITH_NEER:-0}" == 1 ]] && ORDER=(ENDO1 ENDO2 RF1 FX1 FX2 FX3 RFX1 RFX2 RFX3 N1 N2 N3 N4 N5 N6 N7 N8 N9 W1 W2 W3 W4 W5 W6 W7 W8 W9)
run_batch R0 ir10_r0
for b in $ORDER FG; do run_batch MCE ir10_mce_$b "${B[$b]}"; done
for b in $ORDER; do run_batch HY ir10_hy_$b "${B[$b]}"; done
echo "[$(date '+%H:%M:%S')] ALL IR1 BATCHES DONE"
# DB9.2 (register §1.-767): one closing verdict -- every batch report of this prefix re-counted; an EMPTY one (no rows or no DONE token) FAILS the chain.
NE=0; NF=0; NB=0; for r in $HERE/comparator_arms_report_ir10_*.txt; do NB=$((NB+1)); rr=$(grep -c 'relres\|^R0 ' $r); dd=$(grep -c 'COMPARATOR ARMS PROBE: DONE' $r); ff=$(grep -c 'FAILED\|REFUSED\|ABSENT' $r); NF=$((NF+ff)); if [ "$rr" = 0 ] || [ "$dd" = 0 ]; then NE=$((NE+1)); echo "EMPTY batch report: $(basename $r)"; fi; done
if [ $NE = 0 ]; then V=PASS; else V=FAIL; fi; echo "COMPARATOR CHAIN: $NB batch reports, $NF failed rows, $NE EMPTY -- VERDICT $V"
