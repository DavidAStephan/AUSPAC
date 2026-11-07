#!/bin/zsh
# ise3_light.sh -- programme IS batch E3 (ruling R419, register §1.-1148): rows M6b + DW-E applied to the LIVE tree, then THE LIGHT BATTERY
# (auspac/run_light.sh, tag ISEL5): apply_E3.py, the deflator build, then pilot, recalibration, the class table in three regimes -- the
# test is convergence; the IRFs are read. A backup of auspac/ (without the ledger) and data/ is taken first, so a batch that does not converge is restored, not hand-reverted. Judge by the tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/industry_setup_2026-11-06
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; TAG=${IS_TAG:-ISEL5}
BK=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/353c7fe1-402e-4e17-b93f-70f561a67c68/scratchpad/ise3_backup.tgz
EV=$P/evidence/ise3_light; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "ISE3: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "ISE3 START $(date '+%m-%d %H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod)"
tar czf $BK --exclude 'auspac/ledger' auspac data || stop "backup"; say "backup $BK $(du -h $BK | cut -f1)"
python3 $P/tools/apply_E3.py --root $REPO >> $LOG 2>&1 || stop "apply_E3"
( cd data && python3 build_industry_deflators_q.py 2>/dev/null | grep -E "M6b|C1 nonmarket|C1 dwellings|C6|DONE" ) >> $LOG
grep -q "INDUSTRY DEFLATORS: DONE" data/au_industry_deflators_q_report.txt || stop "the deflator build"
say "---- $(date '+%H:%M:%S') LIGHT BATTERY $TAG"
zsh auspac/run_light.sh $TAG > $EV/light_$TAG.log 2>&1
grep -h "^L[0-9]\|^LIGHT" auspac/ledger/logs/${TAG}.light.txt | cut -c1-240 >> $LOG
grep -h "ROW DW-E" auspac/ledger/logs/${TAG}_pilot.log | sort -u | cut -c1-220 >> $LOG
grep -q "^LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done || stop "not converged (read auspac/ledger/logs/${TAG}.light.txt)"
say "ISE3 END $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
