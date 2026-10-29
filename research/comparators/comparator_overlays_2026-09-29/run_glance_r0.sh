#!/bin/zsh
# run_glance_r0.sh -- R0-only comparator batch on the LIVE model, for the "AUSPAC at a Glance" standard-shocks section (glance_irfs.py).
# Writes glance_r0/auspac_ddform_glance_r0.csv and glance_r0/comparator_arms_report_glance_r0.txt; NEVER merged into the phase-close set
# (merge_batches.py --only ir10_ cannot see it). The overlays and SUMMARY_peaks.md stay on the last full re-run.
REPO=/Users/davidstephan/Documents/AUSPAC; HERE=$REPO/research/comparators/comparator_overlays_2026-09-29; M=/Applications/MATLAB_R2026a.app/bin/matlab
mkdir -p $HERE/glance_r0 $HERE/batch_logs
COMPARM_REGIMES=R0 COMPARM_SUFFIX=glance_r0 caffeinate -dims $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); addpath('$HERE'); cd('$REPO/auspac/model'); comparator_arms_probe" > $HERE/batch_logs/glance_r0.log 2>&1
grep -q 'COMPARATOR ARMS PROBE: DONE' $HERE/comparator_arms_report_glance_r0.txt || { echo "GLANCE R0: INCOMPLETE (read batch_logs/glance_r0.log)"; exit 1; }
mv $HERE/auspac_ddform_glance_r0.csv $HERE/comparator_arms_report_glance_r0.txt $HERE/glance_r0/
echo "GLANCE R0: DONE $(grep -c 'FAILED\|REFUSED\|ABSENT' $HERE/glance_r0/comparator_arms_report_glance_r0.txt) failed rows"
