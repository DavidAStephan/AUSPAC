#!/bin/zsh
# uff1_landing_tail.sh -- FULL BATTERY UFF1 LANDING (register 1.-1211, 1.-1212): the eight EXAMPLE reports (with disclosure line 96), Check SCN, the sector / IO / CA
# probes and checks, the guard sweep. One MATLAB at a time; each leg judged by its own token.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; EV=$REPO/research/model_build/programmes/exchange_rate_closure_2026-11-24/evidence; TAG=UFF1
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
say "LANDING TAIL START | model $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12) | disclosure lines $(grep -c '^[0-9][0-9]*\. ' auspac/scenario/DISCLOSURES.txt)"
for s in auspac/scenario/specs/EXAMPLE_*.json; do n=$(basename $s .json); caffeinate -ims zsh auspac/scenario/run_scenario.sh $s > $EV/${TAG}_ex_$n.log 2>&1; say "$n: $(tail -1 $EV/${TAG}_ex_$n.log | cut -c1-160)"; done
say "$(python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -1 | cut -c1-240)"
say "---- sector, input-output and current-account probes"
caffeinate -ims zsh auspac/run_sector_probe.sh > $EV/${TAG}_sector_probe.log 2>&1
python3 auspac/aux/check_sector_layer.py 2>&1 | tail -1 | cut -c1-240; python3 auspac/aux/check_io_account.py 2>&1 | tail -1 | cut -c1-240; python3 auspac/aux/check_ca_account.py 2>&1 | tail -1 | cut -c1-240
say "---- guard sweep"
zsh auspac/aux/run_guard_sweep.sh > $EV/${TAG}_sweep.txt 2>&1; grep '!\|GUARD SWEEP' $EV/${TAG}_sweep.txt | cut -c1-220
say "LANDING TAIL END"
