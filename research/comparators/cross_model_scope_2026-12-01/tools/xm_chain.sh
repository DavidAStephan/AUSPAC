#!/bin/zsh
# xm_chain.sh -- the first round of the six cross-model investigations (SCOPE.md), in the principal's order. Reads only: Tier D, never a .done.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; X=$REPO/research/comparators/cross_model_scope_2026-12-01; EV=$X/evidence; A3=$REPO/research/model_build/programmes/close_out_2026-11-13/tools/a3
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
say "XM START | joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12) | $(pmset -g batt | head -1)"
# ---- E: the user-cost gap on the no-shock path
mkdir -p $EV/rest_dump
( cd auspac/model && RD_DIR=$EV/rest_dump RD_T=400 caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); addpath('$A3'); rest_dump_probe" > $EV/E_rest_dump.log 2>&1 )
for eq in AU_RKB_GAP AU_RP_K AU_IB_NM_HAT AU_PV_I AU_I10Y_GAP AU_P_IB_STAR_L; do echo "==== $eq"; python3 $A3/eq_terms.py $EV/rest_dump auspac/model/consumption_joint.mod $eq 1 20 60 200 400 2>&1 | cut -c1-230; done > $EV/E_terms.txt
say "E done: $(grep -c '' $EV/E_terms.txt) lines"
# ---- A, 1, C, D, B: one Tier D sweep, R0 and MCE, paths saved
SW="au_pq_ygap_sr=0;au_w_kappa=458;au_pmne_ecm=0.0182"
SW="$SW;au_hh_gn=0,au_hh_gi=0,au_hh_gh=0;au_cei_on=0;au_yp_rho=0.5;au_nfw_on=0;au_c_tw_i_live=0,au_c_tw_i=0"
SW="$SW;au_ih_hat_pi=0,h_pac_ih_component2_var_AU_PI_GAP_lag_1=0;au_ih_ceg=0;au_ihk_on=0"
SW="$SW;au_inv_k_on=0;au_binv_k=0.36;au_rkb_wcash=0.5"
SW="$SW;au_x_do=1;au_theta_feer=0"
rm -f $EV/XM_paths.txt
DEV_SWEEP="$SW" DEV_MCE=1 DEV_SKIP_LR=1 DEV_PATHS=$EV/XM_paths.txt caffeinate -ims zsh auspac/run_dev.sh XM > $EV/XM_sweep.out 2>&1
say "sweep done: $(grep -c '^---- variant' $EV/XM_sweep.out) variants, $(grep -c '' $EV/XM_paths.txt) path lines"
say "XM END"
