#!/bin/zsh
# b_after2.sh -- waits for b_chain.sh to finish (its DONE line), then, one MATLAB at a time:
#   J5 = J2 without the hours speed (hours speed at the record's 0.30), R0 class table + MCE panel;
#   J4 = the clone-re-minted joint (b_clone_chain.sh: pilot, R0, MCE);
#   the 18-arm R0 long-run read of J5 (the null is the record's own lr_neutrality_report.txt, whose R0 rows the Tier D null mini reproduces);
#   a mechanism diagnostic: hours speed 0.162838 with the demand-gap level leg at zero.
H=/Users/davidstephan/Documents/AUSPAC/research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/five_fixes/runs; O=$H/logs
until grep -q "B CHAIN DONE" $O/b_chain.txt; do sleep 20; done
until ! pgrep -f "MATLAB" > /dev/null; do sleep 10; done
UC="au_rkb_ar_L1=0.929,au_rkb_i10y=0.071,au_rkb_fisher=0.071,au_rkb_rpk=0.175647468,au_rkb_cgk=0.0700486,au_rkb_cit=0.250924954"
NOH="au_ecm_pac_consumption=0.07,au_s_rho=0.87,$UC"
cd /Users/davidstephan/Documents/AUSPAC
zsh $H/b_run.sh FFB_J5_R0 DEV_PATCH=$H/devpatch_pq_remint_overlay.py DEV_SET="$NOH"
zsh $H/b_run.sh FFB_J5_MCE DEV_MCE=1 DEV_SKIP_LR=1 DEV_PATCH=$H/devpatch_pq_remint_overlay.py DEV_SET="$NOH" DEV_PATHS=$O/FFB_J5_MCE_paths.txt
zsh $H/b_clone_chain.sh
ARMS18=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
cd /Users/davidstephan/Documents/AUSPAC
zsh $H/b_run.sh FFB_J5_LR18 DEV_LR_ARMS=$ARMS18 DEV_PATCH=$H/devpatch_pq_remint_overlay.py DEV_SET="$NOH"
# mechanism diagnostic (not an Australian-estimates variant): the hours speed 0.162838 with the demand-gap level leg au_l_ygap_sr at 0
zsh $H/b_run.sh FFB_H_YG0 DEV_SET="au_ecm_pac_l=0.162838,au_l_ygap_sr=0"
echo "B AFTER DONE $(date '+%H:%M:%S')" >> $O/b_chain.txt
