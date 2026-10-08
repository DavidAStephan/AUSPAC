#!/bin/zsh
# db_night_chain.sh -- the night's MATLAB queue (one MATLAB at a time): wait for the DB3.2 clone chain, then the six DB4.2 launch dumps
# (ir_probe class route under AUSPAC_LAUNCH, R0; the no-shock path s0 is what DB4.2 reads), then the full example regeneration
# (db05_regenerate.sh: 6 landing + 3 band twins + 7 optimal control; DISCLOSURES changed at DB2.8 and the OC writer at DB6.7).
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$DB/evidence/db4/night_chain.log; mkdir -p $DB/evidence/db4; : > "$LOG"
until grep -q "DB3.2 CLONE END" $DB/evidence/db3/clone_chain.log 2>/dev/null; do sleep 30; done
until ! pgrep -x MATLAB_maca64 > /dev/null; do sleep 20; done
echo "NIGHT CHAIN START $(date '+%H:%M:%S')" >> "$LOG"
for Q in 2010Q1 2012Q1 2014Q1 2016Q1 2018Q1 2023Q1; do
  echo "---- $(date '+%H:%M:%S') DB4.2 launch dump $Q" >> "$LOG"
  ( cd $REPO/auspac/model && AUSPAC_LAUNCH=$Q IRP_ARM="class:eps_i" IRP_TAG="db42_$Q" $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; addpath('$REPO/auspac/model'); addpath('$DB/tools'); ir_probe" >> "$LOG" 2>&1 )
  tail -1 "$DB/evidence/probe/db42_$Q/STAMP.txt" >> "$LOG" 2>&1
done
echo "---- $(date '+%H:%M:%S') example regeneration (16 specs)" >> "$LOG"
zsh $DB/tools/db05_regenerate.sh
echo "NIGHT CHAIN END $(date '+%H:%M:%S')" >> "$LOG"
