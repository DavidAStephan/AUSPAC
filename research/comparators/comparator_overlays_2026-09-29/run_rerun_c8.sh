#!/bin/zsh
# run_rerun_c8.sh -- ROW IR5.1 (C8, R169, register §1.-720): re-run the comparator arms whose belief partner now receives the open-loop
# path (the rule-off rate hold and the forward-guidance arms), in every regime they run in. Suffix 'ir1_c8_*', so
# `merge_batches.py --only ir1_` replaces their earlier IR1 rows. Sequential; judge by each report's rows and BELIEF-TRACK token.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; HERE=$REPO/research/comparators/comparator_overlays_2026-09-29; LOG=$HERE/batch_logs
M=/Applications/MATLAB_R2026a.app/bin/matlab; export PF_SETUP_CACHE=1
run_batch() { COMPARM_REGIMES=$1 COMPARM_SUFFIX=$2 COMPARM_ONLY=$3 caffeinate -i $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); addpath('$HERE'); cd('$REPO/dd_twin/model'); comparator_arms_probe" > $LOG/$2.log 2>&1; echo "[$(date '+%H:%M:%S')] $2: $(grep -c 'relres\|^R0 ' $HERE/comparator_arms_report_$2.txt) rows, $(grep -c 'FAILED\|REFUSED\|ABSENT' $HERE/comparator_arms_report_$2.txt) failed, DONE=$(grep -c 'COMPARATOR ARMS PROBE: DONE' $HERE/comparator_arms_report_$2.txt)"; }
A=mon_100bp_16q_ruleoff,mon_100bp_16q_ruleoff_neerw
run_batch R0 ir1_c8_r0 $A
run_batch MCE ir1_c8_mce $A,fg_25bp_1q,fg_25bp_2q,fg_25bp_4q,fg_25bp_8q
run_batch HY ir1_c8_hy $A
echo "C8 DONE"
