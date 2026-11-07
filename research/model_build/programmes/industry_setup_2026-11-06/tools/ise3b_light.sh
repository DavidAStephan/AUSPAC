#!/bin/zsh
# ise3b_light.sh -- ruling R420 (register §1.-1149): on the ISEL5 tree (batch E3, M6b + DW-E), the dwellings price law's phi IMPOSED 0 and rho
# re-estimated with it fixed (apply_E3b.py), then THE LIGHT BATTERY (auspac/run_light.sh, tag ISEL6). A backup of auspac/ (without the ledger) and
# data/ is taken first. Judge by the tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/industry_setup_2026-11-06
source $REPO/auspac/aux/auspac_env.sh; TAG=${IS_TAG:-ISEL6}
BK=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/353c7fe1-402e-4e17-b93f-70f561a67c68/scratchpad/ise3b_backup.tgz
EV=$P/evidence/ise3b_light; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "ISE3B: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "ISE3B START $(date '+%m-%d %H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod)"
tar czf $BK --exclude 'auspac/ledger' auspac data || stop "backup"; say "backup $BK $(du -h $BK | cut -f1)"
python3 $P/tools/apply_E3b.py --root $REPO >> $LOG 2>&1 || stop "apply_E3b"
say "---- $(date '+%H:%M:%S') LIGHT BATTERY $TAG"
zsh auspac/run_light.sh $TAG > $EV/light_$TAG.log 2>&1
grep -h "^L[0-9]\|^LIGHT" auspac/ledger/logs/${TAG}.light.txt | cut -c1-240 >> $LOG
grep -h "ROW DW-E" auspac/ledger/logs/${TAG}_pilot.log | sort -u | cut -c1-260 >> $LOG
grep -q "^LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done || stop "not converged (read auspac/ledger/logs/${TAG}.light.txt)"
say "ISE3B END $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
