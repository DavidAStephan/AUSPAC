#!/bin/zsh
# FR-BDF productivity arm in R0, record vs au_xnr_leff=0 (COMPARM_SET, post-compile), levels dumped. Output to the scratchpad only.
REPO=/Users/davidstephan/Documents/AUSPAC; HERE=$REPO/research/comparators/comparator_overlays_2026-09-29; M=/Applications/MATLAB_R2026a.app/bin/matlab
S=${XNR_OUT:?set XNR_OUT to an output directory}
for V in ${VARS:-rec xnr0}; do
  SET=""; [ $V = xnr0 ] && SET="au_xnr_leff=0"; [ $V = xnr0b ] && SET="au_xnr_leff=0,au_exp_tar_const=2.928004219420333"
  COMPARM_REGIMES=R0 COMPARM_ONLY=prod_1pct_phased_ruleoff_neerw,prod_1pct_phased_ruleoff COMPARM_OUTDIR=$S/$V COMPARM_DUMP=$S/$V/dump COMPARM_SET=$SET COMPARM_SUFFIX=$V \
    $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); addpath('$HERE'); cd('$REPO/auspac/model'); comparator_arms_probe" > $S/$V.log 2>&1
  grep -h 'COMPARATOR ARMS PROBE: DONE' $S/$V/comparator_arms_report_$V.txt || echo "$V INCOMPLETE"
done
