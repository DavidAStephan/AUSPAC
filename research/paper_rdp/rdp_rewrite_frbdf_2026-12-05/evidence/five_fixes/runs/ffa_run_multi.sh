#!/bin/zsh
# ffa_run_multi.sh -- RUN A second leg: the first-quarter unemployment jump at several launches (one MATLAB, the Tier D workspace).
cd /Users/davidstephan/Documents/AUSPAC; source auspac/aux/auspac_env.sh
R=$PWD/research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/five_fixes/runs
cmp -s auspac/model/consumption_joint.mod ~/AUSPAC_devws/auspac/model/consumption_joint.mod || { echo "workspace joint is not the live joint"; exit 1; }
FFA_LAUNCHES=2023Q2,2024Q2,2024Q4,2025Q2,2025Q3,2025Q4,2026Q1,2026Q2 FFA_LIVE_JOINT=$PWD/auspac/model/consumption_joint.mod FFA_OUT=$R/ffa_u_launch_multi_report.txt \
  caffeinate -ims "$AUSPAC_MATLAB" -batch "addpath('$R'); ffa_u_launch_multi" > $R/logs/ffa_u_launch_multi.log 2>&1
grep -h "FFA MULTI" $R/ffa_u_launch_multi_report.txt
