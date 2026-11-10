#!/bin/zsh
# re_examples.sh -- the eight EXAMPLE_* re-run after disclosure line 65 (Check SCN S8), row RE. Judge by tokens.
REPO=/Users/davidstephan/Documents/AUSPAC; EV=$REPO/research/model_build/wage_price/rer_level_term_2026-11-10/evidence/re_examples
source $REPO/auspac/aux/auspac_env.sh; cd $REPO; LOG=$EV/chain.log; : > $LOG
for S in auspac/scenario/specs/EXAMPLE_*.json; do
  N=$(basename $S .json); zsh auspac/scenario/run_scenario.sh $S > $EV/$N.log 2>&1
  echo "$N: $(grep -hE 'WALLS (PASS|FAIL)|SCENARIO.*(DONE|FAIL)' $EV/$N.log | tail -1 | cut -c1-160) $(date '+%H:%M:%S')" >> $LOG
done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -3 | cut -c1-220 >> $LOG; echo "END $(date '+%H:%M:%S')" >> $LOG
