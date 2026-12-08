#!/bin/zsh
# ffa_run.sh -- RUN A: the u-launch probe in the Tier D workspace (one MATLAB). Judge by 'FFA PROBE: DONE' in the report.
cd /Users/davidstephan/Documents/AUSPAC; source auspac/aux/auspac_env.sh
R=$PWD/research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/five_fixes/runs
cmp -s auspac/model/consumption_joint.mod ~/AUSPAC_devws/auspac/model/consumption_joint.mod || { echo "workspace joint is not the live joint"; exit 1; }
FFA_LIVE_JOINT=$PWD/auspac/model/consumption_joint.mod FFA_OUT=$R/ffa_u_launch_report.txt FFA_OUT_CSV=$R/ffa_u_launch_paths.csv \
  caffeinate -ims "$AUSPAC_MATLAB" -batch "addpath('$R'); ffa_u_launch_probe" > $R/logs/ffa_u_launch.log 2>&1
grep -h "FFA PROBE" $R/ffa_u_launch_report.txt
