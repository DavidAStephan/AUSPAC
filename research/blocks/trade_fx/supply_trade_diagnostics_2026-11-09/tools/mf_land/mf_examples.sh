#!/bin/zsh
# mf_examples.sh -- the eight EXAMPLE_* re-run after disclosure line 64 (Check SCN S8), row MF. Judge by tokens.
REPO=/Users/davidstephan/Documents/AUSPAC; EV=$REPO/research/blocks/trade_fx/supply_trade_diagnostics_2026-11-09/evidence/mf_examples
source $REPO/auspac/aux/auspac_env.sh; cd $REPO; LOG=$EV/chain.log; : > $LOG
for S in auspac/scenario/specs/EXAMPLE_*.json; do
  N=$(basename $S .json); zsh auspac/scenario/run_scenario.sh $S > $EV/$N.log 2>&1
  echo "$N: $(grep -hE 'WALLS (PASS|FAIL)|SCENARIO.*(DONE|FAIL)' $EV/$N.log | tail -1 | cut -c1-160) $(date '+%H:%M:%S')" >> $LOG
done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -3 | cut -c1-220 >> $LOG; echo "END $(date '+%H:%M:%S')" >> $LOG
