#!/bin/zsh
# wp_land.sh -- WP3 LIVE LANDING (rulings R423/R424/R425, register §1.-1153..-1155): apply_WP3b.py on the live tree (the market VA price as the pure
# markup over trend ULC, the wage-side real-wage correction removed, speed 0.05, the FR-BDF anchor term derived in prices.m and its MCE value derived
# in build_joint_mce), then THE LIGHT BATTERY (R418, tag WPL1), then the long-run neutrality reads clone run 3 passed (R0 4 arms, MCE + HY LR4),
# then the sector probe and the LANDING example set. A backup of auspac/ (without the ledger) and data/ is taken first. Judge by the tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; D=$REPO/research/model_build/wage_price/va_price_ulc_scope_2026-11-07
source $REPO/auspac/aux/auspac_env.sh; TAG=${WP_TAG:-WPL1}
BK=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/353c7fe1-402e-4e17-b93f-70f561a67c68/scratchpad/wp_land_backup.tgz
EV=$D/evidence/wp_land; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "WP LAND: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "WP LAND START $(date '+%m-%d %H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod)"
tar czf $BK --exclude 'auspac/ledger' auspac data || stop "backup"; say "backup $BK $(du -h $BK | cut -f1)"
python3 $D/tools/apply_WP3b.py --root $REPO >> $LOG 2>&1 || stop "apply_WP3b"
say "---- $(date '+%H:%M:%S') LIGHT BATTERY $TAG"
zsh auspac/run_light.sh $TAG > $EV/light_$TAG.log 2>&1
grep -h "^L[0-9]\|^LIGHT" auspac/ledger/logs/${TAG}.light.txt | grep -v "^L5   SIGN\|^L5   MOVE\|more SIGN\|more MOVE" | cut -c1-240 >> $LOG
grep -h "ROW WP3\|anchor coefficient\|ANCHOR TEST au_ecm_pac_pq\|ANCHOR TEST au_pq_pac_L1" auspac/ledger/logs/${TAG}_pilot.log | sort -u | cut -c1-230 >> $LOG
grep -q "^LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done || stop "not converged (read auspac/ledger/logs/${TAG}.light.txt)"
say "---- $(date '+%H:%M:%S') long-run neutrality: R0 4 arms, MCE + HY LR4"
MINI_REGIMES=R0 MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm zsh auspac/run_mini.sh ${TAG}M > $EV/lr_r0.log 2>&1
grep -h "LR NEUTRALITY PROBE" $EV/lr_r0.log | tail -1 | cut -c1-200 >> $LOG; grep -h "FAIL" $EV/lr_r0.log | grep "Q(T)" | sort -u | cut -c1-170 >> $LOG
MINI_REGIMES=MCE MINI_ARMS=eps_pibar_perm zsh auspac/run_mini.sh ${TAG}C > $EV/lr_mce.log 2>&1
grep -h "LR NEUTRALITY PROBE" $EV/lr_mce.log | tail -1 | cut -c1-200 >> $LOG; grep "LRROW | LR4 | eps_pibar_perm | MCE | real_wage" auspac/probes/lr_neutrality_report.txt | cut -c1-160 >> $LOG
MINI_REGIMES=HY MINI_ARMS=eps_pibar_perm zsh auspac/run_mini.sh ${TAG}H > $EV/lr_hy.log 2>&1
grep -h "LR NEUTRALITY PROBE" $EV/lr_hy.log | tail -1 | cut -c1-200 >> $LOG; grep "LRROW | LR4 | eps_pibar_perm | HY | real_wage" auspac/probes/lr_neutrality_report.txt | cut -c1-160 >> $LOG
say "---- $(date '+%H:%M:%S') sector probe and the LANDING example set"
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1
say "SECTOR PROBE: $(head -3 auspac/probes/sector_layer_report.txt | tr '\n' ' ' | cut -c1-160) | $(python3 auspac/aux/check_sector_layer.py 2>&1 | grep '^CHECK' | tail -1 | cut -c1-200) | $(python3 auspac/aux/check_io_account.py 2>&1 | grep '^CHECK' | tail -1 | cut -c1-160) $(date '+%H:%M:%S')"
for S in auspac/scenario/specs/EXAMPLE_*.json; do
  N=$(basename $S .json); zsh auspac/scenario/run_scenario.sh $S > $EV/$N.log 2>&1
  say "$N: $(grep -hE 'WALLS (PASS|FAIL)|SCENARIO.*(DONE|FAIL)' $EV/$N.log | tail -1 | cut -c1-160) $(date '+%H:%M:%S')"
done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -2 | cut -c1-220 >> $LOG
say "WP LAND END $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
