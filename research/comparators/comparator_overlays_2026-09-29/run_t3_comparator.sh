#!/bin/zsh
# run_t3_comparator.sh <TAG> -- THE PHASE-CLOSE COMPARATOR, TRIMMED (ruling R417, register §1.-1145; auspac/BATTERY_TIERS.md §3, §4).
# Replaces the unconditional full re-run (run_rerun_ir10.sh, 2-3 h) at a T3 close:
#   1. the sentinel (run_rerun_sentinel.sh <TAG>: one arm per family, all three regimes, ~20-30 min) -- skipped if its three CSVs exist;
#   2. t3_comparator_select.py <TAG>: a family whose sentinel arm moved beyond max(0.01, 2 % of the record peak) is MOVED; unmapped arms always;
#   3. the MOVED families' arms re-run in full (R0 one batch; MCE and HY three arms a batch, as run_rerun_ir10.sh), suffix t3_<TAG>_*;
#   4. merge_batches.py --over t3_<TAG>: the re-run rows replace theirs in auspac_ddform.csv, the cited families keep their rows;
#   5. comparator_provenance.txt: one block per T3 naming the model, the re-run families and the CITED families (never implied).
# All families moved => this IS the full re-run (every arm in the list); nothing is cited. T3_FULL=1 forces the full re-run. Judge by the tokens.
set -u
TAG=${1:?usage: run_t3_comparator.sh <TAG>}
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"; HERE=$REPO/research/comparators/comparator_overlays_2026-09-29; LOG=$HERE/batch_logs; mkdir -p $LOG
M=${AUSPAC_MATLAB:-/Applications/MATLAB_R2026a.app/bin/matlab}; DYN=${AUSPAC_DYNARE:-/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab}
export PF_SETUP_CACHE=1
BLOB=$(git -C $REPO hash-object $REPO/auspac/model/consumption_joint.mod)
run_batch() {
  echo "[$(date '+%H:%M:%S')] T3 batch $2 ($1): $3"
  COMPARM_REGIMES=$1 COMPARM_SUFFIX=$2 COMPARM_ONLY=$3 caffeinate -dims $M -batch "addpath('$DYN'); addpath('$HERE'); cd('$REPO/auspac/model'); comparator_arms_probe" > $LOG/$2.log 2>&1
  echo "[$(date '+%H:%M:%S')] T3 batch $2: $(grep -c 'FAILED\|REFUSED\|ABSENT' $HERE/comparator_arms_report_$2.txt 2>/dev/null) failed, DONE=$(grep -c 'COMPARATOR ARMS PROBE: DONE' $HERE/comparator_arms_report_$2.txt 2>/dev/null)"
}
if [ "${T3_FULL:-0}" = 1 ]; then
  RERUN=$(python3 -c "import csv; print(','.join(sorted({r['source_ref'] for r in csv.DictReader(open('$HERE/auspac_ddform.csv'))})))"); CITED=""
  echo "T3 COMPARATOR $TAG: T3_FULL=1 -- every arm re-run, nothing cited"
else
  if ! ls $HERE/auspac_ddform_sent_${TAG}_{r0,mce,hy}.csv >/dev/null 2>&1; then zsh $HERE/run_rerun_sentinel.sh $TAG; fi
  SEL=$(python3 $HERE/t3_comparator_select.py $TAG); echo "$SEL"
  echo "$SEL" | grep -q "^T3 SELECT $TAG:" || { echo "T3 COMPARATOR $TAG: STOP -- the selector did not decide"; exit 1; }
  RERUN=$(echo "$SEL" | sed -n 's/^RERUN_ARMS //p'); CITED=$(echo "$SEL" | sed -n 's/^CITED_FAMILIES //p')
fi
if [ -n "$RERUN" ]; then
  run_batch R0 t3_${TAG}_r0 "$RERUN"
  A=(${(s:,:)RERUN}); i=1; b=1
  while [ $i -le ${#A} ]; do G=${(j:,:)A[$i,$((i+2))]}; run_batch MCE t3_${TAG}_mce_$b "$G"; run_batch HY t3_${TAG}_hy_$b "$G"; i=$((i+3)); b=$((b+1)); done
  NE=0; for r in $HERE/comparator_arms_report_t3_${TAG}_*.txt; do grep -q 'COMPARATOR ARMS PROBE: DONE' $r || NE=$((NE+1)); done
  [ $NE = 0 ] || { echo "T3 COMPARATOR $TAG: STOP -- $NE batch report(s) without DONE; nothing merged"; exit 1; }
  python3 $HERE/merge_batches.py --over t3_${TAG} | tail -2
fi
{ echo "== T3 $TAG $(date '+%Y-%m-%d %H:%M') model $BLOB"
  echo "RERUN (rows from this model): ${RERUN:-none}"
  echo "CITED families (rows kept from their last run; the sentinel on this model was within max(0.01, 2 % of peak)): ${CITED:-none}"; } >> $HERE/comparator_provenance.txt
echo "T3 COMPARATOR $TAG: DONE -- re-ran $(echo ${RERUN:-} | tr ',' '\n' | grep -c .) arm(s), cited families: ${CITED:-none}; provenance appended to comparator_provenance.txt"
