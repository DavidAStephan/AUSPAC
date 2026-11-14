#!/bin/zsh
# co_t3_close.sh -- programme CO, row CO9: the T3 phase close on the final model (joint b41b6597d155), register 1.-1174.
# The full battery COF1 ran on this joint BEFORE the forward solver's terminal fix (ROW CO-W1), so its identity key is not the live tree's and
# seal_phase_close.py cannot cite it; the light battery COL1 cannot anchor a close. So the close runs its own battery:
#   (0) the full battery COC1 with BATTERY_TIER=close (forward walls with D5 reading W1, the full long-run probe against the re-pinned rows);
#   (1) the 8 landing and 10 PHASE example reports (Check SCN S3/S6/S8), then the optimal-control citation snapshot;
#   (2) the sector, input-output and current-account probes and their checks;
#   (3) the comparator, trimmed (run_t3_comparator.sh: sentinel, then the moved families in full), overlays, summary, Glance IRFs;
#   (4) the guard sweep.
# One MATLAB at a time. Each leg is judged by its own token or report, never the exit code. Legs (1) to (4) run even if the scoreboard prints a kill:
# the token is read by the main session afterwards.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13
HERE=$REPO/research/comparators/comparator_overlays_2026-09-29; EV=$P/evidence/t3_close; mkdir -p $EV; LOG=$EV/close.log; : > $LOG; TAG=COC1
cd $REPO; source auspac/aux/auspac_env.sh
say() { echo "$*" >> $LOG; }
pgrep -f MATLAB_R2026a > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
{ [ -e auspac/ledger/$TAG.done ] || git ls-files auspac/ledger | grep -q "$TAG"; } && { say "STOP: tag $TAG used"; exit 1; }
say "T3 CLOSE START $(date '+%m-%d %H:%M:%S') | model $(git hash-object auspac/model/consumption_joint.mod) | $(python3 auspac/aux/battery_key.py | grep '^KEY') | power $(pmset -g batt | tail -1 | cut -c1-60) | swap $(sysctl -n vm.swapusage)"
say "---- $(date '+%H:%M:%S') (0) full battery $TAG, BATTERY_TIER=close"
BATTERY_TIER=close BATTERY_FORCE=1 caffeinate -dims zsh auspac/run_step_fast.sh $TAG > $EV/$TAG.out 2>&1
if grep -q "BATTERY TIER close" auspac/ledger/$TAG.done 2>/dev/null; then
  say "$TAG.done written: $(grep -h 'THREE-REGIME SCOREBOARD' auspac/ledger/$TAG.done | tail -1 | cut -c1-200)"
  grep -h "WALL W\|A-vs-B" auspac/gates/pf_gates_auspac_report.txt | cut -c1-160 >> $LOG
else
  say "T3 CLOSE: STOP -- $TAG.done not written (read $EV/$TAG.out)"; tail -5 $EV/$TAG.out | cut -c1-200 >> $LOG; exit 1
fi
say "---- $(date '+%H:%M:%S') (1) landing + PHASE example reports"
for s in auspac/scenario/specs/EXAMPLE_*.json auspac/scenario/specs/PHASE_*.json; do n=$(basename $s .json); caffeinate -dims zsh auspac/scenario/run_scenario.sh $s > $EV/ex_$n.log 2>&1; say "[$(date '+%H:%M:%S')] $n: $(head -1 auspac/scenario/out/$(python3 -c "import json;print(json.load(open('$s'))['name'])")/report.txt 2>/dev/null | cut -c1-120) | report mtime $(stat -f '%Sm' -t '%H:%M:%S' auspac/scenario/out/$(python3 -c "import json;print(json.load(open('$s'))['name'])")/report.txt 2>/dev/null)"; done
python3 auspac/scenario/oc_cite.py snapshot >> $LOG 2>&1
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -1 | cut -c1-200 >> $LOG
say "---- $(date '+%H:%M:%S') (2) sector, input-output and current-account probes"
caffeinate -dims zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1
python3 auspac/aux/check_sector_layer.py 2>&1 | tail -1 | cut -c1-240 >> $LOG; python3 auspac/aux/check_io_account.py 2>&1 | tail -1 | cut -c1-240 >> $LOG; python3 auspac/aux/check_ca_account.py 2>&1 | tail -1 | cut -c1-240 >> $LOG
say "---- $(date '+%H:%M:%S') (3) comparator, trimmed (R417) | swap $(sysctl -n vm.swapusage)"
caffeinate -dims zsh $HERE/run_t3_comparator.sh $TAG > $EV/comparator.log 2>&1
grep -h "T3 SELECT\|T3 COMPARATOR\|T3 batch.*DONE=" $EV/comparator.log | cut -c1-220 >> $LOG
( cd $HERE && python3 overlay_irfs.py > $EV/overlays.log 2>&1 && python3 summarise_overlays.py > $EV/summary.log 2>&1 && cp $EV/summary.log SUMMARY_peaks.md && python3 glance_irfs.py > $EV/glance.log 2>&1 ); say "overlays/summary/glance exit $?"; tail -2 $EV/glance.log >> $LOG
say "---- $(date '+%H:%M:%S') (4) guard sweep"
zsh auspac/aux/run_guard_sweep.sh > $EV/sweep.txt 2>&1; grep '!\|GUARD SWEEP' $EV/sweep.txt | cut -c1-220 >> $LOG
say "T3 CLOSE END $(date '+%m-%d %H:%M:%S') | swap $(sysctl -n vm.swapusage)"
