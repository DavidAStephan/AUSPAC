#!/bin/zsh
# xd_land.sh -- PROGRAMME XD LANDING (rows XD0 + XD1, DESIGN.md; register §1.-1166): apply_XD.py is ALREADY applied to the live tree (git parent
# 49eb82556 is the fallback). The principal asked for typed export deflators; one batch, no screen (R417/R418): THE LIGHT BATTERY (tag XDL1; the
# pilot is its L1 and re-estimates everything), the FULL long-run probe, the XD path probe (commodity trend, world farm price, bulk wedge; R0 T 200),
# the sector probe, the LANDING example set. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; D=$REPO/research/blocks/trade_fx/export_deflators_2026-11-10
source $REPO/auspac/aux/auspac_env.sh; TAG=${XD_TAG:-XDL1}
EV=$D/evidence/xd_land; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "XD LAND: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
grep -q "\[name='AU_PI_XRES'\]" auspac/blocks/prices.mod || stop "apply_XD is not applied"
say "XD LAND START $(date '+%m-%d %H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | $(git diff --stat | tail -1)"
say "---- $(date '+%H:%M:%S') LIGHT BATTERY $TAG"
zsh auspac/run_light.sh $TAG > $EV/light_$TAG.log 2>&1
grep -h "^L[0-9]\|^LIGHT" auspac/ledger/logs/${TAG}.light.txt | grep -v "^L5   SIGN\|^L5   MOVE\|more SIGN\|more MOVE" | cut -c1-240 >> $LOG
grep -h "PROGRAMME XD\|ROW XD0\|\[XRES\]\|\[XAG\]\|\[XNR\]\|au_px[rna]_" auspac/ledger/logs/${TAG}_pilot.log | awk '!s[$0]++' | cut -c1-240 >> $LOG
grep -c -F "[name='AU_PI_XRES']" auspac/model/consumption_joint.mod auspac/model/consumption_joint_hyb.mod auspac/model/consumption_joint_mce.mod >> $LOG
grep -q "^LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done || stop "not converged (read auspac/ledger/logs/${TAG}.light.txt and ${TAG}_pilot.log)"
say "---- $(date '+%H:%M:%S') the FULL long-run probe"
$AUSPAC_MATLAB -batch "run('auspac/probes/run_lr_probe.m')" > auspac/ledger/logs/${TAG}_lr.log 2>&1
grep -h "^LR NEUTRALITY PROBE" auspac/probes/lr_neutrality_report.txt | cut -c1-200 >> $LOG; grep -h "FAIL" auspac/probes/lr_neutrality_report.txt | grep "^  LRROW" | cut -c1-170 >> $LOG
cp auspac/probes/lr_neutrality_report.txt $EV/lr_neutrality_full_$TAG.txt
python3 auspac/aux/check_relative_prices.py 2>&1 | tail -1 | cut -c1-230 >> $LOG
say "---- $(date '+%H:%M:%S') XD path probe (R0, T 200)"
XDP_T=200 XDP_OUT=$EV/xd_paths_$TAG.csv $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); addpath('$D/tools'); cd('$REPO/auspac/model'); xd_path_probe" > $EV/xd_path_probe.log 2>&1
grep -h "XD PATH PROBE\|skipped" $EV/xd_path_probe.log >> $LOG || say "XD PATH PROBE: INCOMPLETE"
say "---- $(date '+%H:%M:%S') sector probe and the LANDING example set"
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1
say "SECTOR PROBE: $(python3 auspac/aux/check_sector_layer.py 2>&1 | grep '^CHECK' | tail -1 | cut -c1-200) | $(python3 auspac/aux/check_io_account.py 2>&1 | grep '^CHECK' | tail -1 | cut -c1-200) $(date '+%H:%M:%S')"
for S in auspac/scenario/specs/EXAMPLE_*.json; do
  N=$(basename $S .json); zsh auspac/scenario/run_scenario.sh $S > $EV/$N.log 2>&1
  say "$N: $(grep -hE 'WALLS (PASS|FAIL)|SCENARIO.*(DONE|FAIL)' $EV/$N.log | tail -1 | cut -c1-160) $(date '+%H:%M:%S')"
done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -2 | cut -c1-220 >> $LOG
say "XD LAND END $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
