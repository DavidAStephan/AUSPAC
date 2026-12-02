#!/bin/zsh
# cand_run.sh <LABEL> -- one Tier D candidate run for the 2026-12-02 review (CANDIDATES.md). Reads only; never a .done, never the live tree.
# The caller sets DEV_SET / DEV_PATCH / DEV_MCE / DEV_REGIMES / DEV_CERTS / DEV_LR_ARMS / DEV_SKIP_LR in the environment.
# Guards: no other MATLAB alive; not on battery below 30 %; the label unused. Output: evidence/cand/<LABEL>.out (+ the run's own logs copied).
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; C=$REPO/research/audits_reviews/rdp_feedback_2026-12-02/evidence/cand; L=${1:?label}
cd $REPO
pgrep -fl 'MATLAB_R20[2]6a' && { echo "STOP: a MATLAB is alive"; exit 2; }
B=$(pmset -g batt | grep -o '[0-9]*%' | head -1 | tr -d '%'); SRC=$(pmset -g batt | head -1)
if echo "$SRC" | grep -q Battery && [ "${B:-100}" -lt 30 ]; then echo "STOP: on battery at ${B} %"; exit 3; fi
ls ~/AUSPAC_devws/auspac/ledger/logs 2>/dev/null | grep -q "_${L}_" && { echo "STOP: label $L already used"; exit 4; }
echo "CAND $L START $(date '+%m-%d %H:%M:%S') | ${SRC} ${B}% | DEV_SET=${DEV_SET:-} DEV_PATCH=${DEV_PATCH:-} DEV_MCE=${DEV_MCE:-0} DEV_REGIMES=${DEV_REGIMES:-} DEV_CERTS=${DEV_CERTS:-} DEV_LR_ARMS=${DEV_LR_ARMS:-} DEV_SKIP_LR=${DEV_SKIP_LR:-0}" | tee $C/$L.out
DEV_PATHS=$C/${L}_paths.txt caffeinate -ims zsh auspac/run_dev.sh $L >> $C/$L.out 2>&1
for f in ~/AUSPAC_devws/auspac/ledger/logs/DEV_${L}_*; do cp $f $C/; done
cp ~/AUSPAC_devws/auspac/ledger/logs/MINI_DEV_${L}_* $C/ 2>/dev/null
# the LR probe's full report (every LRROW) is overwritten by the next run in the workspace: keep this run's copy (the LAST variant's)
R=~/AUSPAC_devws/auspac/probes/lr_neutrality_report.txt
if [ "${DEV_SKIP_LR:-0}" != 1 ] && [ -f $R ]; then cp $R $C/${L}_lr_report.txt; echo "LR report copied: $(sed -n 2p $R | cut -c1-90)" >> $C/$L.out; fi
echo "CAND $L END $(date '+%m-%d %H:%M:%S')" >> $C/$L.out
grep -E "DEV $L:|DIFF|edited joint|DEV_SET|PATCH|LR NEUTRALITY|FAIL|CACHE|cached|variant" $C/$L.out | cut -c1-220
