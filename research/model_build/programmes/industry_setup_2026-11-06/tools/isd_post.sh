#!/bin/zsh
# isd_post.sh -- programme IS batch D post-landing MATLAB acts on the ISDL1 record 55e9c89c230d: the sector probe, then: the LANDING example set (every
# EXAMPLE_*, bands none; Check SCN S3). One MATLAB at a time. Judge by each report's token.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/industry_setup_2026-11-06
EV=$P/evidence/isd_post; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG; cd $REPO
say() { echo "$*" >> $LOG; }
say "ISD POST START $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1
say "SECTOR PROBE: $(head -3 auspac/probes/sector_layer_report.txt | tr '\n' ' ' | cut -c1-160) | $(python3 auspac/aux/check_sector_layer.py 2>&1 | grep '^CHECK' | tail -1 | cut -c1-200) | $(python3 auspac/aux/check_io_account.py 2>&1 | grep '^CHECK' | tail -1 | cut -c1-160) $(date '+%H:%M:%S')"
for S in auspac/scenario/specs/EXAMPLE_*.json; do
  N=$(basename $S .json); zsh auspac/scenario/run_scenario.sh $S > $EV/$N.log 2>&1
  say "$N: $(grep -hE 'WALLS (PASS|FAIL)|SCENARIO.*(DONE|FAIL)' $EV/$N.log | tail -1 | cut -c1-160) $(date '+%H:%M:%S')"
done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -2 | cut -c1-220 >> $LOG
C=$REPO/research/comparators/comparator_overlays_2026-09-29
zsh $C/run_glance_r0.sh > $EV/glance_r0.log 2>&1; say "GLANCE R0: $(tail -1 $EV/glance_r0.log | cut -c1-160) $(date '+%H:%M:%S')"
( cd $C && python3 glance_irfs.py --auspac glance_r0/auspac_ddform_glance_r0.csv --report glance_r0/comparator_arms_report_glance_r0.txt ) > $EV/glance_irfs.log 2>&1; say "GLANCE IRFS: $(tail -1 $EV/glance_irfs.log | cut -c1-160)"
say "ISD POST: DONE $(date '+%H:%M:%S')"
