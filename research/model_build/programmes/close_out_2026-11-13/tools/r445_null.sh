#!/bin/zsh
# r445_null.sh -- programme CO (2026-11-17, R445 items 2 and 3): the NULL reads on the landed model that the two tests are compared with.
# (1) the dev tier's null control (also caches the record's R0 + MCE panel for the workspace tests); (2) a three-regime long-run mini on the
# landed model in the workspace, the arms the tests read. One MATLAB at a time. Evidence: evidence/ih/NULL_*.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/ih
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f MATLAB_R2026a > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
cd $LIVE; DEV_MCE=1 DEV_SKIP_LR=1 caffeinate -dims zsh auspac/run_dev.sh IHKL1_NULL > $EV/NULL_tierD_IHKL1.txt 2>&1
say "null control: $(grep 'DEV PANEL DIFF:' $EV/NULL_tierD_IHKL1.txt | tail -1 | cut -c1-120)"
cd $WS; unset AUSPAC_ROOT
cmp -s auspac/model/consumption_joint.mod $LIVE/auspac/model/consumption_joint.mod && say "workspace joint = live joint" || say "WARNING: workspace joint differs from the live joint"
MINI_REGIMES=R0,MCE,HY MINI_ARMS=eps_i,eps_eff_bar,eps_eff_wdr,eps_hours_bar,eps_pop_bar_B caffeinate -dims zsh auspac/run_mini.sh DEV_IHKL1NULLLR > $EV/NULL_lr_mini.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/NULL_lr_mini_report.txt
say "long-run mini on the landed model: $(grep 'LR NEUTRALITY' $EV/NULL_lr_mini.log | tail -1 | cut -c1-160)"; grep "LRROW" $EV/NULL_lr_mini_report.txt | grep "FAIL\|MOVING" | cut -c1-170
say "NULL END"
