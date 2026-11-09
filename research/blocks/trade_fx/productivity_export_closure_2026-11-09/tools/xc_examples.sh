#!/bin/zsh
# xc_examples.sh -- the eight EXAMPLE_* re-run on XCL1 after DISCLOSURES line 62 (Check SCN S8), then the final guard sweep. Judge by tokens.
REPO=/Users/davidstephan/Documents/AUSPAC; D=$REPO/research/blocks/trade_fx/productivity_export_closure_2026-11-09; EV=$D/evidence/xc_examples
mkdir -p $EV; LOG=$EV/chain.log; : > $LOG; cd $REPO
for S in auspac/scenario/specs/EXAMPLE_*.json; do
  N=$(basename $S .json); zsh auspac/scenario/run_scenario.sh $S > $EV/$N.log 2>&1
  echo "$N: $(grep -hE 'WALLS (PASS|FAIL)|SCENARIO.*(DONE|FAIL)' $EV/$N.log | tail -1 | cut -c1-160) $(date '+%H:%M:%S')" >> $LOG
done
zsh auspac/aux/run_guard_sweep.sh > $D/evidence/xc_land/final_guard_sweep.txt 2>&1
grep "GUARD SWEEP:" $D/evidence/xc_land/final_guard_sweep.txt >> $LOG; grep "^  ! " $D/evidence/xc_land/final_guard_sweep.txt | cut -c1-220 >> $LOG
echo "XC EXAMPLES END $(date '+%H:%M:%S')" >> $LOG
