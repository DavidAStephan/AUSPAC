#!/bin/zsh
# fwv_t3_close.sh -- the T3 close owed for rows DV, FW, CT, NW and FWV (R404; principal 2026-11-04: "do the t3 close"), on the record FWVL1 (668810a0e826).
# The live identity key equals FWVL1's (R97: no battery owed), so the close token FWVC1 is sealed BY CITATION (seal_phase_close.py, R239) and moves
# Check SCN's record anchor; then everything a T3 close regenerates on the record (BATTERY_TIERS.md §3/§4):
#   (1) the 8 landing and 10 PHASE example reports (Check SCN S3/S6/S8); (2) the sector probe and the account check;
#   (3) the FULL comparator re-run, merged, overlaid, summarised (SUMMARY_peaks.md) and exported for the Glance page; (4) the guard sweep.
# One MATLAB at a time. Judge each leg by its own token/report, never the exit code.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/household_net_worth_2026-11-03
HERE=$REPO/research/comparators/comparator_overlays_2026-09-29; EV=$P/evidence/t3_close; mkdir -p $EV; LOG=$EV/close.log; : > $LOG; TAG=FWVC1; CITED=FWVL1
cd $REPO
say() { echo "$*" >> $LOG; }
pgrep -f MATLAB > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
git ls-files auspac/ledger | grep -q "$TAG" && { say "STOP: tag $TAG used"; exit 1; }
say "T3 CLOSE START $(date '+%m-%d %H:%M:%S') | model $(git hash-object auspac/model/consumption_joint.mod) | $(python3 auspac/aux/battery_key.py | grep '^KEY') | swap $(sysctl -n vm.swapusage)"
say "---- $(date '+%H:%M:%S') (0) close token $TAG by citation of $CITED"
python3 auspac/aux/seal_phase_close.py $TAG $CITED 1.-1128 >> $LOG 2>&1
grep -q "BATTERY TIER close" auspac/ledger/$TAG.done 2>/dev/null || { say "T3 CLOSE: STOP -- $TAG.done not written"; exit 1; }
say "---- $(date '+%H:%M:%S') (1) landing + PHASE example reports"
for s in auspac/scenario/specs/EXAMPLE_*.json auspac/scenario/specs/PHASE_*.json; do n=$(basename $s .json); zsh auspac/scenario/run_scenario.sh $s > $EV/ex_$n.log 2>&1; say "[$(date '+%H:%M:%S')] $n: $(head -1 auspac/scenario/out/$(python3 -c "import json;print(json.load(open('$s'))['name'])")/report.txt 2>/dev/null | cut -c1-120)"; done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -1 | cut -c1-200 >> $LOG
say "---- $(date '+%H:%M:%S') (2) sector probe, account"
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1; python3 auspac/aux/check_sector_layer.py >> $LOG 2>&1; python3 auspac/aux/check_io_account.py --report >> $LOG 2>&1
say "---- $(date '+%H:%M:%S') (3) full comparator re-run | swap $(sysctl -n vm.swapusage)"
zsh $HERE/run_rerun_ir10.sh > $EV/comparator.log 2>&1
grep -h "VERDICT OK" $EV/comparator.log | awk '{for(i=1;i<=NF;i++) if($i=="failed,") f+=$(i-1)} END{print "total failed rows across batches: " f+0}' >> $LOG
say "EMPTY batches: $(grep -c 'VERDICT EMPTY' $EV/comparator.log)"; grep -h "COMPARATOR CHAIN:" $EV/comparator.log >> $LOG
( cd $HERE && python3 merge_batches.py --only ir10_ > $EV/merge.log 2>&1 && python3 overlay_irfs.py > $EV/overlays.log 2>&1 && python3 summarise_overlays.py > $EV/summary.log 2>&1 && cp $EV/summary.log SUMMARY_peaks.md && python3 glance_irfs.py > $EV/glance.log 2>&1 ); say "merge/overlays/summary/glance exit $?"; tail -2 $EV/glance.log >> $LOG
say "---- $(date '+%H:%M:%S') (4) guard sweep"
zsh auspac/aux/run_guard_sweep.sh > $EV/sweep.txt 2>&1; grep '!\|GUARD SWEEP' $EV/sweep.txt | cut -c1-200 >> $LOG
say "T3 CLOSE END $(date '+%m-%d %H:%M:%S') | swap $(sysctl -n vm.swapusage)"
