#!/bin/zsh
# df_land.sh -- PROGRAMME DF LIVE LANDING (ruling R427, register §1.-1158): apply_DF.py on the live tree (the demand and VA deflators in FR-BDF form,
# re-estimated in the pilot; one batch, Tier D first (DFA), no screen under R417/R418), THE LIGHT BATTERY (R418, tag DFL1), the FULL
# long-run probe (Check RP reads it), the deflator Tier 0 (R426 tool), the sector probe and the LANDING example set. Backup first. Judge by the tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; D=$REPO/research/model_build/prices/deflators_frbdf_2026-11-08; DW=$REPO/research/model_build/wage_price/va_price_ulc_scope_2026-11-07
source $REPO/auspac/aux/auspac_env.sh; TAG=${DF_TAG:-DFL1}
BK=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/353c7fe1-402e-4e17-b93f-70f561a67c68/scratchpad/df_backup.tgz
EV=$D/evidence/df_land; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "DF LAND: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "DF LAND START $(date '+%m-%d %H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod)"
tar czf $BK --exclude 'auspac/ledger' auspac data || stop "backup"; say "backup $BK $(du -h $BK | cut -f1)"
python3 $D/tools/apply_DF.py --root $REPO >> $LOG 2>&1 || stop "apply_DF"
say "---- $(date '+%H:%M:%S') LIGHT BATTERY $TAG"
zsh auspac/run_light.sh $TAG > $EV/light_$TAG.log 2>&1
grep -h "^L[0-9]\|^LIGHT" auspac/ledger/logs/${TAG}.light.txt | grep -v "^L5   SIGN\|^L5   MOVE\|more SIGN\|more MOVE" | cut -c1-240 >> $LOG
grep -h "ROW DF\|<- ESTIMATED (ROW DF\|<- CALIBRATED (ROW DF\|(1[ab])\|(3[abc])\|(4)\|anchor shares" auspac/ledger/logs/${TAG}_pilot.log | awk '!s[$0]++' | cut -c1-230 >> $LOG
grep -q "^LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done || stop "not converged (read auspac/ledger/logs/${TAG}.light.txt)"
say "---- $(date '+%H:%M:%S') the FULL long-run probe and the deflator Tier 0"
$AUSPAC_MATLAB -batch "run('auspac/probes/run_lr_probe.m')" > auspac/ledger/logs/${TAG}_lr.log 2>&1
grep -h "^LR NEUTRALITY PROBE" auspac/probes/lr_neutrality_report.txt | cut -c1-200 >> $LOG; grep -h "FAIL" auspac/probes/lr_neutrality_report.txt | grep "^  LRROW" | cut -c1-170 >> $LOG
cp auspac/probes/lr_neutrality_report.txt $EV/lr_neutrality_full_$TAG.txt
python3 auspac/aux/check_relative_prices.py 2>&1 | tail -1 | cut -c1-230 >> $LOG
$AUSPAC_MATLAB -batch "addpath('$DW/tools'); deflator_t0('$REPO', '$EV/deflator_t0_$TAG.txt')" > $EV/deflator_t0.log 2>&1; grep -E "^==|AU_P_QDW_LEVEL|AU_P_QG_L|CPI" $EV/deflator_t0_$TAG.txt >> $LOG
say "---- $(date '+%H:%M:%S') sector probe and the LANDING example set"
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1
say "SECTOR PROBE: $(head -3 auspac/probes/sector_layer_report.txt | tr '\n' ' ' | cut -c1-160) | $(python3 auspac/aux/check_sector_layer.py 2>&1 | grep '^CHECK' | tail -1 | cut -c1-200) | $(python3 auspac/aux/check_io_account.py 2>&1 | grep '^CHECK' | tail -1 | cut -c1-160) $(date '+%H:%M:%S')"
for S in auspac/scenario/specs/EXAMPLE_*.json; do
  N=$(basename $S .json); zsh auspac/scenario/run_scenario.sh $S > $EV/$N.log 2>&1
  say "$N: $(grep -hE 'WALLS (PASS|FAIL)|SCENARIO.*(DONE|FAIL)' $EV/$N.log | tail -1 | cut -c1-160) $(date '+%H:%M:%S')"
done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -2 | cut -c1-220 >> $LOG
say "DF LAND END $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
