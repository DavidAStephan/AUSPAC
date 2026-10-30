#!/bin/zsh
# rvx3_chain.sh -- the landing battery RVXL3 for R375 + R379 + R380 + R381 + R384 under R385 (§1.-1086: LR4/eps_pibar_perm/MCE/AU_K joins the R143
# family) after RVXL1 (D5 W3e, R376) and RVXL2 (D0, that row) killed. The model is live (joint 0b951ee2b478): pre-checks -> LANDING BATTERY RVXL3 ->
# the landing example set -> sector probe -> comparator sentinel -> guard sweep. A STOP halts. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/review_fixes_workflow_2026-10-27
source $REPO/auspac/aux/auspac_env.sh; TAG=RVXL3
EV=$P/evidence/rvx3; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "RVX3 CHAIN: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "RVX3 CHAIN START $(date '+%m-%d %H:%M:%S') | live blob $(git hash-object auspac/model/consumption_joint.mod) | head $(git rev-parse --short HEAD) | swap $(sysctl -n vm.swapusage)"
python3 auspac/aux/model_facts.py --check >> $LOG 2>&1 || stop "model object stale"
python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "Check RC"
python3 auspac/aux/check_unread_params.py >> $LOG 2>&1
# ---------------- landing battery
say "---- $(date '+%H:%M:%S') LANDING BATTERY $TAG | swap $(sysctl -n vm.swapusage)"
# R385 (§1.-1086): the key equals RVXL2's; the scoring instrument (check_lr_neutrality.py + lr_pin.txt, outside the key) changed and the principal asked for a re-battery
BATTERY_FORCE=1 zsh auspac/run_step_fast.sh $TAG > $EV/battery_$TAG.log 2>&1
[ -f auspac/ledger/$TAG.done ] || stop "no $TAG.done (read battery_$TAG.log)"
grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY\|GUARD SWEEP" auspac/ledger/$TAG.done | cut -c1-240 >> $LOG
say "---- $(date '+%H:%M:%S') battery done | swap $(sysctl -n vm.swapusage)"
grep -q "THREE-REGIME SCOREBOARD: NO KILL" auspac/ledger/$TAG.done || stop "$TAG is not NO KILL (read every D-row)"
# ---------------- landing examples (Check SCN S3 live class) + sector probe
say "---- $(date '+%H:%M:%S') landing examples + sector probe"
for s in auspac/scenario/specs/EXAMPLE_*.json; do zsh auspac/scenario/run_scenario.sh $s > $EV/ex_$(basename $s .json).log 2>&1; head -1 auspac/scenario/out/$(python3 -c "import json,sys;print(json.load(open('$s'))['name'])")/report.txt >> $LOG; done
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1; python3 auspac/aux/check_sector_layer.py >> $LOG 2>&1
# ---------------- comparator sentinel (T2-x)
say "---- $(date '+%H:%M:%S') comparator sentinel $TAG"
zsh research/comparators/comparator_overlays_2026-09-29/run_rerun_sentinel.sh $TAG > $EV/sentinel.log 2>&1
python3 research/comparators/comparator_overlays_2026-09-29/sentinel_compare.py $TAG > $EV/sentinel_compare.txt 2>&1; tail -5 $EV/sentinel_compare.txt >> $LOG
zsh auspac/aux/run_guard_sweep.sh > $EV/guard_sweep.txt 2>&1; grep '!\|GUARD SWEEP' $EV/guard_sweep.txt >> $LOG
say "RVX3 CHAIN END $(date '+%m-%d %H:%M:%S')"
