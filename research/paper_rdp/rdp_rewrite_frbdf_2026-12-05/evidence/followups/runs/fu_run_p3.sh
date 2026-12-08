#!/bin/zsh
# fu_run_p3.sh -- PART 3 probe in the Tier D workspace (one MATLAB): patches the WORKSPACE auspac_baseline.m with candidate (B) (never the live
# one), asserts the workspace joint is the live record, runs fu_p3_probe. Judge by 'FU P3: DONE' in the report. The next run_dev.sh re-syncs.
cd /Users/davidstephan/Documents/AUSPAC; source auspac/aux/auspac_env.sh
R=$PWD/research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/followups/runs
WS=$HOME/AUSPAC_devws
cmp -s auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod || { echo "workspace joint is not the live joint"; exit 1; }
grep -q AUSPAC_REBASE_UGAP $WS/auspac/parity/auspac_baseline.m || python3 $R/fu_patch_baseline_ugap.py $WS/auspac/model/consumption_joint.mod || exit 1
diff auspac/parity/auspac_baseline.m $WS/auspac/parity/auspac_baseline.m > $R/logs/fu_p3_ws_baseline.diff
FU_LIVE_JOINT=$PWD/auspac/model/consumption_joint.mod FU_OUT=$R/fu_p3_report.txt FU_OUT_CSV=$R/fu_p3_panel_diffs.csv FU_IMPULSES=$PWD/auspac/probes/class_table_report.txt \
  caffeinate -ims "$AUSPAC_MATLAB" -batch "addpath('$R'); fu_p3_probe" > $R/logs/fu_p3.log 2>&1
grep -h "FU P3" $R/fu_p3_report.txt
