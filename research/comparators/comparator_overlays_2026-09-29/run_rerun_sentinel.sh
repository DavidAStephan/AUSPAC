#!/bin/zsh
# run_rerun_sentinel.sh -- THE SENTINEL COMPARATOR SUBSET (2026-10-07, lean-battery rule; auspac/BATTERY_TIERS.md §4).
#
# WHY. The full comparator re-run (run_rerun_ir10.sh: 84 arms x 3 regimes, 38 batches) takes 2-3 h and was being run as a per-row
# hand act. A row's prereg names the arm FAMILIES it can reach; those families are re-run in full by the row (COMPARM_ONLY). This
# driver runs ONE arm per family in all three regimes (about 8 x 3 cells, ~20-30 min) as the standing cross-check that a row did not
# move a family it did not pre-register. The FULL re-run is owed at a phase close (DB9.2) and nowhere else.
#
# WHAT IT WRITES. Batch reports and CSV rows with suffix `sent_<TAG>_*` beside the record ones. ⛔ IT NEVER MERGES: merge_batches.py
# is a FRESH merge that rewrites auspac_ddform.csv, the record; a sentinel is compared against the record, not written into it.
# Compare with:  python3 sentinel_compare.py <TAG>   (prints, per arm/regime/variable, the record peak, the sentinel peak, the
# difference; a difference beyond the solver floor on an arm the row did not pre-register is a finding for the row's adjudication).
#
# USAGE:  zsh research/comparators/comparator_overlays_2026-09-29/run_rerun_sentinel.sh <TAG>
#         SENTINEL_ARMS=a,b,c zsh ... <TAG>      # a different sentinel set (say why in the row)
set -u
TAG=${1:?usage: run_rerun_sentinel.sh <TAG>}
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
LOG=$HERE/batch_logs; mkdir -p $LOG
M=${AUSPAC_MATLAB:-/Applications/MATLAB_R2026a.app/bin/matlab}
DYN=${AUSPAC_DYNARE:-/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab}
export PF_SETUP_CACHE=1
# one arm per family: monetary, fiscal, world demand, exchange rate, oil, term premium, productivity, cost-push
ARMS=${SENTINEL_ARMS:-mon_100bp,fisc_1pct_sustained_fxfix,wdr_1pct_permanent,fx_10pct_8q_ruleoff,oil_10pct_8q_ruleoff,tp_100bp_rho06,prod_1pct_sustained_fxfix,costpush_1pct_ruleoff}
run_batch() {
  echo "[$(date '+%H:%M:%S')] sentinel batch $2 ($1): $3"
  COMPARM_REGIMES=$1 COMPARM_SUFFIX=$2 COMPARM_ONLY=$3 caffeinate -i $M -batch "addpath('$DYN'); addpath('$HERE'); cd('$REPO/auspac/model'); comparator_arms_probe" > $LOG/$2.log 2>&1
  echo "[$(date '+%H:%M:%S')] sentinel batch $2 exit $? : $(grep -c 'relres\|^R0 ' $HERE/comparator_arms_report_$2.txt 2>/dev/null) rows, $(grep -c 'FAILED\|REFUSED\|ABSENT' $HERE/comparator_arms_report_$2.txt 2>/dev/null) failed/refused/absent"
}
run_batch R0  sent_${TAG}_r0  "$ARMS"
run_batch MCE sent_${TAG}_mce "$ARMS"
run_batch HY  sent_${TAG}_hy  "$ARMS"
echo "[$(date '+%H:%M:%S')] SENTINEL DONE for $TAG -- NOT merged (by design). Compare: python3 $HERE/sentinel_compare.py $TAG"
