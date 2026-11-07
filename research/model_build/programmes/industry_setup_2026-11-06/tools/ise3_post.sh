#!/bin/zsh
# ise_post.sh -- programme IS batch E post-landing MATLAB acts on the light record ISEL6 (fafc0883ef60; R418: no Glance R0 refresh): the sector probe, then: the LANDING example set (every
# EXAMPLE_*, bands none; Check SCN S3). One MATLAB at a time. Judge by each report's token.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/industry_setup_2026-11-06
EV=$P/evidence/ise3_post; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG; cd $REPO
say() { echo "$*" >> $LOG; }
say "ISE3 POST START $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1
say "SECTOR PROBE: $(head -3 auspac/probes/sector_layer_report.txt | tr '\n' ' ' | cut -c1-160) | $(python3 auspac/aux/check_sector_layer.py 2>&1 | grep '^CHECK' | tail -1 | cut -c1-200) | $(python3 auspac/aux/check_io_account.py 2>&1 | grep '^CHECK' | tail -1 | cut -c1-160) $(date '+%H:%M:%S')"
for S in auspac/scenario/specs/EXAMPLE_*.json; do
  N=$(basename $S .json); zsh auspac/scenario/run_scenario.sh $S > $EV/$N.log 2>&1
  say "$N: $(grep -hE 'WALLS (PASS|FAIL)|SCENARIO.*(DONE|FAIL)' $EV/$N.log | tail -1 | cut -c1-160) $(date '+%H:%M:%S')"
done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -2 | cut -c1-220 >> $LOG
say "ISE3 POST: DONE $(date '+%H:%M:%S')"
