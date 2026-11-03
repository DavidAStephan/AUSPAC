#!/bin/zsh
# c_trial.sh <tag:COMPARM_SET> ... -- R0 trial variants on the CT clone, dumps in the scratchpad, summary via c_trial_read.py. Touches nothing live.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; G=$REPO/research/comparators/consumption_review_2026-11-03; HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; DY=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad; C=${TRIAL_CLONE:-$SCR/cte/AUSPAC}; OUT=$SCR/ctrial
ARMS=${TRIAL_ARMS:-mon_100bp,fisc_1pct_rho09_ruleoff_neerw,costpush_1pct_ruleoff_neerw,prod_1pct_phased_ruleoff_neerw}
for v in "$@"; do L=${v%%:*}; ST=${v#*:}; mkdir -p $OUT/$L/dump
  COMPARM_ONLY=$ARMS COMPARM_REGIMES=R0 COMPARM_OUTDIR=$OUT/$L COMPARM_SUFFIX=$L COMPARM_DUMP=$OUT/$L/dump COMPARM_SET="$ST" $M -batch "addpath('$DY'); addpath('$HERE'); cd('$C/auspac/model'); comparator_arms_probe" > $OUT/$L.log 2>&1
  echo "[$(date '+%H:%M:%S')] $L ($ST): $(tail -1 $OUT/$L/comparator_arms_report_$L.txt | cut -c1-80)" >> $G/evidence/trial.log
done
echo "TRIAL DONE $(date '+%H:%M:%S')" >> $G/evidence/trial.log
