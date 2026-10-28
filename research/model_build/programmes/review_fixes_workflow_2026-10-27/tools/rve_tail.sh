#!/bin/zsh
# rve_tail.sh -- PREREG_RVE.md Addendum C: batch E WITHOUT R366 (RVEL1 KILL at D5), the battery tail only.
# Derived from rve_chain.sh -- PROGRAMME RV batch E (PREREG_RVE.md; principal's rulings R364-R367, R370, register §1.-1059): clone -> apply -> C1 (exact
# declaration sets) -> ROW SCREEN (S1 pilot .. S6 PF gates with the planted control) -> live apply -> pilot (blob = clone's) -> export -> recal
# -> LANDING BATTERY RVEL1 -> landing examples -> sector probe -> sweep. A STOP halts. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/review_fixes_workflow_2026-10-27
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; TAG=RVEL2
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/rve; C=$SCR/AUSPAC
EV=$P/evidence/rve; mkdir -p $EV; LOG=$EV/chain_RVEL2.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "RVE TAIL: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "RVE CHAIN START $(date '+%m-%d %H:%M:%S') | live blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
[[ $(git hash-object auspac/model/consumption_joint.mod) == e473b01992e988326192297e7d4e55f0ec8c79eb ]] || stop "live joint is not RVEL1's e473b01992e9"
grep -q "R366" auspac/model/build_joint_mce.m && stop "R366 still in build_joint_mce.m"
# ---------------- landing battery
say "---- $(date '+%H:%M:%S') LANDING BATTERY $TAG | swap $(sysctl -n vm.swapusage)"
zsh auspac/run_step_fast.sh $TAG > $EV/battery_$TAG.log 2>&1
[ -f auspac/ledger/$TAG.done ] || stop "no $TAG.done (read battery_$TAG.log)"
grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY\|GUARD SWEEP" auspac/ledger/$TAG.done | cut -c1-240 >> $LOG
grep -q "THREE-REGIME SCOREBOARD: NO KILL" auspac/ledger/$TAG.done || stop "$TAG is not NO KILL (read every D-row)"
# ---------------- landing examples (Check SCN S3 live class) + sector probe
say "---- $(date '+%H:%M:%S') landing examples + sector probe"
for s in auspac/scenario/specs/EXAMPLE_*.json; do zsh auspac/scenario/run_scenario.sh $s > $EV/ex_$(basename $s .json).log 2>&1; head -1 auspac/scenario/out/$(python3 -c "import json,sys;print(json.load(open('$s'))['name'])")/report.txt >> $LOG; done
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1; python3 auspac/aux/check_sector_layer.py >> $LOG 2>&1
zsh auspac/aux/run_guard_sweep.sh 2>&1 | grep '!\|GUARD SWEEP' >> $LOG
say "RVE TAIL END $(date '+%m-%d %H:%M:%S')"
