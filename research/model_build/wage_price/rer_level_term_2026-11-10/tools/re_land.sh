#!/bin/zsh
# re_land.sh -- ROW RE LIVE LANDING (ruling R433, the principal 2026-11-10: "Land the RER fix"): apply_RE.py is ALREADY applied to the live tree
# (git parent 88476043c is the fallback). No screen (one-row batch, R417/R418): THE LIGHT BATTERY (tag REL1), the FULL long-run probe, the arm
# dump (home-only + world demand, R0/MCE/HY), the permanent commodity-trend path probe to Q400, the sector probe, the LANDING example set.
# Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; D=$REPO/research/model_build/wage_price/rer_level_term_2026-11-10
T2=$REPO/research/blocks/trade_fx/supply_trade_diagnostics_2026-11-09/tools
SP=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/353c7fe1-402e-4e17-b93f-70f561a67c68/scratchpad
source $REPO/auspac/aux/auspac_env.sh; TAG=${RE_TAG:-REL1}
EV=$D/evidence/re_land; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "RE LAND: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
grep -q "au_pq_rer\*AU_RER_PQ_EQ(-1)" auspac/blocks/prices.mod || stop "apply_RE is not applied"
say "RE LAND START $(date '+%m-%d %H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | $(git diff --stat | tail -1)"
say "---- $(date '+%H:%M:%S') LIGHT BATTERY $TAG"
zsh auspac/run_light.sh $TAG > $EV/light_$TAG.log 2>&1
grep -h "^L[0-9]\|^LIGHT" auspac/ledger/logs/${TAG}.light.txt | grep -v "^L5   SIGN\|^L5   MOVE\|more SIGN\|more MOVE" | cut -c1-240 >> $LOG
grep -h "ROW RE" auspac/ledger/logs/${TAG}_pilot.log | awk '!s[$0]++' | cut -c1-230 >> $LOG
grep -c -F "au_pq_rer*AU_RER_PQ_EQ(-1)" auspac/model/consumption_joint.mod auspac/model/consumption_joint_hyb.mod auspac/model/consumption_joint_mce.mod >> $LOG
grep -q "^LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done || stop "not converged (read auspac/ledger/logs/${TAG}.light.txt)"
say "---- $(date '+%H:%M:%S') the FULL long-run probe"
$AUSPAC_MATLAB -batch "run('auspac/probes/run_lr_probe.m')" > auspac/ledger/logs/${TAG}_lr.log 2>&1
grep -h "^LR NEUTRALITY PROBE" auspac/probes/lr_neutrality_report.txt | cut -c1-200 >> $LOG; grep -h "FAIL" auspac/probes/lr_neutrality_report.txt | grep "^  LRROW" | cut -c1-170 >> $LOG
cp auspac/probes/lr_neutrality_report.txt $EV/lr_neutrality_full_$TAG.txt
python3 auspac/aux/check_relative_prices.py 2>&1 | tail -1 | cut -c1-230 >> $LOG
say "---- $(date '+%H:%M:%S') arm dump (R0, MCE, HY)"
OUT=$SP/re_dump REGS=R0,MCE,HY ARMS=prod_perm_endo,wdr_1pct_permanent zsh $T2/run_dump.sh >> $LOG 2>&1
say "---- $(date '+%H:%M:%S') commodity-trend path probe, R0, T=400"
TOTP_T=400 TOTP_OUT=$D/evidence/tot_paths400_REL1.csv $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); addpath('$D/tools'); cd('$REPO/auspac/model'); tot_path_probe" > $EV/tot_probe.log 2>&1
grep -h "TOT PATH PROBE" $EV/tot_probe.log >> $LOG || say "TOT PATH PROBE: INCOMPLETE"
say "---- $(date '+%H:%M:%S') sector probe and the LANDING example set"
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1
say "SECTOR PROBE: $(head -3 auspac/probes/sector_layer_report.txt | tr '\n' ' ' | cut -c1-160) | $(python3 auspac/aux/check_sector_layer.py 2>&1 | grep '^CHECK' | tail -1 | cut -c1-200) | $(python3 auspac/aux/check_io_account.py 2>&1 | grep '^CHECK' | tail -1 | cut -c1-160) $(date '+%H:%M:%S')"
for S in auspac/scenario/specs/EXAMPLE_*.json; do
  N=$(basename $S .json); zsh auspac/scenario/run_scenario.sh $S > $EV/$N.log 2>&1
  say "$N: $(grep -hE 'WALLS (PASS|FAIL)|SCENARIO.*(DONE|FAIL)' $EV/$N.log | tail -1 | cut -c1-160) $(date '+%H:%M:%S')"
done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -2 | cut -c1-220 >> $LOG
say "RE LAND END $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
