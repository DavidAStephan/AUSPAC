#!/bin/zsh
# em_examples_rerun.sh -- ROW EM landing (register §1.-1206): the eight EXAMPLE reports re-run after disclosure line 93 (Check SCN S8), then Check SCN.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; EV=$REPO/research/model_build/programmes/exchange_rate_closure_2026-11-24/evidence; LOG=$EV/EML3_examples93.out; : > $LOG
cd $REPO; source auspac/aux/auspac_env.sh
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*" >> $LOG; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
say "EXAMPLES RERUN START | model $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12) | disclosure lines $(grep -c '^[0-9][0-9]*\. ' auspac/scenario/DISCLOSURES.txt)"
for s in auspac/scenario/specs/EXAMPLE_*.json; do n=$(basename $s .json); caffeinate -ims zsh auspac/scenario/run_scenario.sh $s > $EV/EML3_ex93_$n.log 2>&1; say "$n: $(tail -1 $EV/EML3_ex93_$n.log | cut -c1-160)"; done
say "$(python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -1 | cut -c1-240)"
say "EXAMPLES RERUN END"
