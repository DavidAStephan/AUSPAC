#!/bin/zsh
# audit2_tierD_combined.sh -- audit 2 (2026-11-15): the candidate batch AU2 together, R0 AND MCE, with paths and the R0 long-run mini;
# then the sustained-government-spending control (row GA's calibration rule) on the batch's fiscal part.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/audit2
cd $REPO; source auspac/aux/auspac_env.sh
SET="h_pac_ih_component2_var_AU_IH_HAT_lag_1=-0.0425687248,au_alpha_bG_y=0,au_pq_rer=0.0013"
pgrep -f MATLAB_R2026a > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
rm -f $EV/paths_R0_MCE_AU2.txt
DEV_MCE=1 DEV_SET="$SET" AUDIT2_ROWS="G2,G3,B4,A5,F6,F2" DEV_PATCH=$P/tools/dev_patch_audit2.py DEV_PATHS=$EV/paths_R0_MCE_AU2.txt \
  DEV_LR_ARMS=eps_g,eps_c,eps_s,eps_i,eps_eff_bar caffeinate -dims zsh auspac/run_dev.sh AU2all > $EV/tierD_AU2all.txt 2>&1
echo "[$(date '+%H:%M:%S')] AU2all: $(grep -E 'DEV PANEL DIFF|SCREEN DIFF|DONE|STOP' $EV/tierD_AU2all.txt | tr '\n' ' ' | cut -c1-400)"
echo "COMBINED END $(date '+%H:%M:%S')"
