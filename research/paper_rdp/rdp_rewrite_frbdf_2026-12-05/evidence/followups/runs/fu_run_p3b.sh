#!/bin/zsh
# fu_run_p3b.sh -- PART 3, the T = 800 level-vs-drift read (one MATLAB, the workspace as fu_run_p3.sh leaves it). Token 'FU P3B: DONE'.
cd /Users/davidstephan/Documents/AUSPAC; source auspac/aux/auspac_env.sh
R=$PWD/research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/followups/runs; WS=$HOME/AUSPAC_devws
cmp -s auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod || { echo "workspace joint is not the live joint"; exit 1; }
grep -q AUSPAC_REBASE_UGAP $WS/auspac/parity/auspac_baseline.m || python3 $R/fu_patch_baseline_ugap.py $WS/auspac/model/consumption_joint.mod || exit 1
"$AUSPAC_MATLAB" -batch "c = checkcode('$R/fu_p3b_probe.m', '-string'); disp(c); disp('CHECKCODE DONE')" > $R/logs/fu_p3b_checkcode.log 2>&1
FU_LIVE_JOINT=$PWD/auspac/model/consumption_joint.mod FU_OUT=$R/fu_p3b_report.txt \
  caffeinate -ims "$AUSPAC_MATLAB" -batch "addpath('$R'); fu_p3b_probe" > $R/logs/fu_p3b.log 2>&1
grep -h "FU P3B" $R/fu_p3b_report.txt
