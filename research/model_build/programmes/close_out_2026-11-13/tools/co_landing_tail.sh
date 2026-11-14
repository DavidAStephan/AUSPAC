#!/bin/zsh
# co_landing_tail.sh -- programme CO, the SHORT tail after the full battery COC1 (2026-11-14, principal: the full phase close is too long).
# Runs only what a landing owes: the 8 bands-free EXAMPLE scenario reports (Check SCN), the sector / input-output / current-account
# probes and their checks, and the guard sweep. NOT run (deferred to a phase close on a settled model): the 10 PHASE specs, the
# optimal-control snapshot, the comparator. One MATLAB at a time; each leg is judged by its own token, never the exit code.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13
EV=$P/evidence/t3_close; mkdir -p $EV; LOG=$EV/landing_tail.log; : > $LOG
cd $REPO; source auspac/aux/auspac_env.sh
say() { echo "$*" >> $LOG; }
pgrep -f MATLAB_R2026a > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
say "LANDING TAIL START $(date '+%m-%d %H:%M:%S') | model $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
say "---- (1) landing example reports"
for s in auspac/scenario/specs/EXAMPLE_*.json; do n=$(basename $s .json); caffeinate -dims zsh auspac/scenario/run_scenario.sh $s > $EV/ex_$n.log 2>&1; say "[$(date '+%H:%M:%S')] $n: $(tail -1 $EV/ex_$n.log | cut -c1-160)"; done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -1 | cut -c1-240 >> $LOG
say "---- $(date '+%H:%M:%S') (2) sector, input-output and current-account probes"
caffeinate -dims zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1
python3 auspac/aux/check_sector_layer.py 2>&1 | tail -1 | cut -c1-240 >> $LOG; python3 auspac/aux/check_io_account.py 2>&1 | tail -1 | cut -c1-240 >> $LOG; python3 auspac/aux/check_ca_account.py 2>&1 | tail -1 | cut -c1-240 >> $LOG
say "---- $(date '+%H:%M:%S') (3) guard sweep"
zsh auspac/aux/run_guard_sweep.sh > $EV/sweep.txt 2>&1; grep '!\|GUARD SWEEP' $EV/sweep.txt | cut -c1-220 >> $LOG
say "LANDING TAIL END $(date '+%m-%d %H:%M:%S')"
