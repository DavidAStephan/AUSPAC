#!/bin/zsh
# df_examples.sh -- programme DF follow-up (register §1.-1159): re-run the eight EXAMPLE_* (the LANDING set) on the DFL4 record so their reports
# carry DISCLOSURES.txt's 61 lines (Check SCN S8). Judge by the WALLS tokens. Then Check SCN.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; EV=$REPO/research/model_build/prices/deflators_frbdf_2026-11-08/evidence/df_examples
cd $REPO; LOG=$EV/chain.log; : > $LOG
echo "DF EXAMPLES START $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)" >> $LOG
for S in auspac/scenario/specs/EXAMPLE_*.json; do
  N=$(basename $S .json); zsh auspac/scenario/run_scenario.sh $S > $EV/$N.log 2>&1
  echo "$N: $(grep -hE 'WALLS (PASS|FAIL)|SCENARIO.*(DONE|FAIL)' $EV/$N.log | tail -1 | cut -c1-160) $(date '+%H:%M:%S')" >> $LOG
done
python3 auspac/aux/check_scenario_tool.py 2>&1 | grep -E "S8 EXAMPLE|CHECK SCN" | cut -c1-220 >> $LOG
echo "DF EXAMPLES END $(date '+%m-%d %H:%M:%S')" >> $LOG
