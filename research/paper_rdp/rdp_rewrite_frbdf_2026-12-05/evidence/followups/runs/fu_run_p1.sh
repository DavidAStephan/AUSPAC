#!/bin/zsh
# fu_run_p1.sh -- PART 1 probe in the Tier D workspace (one MATLAB). Judge by 'FU P1: DONE' in the report.
cd /Users/davidstephan/Documents/AUSPAC; source auspac/aux/auspac_env.sh
R=$PWD/research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/followups/runs
cmp -s auspac/model/consumption_joint.mod ~/AUSPAC_devws/auspac/model/consumption_joint.mod || { echo "workspace joint is not the live joint"; exit 1; }
cmp -s auspac/parity/auspac_baseline.m ~/AUSPAC_devws/auspac/parity/auspac_baseline.m || { echo "workspace baseline is not the live baseline"; exit 1; }
FU_LIVE_JOINT=$PWD/auspac/model/consumption_joint.mod FU_OUT=$R/fu_p1_report.txt FU_OUT_CSV=$R/fu_p1_paths.csv \
  caffeinate -ims "$AUSPAC_MATLAB" -batch "addpath('$R'); fu_p1_probe" > $R/logs/fu_p1.log 2>&1
grep -h "FU P1" $R/fu_p1_report.txt
