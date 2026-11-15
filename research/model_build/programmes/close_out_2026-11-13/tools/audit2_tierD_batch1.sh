#!/bin/zsh
# audit2_tierD_batch1.sh -- audit 2 (2026-11-15): parameter-only dev-tier reads of the reviewers' findings, R0, one after another.
# Each variant's panel is copied to evidence/audit2/tierD_<label>.txt. NOT SCOREABLE (no pilot, no recalibration, R0 only).
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/audit2
cd $REPO
run() {   # label, DEV_SET, DEV_PATCH (may be empty)
  pgrep -f MATLAB_R2026a > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
  DEV_SKIP_LR=1 DEV_SET="$2" DEV_PATCH="$3" caffeinate -dims zsh auspac/run_dev.sh $1 > $EV/tierD_$1.txt 2>&1
  echo "[$(date '+%H:%M:%S')] $1 ($2 ${3:t}): $(grep 'R0 SCREEN DIFF' $EV/tierD_$1.txt)"
}
run F1a "au_alpha_bG_y=0" ""
run G1a "h_pac_ih_component2_var_AU_IH_HAT_lag_1=-0.0425687248" ""
run G4a "au_c_tw_pi=0" ""
run B1a "au_pq_rer=0" ""
run D1a "au_alpha_ph_r=0" ""
run A6a "au_alpha_tr_u=0" ""
run A1b "phi_fo_w_qn_m=0" "$P/tools/dev_patch_a1.py"
echo "BATCH1 END $(date '+%H:%M:%S')"
