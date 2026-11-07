#!/bin/zsh
# isb_post.sh -- programme IS batch B post-landing MATLAB acts on the ISBL1 record d5a09b6f73c9 (the sector probe already run by hand): the LANDING example set (every
# EXAMPLE_*, bands none; Check SCN S3). One MATLAB at a time. Judge by each report's token.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/industry_setup_2026-11-06
EV=$P/evidence/isb_post; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG; cd $REPO
say() { echo "$*" >> $LOG; }
say "ISB POST START $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
for S in auspac/scenario/specs/EXAMPLE_*.json; do
  N=$(basename $S .json); zsh auspac/scenario/run_scenario.sh $S > $EV/$N.log 2>&1
  say "$N: $(grep -hE 'WALLS (PASS|FAIL)|SCENARIO.*(DONE|FAIL)' $EV/$N.log | tail -1 | cut -c1-160) $(date '+%H:%M:%S')"
done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -2 | cut -c1-220 >> $LOG
say "ISB POST: DONE $(date '+%H:%M:%S')"
