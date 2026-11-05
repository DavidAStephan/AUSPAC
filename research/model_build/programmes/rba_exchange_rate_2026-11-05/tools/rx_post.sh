#!/bin/zsh
# rx_post.sh -- R411 post-landing MATLAB acts on the RX1 record 430466c6a0cb: the sector probe (Checks SEC, IOA) and the LANDING example set (every
# EXAMPLE_*, bands none; Check SCN S3). One MATLAB at a time. Judge by each report's token.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/rba_exchange_rate_2026-11-05
EV=$P/evidence/rx1_post; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG; cd $REPO
say() { echo "$*" >> $LOG; }
say "RX POST START $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
zsh auspac/run_sector_probe.sh > $EV/sector.log 2>&1; say "sector probe: $(tail -1 $EV/sector.log | cut -c1-160)"
python3 auspac/aux/check_sector_layer.py 2>&1 | tail -1 | cut -c1-200 >> $LOG; python3 auspac/aux/check_io_account.py 2>&1 | tail -1 | cut -c1-200 >> $LOG
for S in auspac/scenario/specs/EXAMPLE_*.json; do
  N=$(basename $S .json); zsh auspac/scenario/run_scenario.sh $S > $EV/$N.log 2>&1
  say "$N: $(grep -hE 'WALLS (PASS|FAIL)|SCENARIO.*(DONE|FAIL)' $EV/$N.log | tail -1 | cut -c1-160) $(date '+%H:%M:%S')"
done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -2 | cut -c1-220 >> $LOG
say "RX POST: DONE $(date '+%H:%M:%S')"
