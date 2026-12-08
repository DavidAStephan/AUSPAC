#!/bin/zsh
# b_after3.sh -- after b_after2.sh: the 18-arm R0 long-run read of J4 (the clone-re-minted joint with the RER-gap and user-cost estimates).
H=/Users/davidstephan/Documents/AUSPAC/research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/five_fixes/runs; O=$H/logs
until grep -q "B AFTER DONE" $O/b_chain.txt; do sleep 15; done
until ! pgrep -f "MATLAB" > /dev/null; do sleep 10; done
ARMS18=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
UC="au_rkb_ar_L1=0.929,au_rkb_i10y=0.071,au_rkb_fisher=0.071,au_rkb_rpk=0.175647468,au_rkb_cgk=0.0700486,au_rkb_cit=0.250924954"
cd /Users/davidstephan/Documents/AUSPAC
zsh $H/b_run.sh FFB_J4_LR18 DEV_LR_ARMS=$ARMS18 DEV_PATCH=$H/devpatch_clone_joint.py FF_JOINT=$H/joint_ff_j4.mod FF_SET="au_s_rho=0.87,$UC"
echo "B AFTER3 DONE $(date '+%H:%M:%S')" >> $O/b_chain.txt
