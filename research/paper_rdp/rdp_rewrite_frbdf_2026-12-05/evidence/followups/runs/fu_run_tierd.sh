#!/bin/zsh
# fu_run_tierd.sh <job> -- the follow-ups' Tier D runs, one at a time (each run_dev.sh call re-syncs the workspace from the live tree first).
#   a_mce   PART 1(a): the household interest-flow channel, R0 + MCE, eps_i only, DEV_SET null-set (hash changed, values unchanged) + 3 variants
#   b       PART 3 (B): the baseline candidate as a DEV_PATCH on the workspace auspac_baseline.m (the joint is untouched), R0 panel + LR mini
#   a_fix   PART 3 (A): phi 1 with alpha -0.075, R0 + MCE against the cached record, with a DEV_SET null-set first
cd /Users/davidstephan/Documents/AUSPAC; source auspac/aux/auspac_env.sh
R=$PWD/research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/followups/runs
case $1 in
  a_mce) rm -f $R/tierd/FU_AMCE_paths.txt
         DEV_MCE=1 DEV_CERTS=eps_i DEV_SKIP_LR=1 DEV_PATHS=$R/tierd/FU_AMCE_paths.txt \
           DEV_SWEEP="au_hh_kl=0.1550;au_hh_kl=0;au_hh_kd=0;au_hh_kl=0,au_hh_kd=0" caffeinate -ims zsh auspac/run_dev.sh FU_AMCE ;;
  b)     DEV_PATCH=$R/fu_patch_baseline_ugap.py caffeinate -ims zsh auspac/run_dev.sh FU_B
         cp ~/AUSPAC_devws/auspac/probes/class_table_r0_screen.txt $R/tierd/FU_B_r0_screen.txt ;;
  a_fix) rm -f $R/tierd/FU_AFIX_paths.txt
         DEV_MCE=1 DEV_PATHS=$R/tierd/FU_AFIX_paths.txt \
           DEV_SWEEP="au_phi_lfp=0.50;au_phi_lfp=1,au_alpha_lfp_u=-0.075" caffeinate -ims zsh auspac/run_dev.sh FU_AFIX ;;
  *) echo "unknown job $1"; exit 1 ;;
esac
