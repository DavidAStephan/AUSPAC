#!/bin/zsh
# b_chain.sh -- five-fixes RUN B: the JOINT 'Australian estimates' Tier D sensitivity, in sequence (one MATLAB at a time), from the repo root.
# Variants (values: RESULTS.md, RUN B table):
#   COMMON  hours speed 0.162838 (employment_block_report native), consumption speed 0.07 (PAC-consistent profile optimum with 2020-21 dummies,
#           sp_d_detrm.txt:13-14), RER-gap persistence 0.87, user-cost persistence 0.929 with its five loadings scaled (long-run effects one)
#   J1      COMMON + price speed 0.024 with FIXED expectation weights (au_pq_rer by the block's rule)
#   J2      COMMON + price speed 0.024 with the RE-MINTED price block (clone pilot, open item R1(a)): DEV_PATCH devpatch_pq_remint_overlay.py
#   J2C04 / J2C14  J2 with the consumption speed at the ends of the Australian range (0.04, 0.14)
#   J3      J2 + the policy rule at its full-sample estimate (smoothing 0.96; inflation coefficient 0.0407706 keeps the long-run 1.019)
cd /Users/davidstephan/Documents/AUSPAC
R=research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/five_fixes/runs; B=$R/b_run.sh; O=$R/logs
PQFIX="au_ecm_pac_pq=0.024,au_pq_rer=0.00062398137369"
UC="au_rkb_ar_L1=0.929,au_rkb_i10y=0.071,au_rkb_fisher=0.071,au_rkb_rpk=0.175647468,au_rkb_cgk=0.0700486,au_rkb_cit=0.250924954"
COMMON="au_ecm_pac_l=0.162838,au_ecm_pac_consumption=0.07,au_s_rho=0.87,$UC"
C04="au_ecm_pac_l=0.162838,au_ecm_pac_consumption=0.04,au_s_rho=0.87,$UC"
C14="au_ecm_pac_l=0.162838,au_ecm_pac_consumption=0.14,au_s_rho=0.87,$UC"
POL="au_taylor_rho=0.96,au_taylor_pi_r=0.0407706024144342"
PATCH=$PWD/$R/devpatch_pq_remint_overlay.py
zsh $B FFB_MCE_NULL DEV_MCE=1 DEV_SET="au_s_rho=0.775" DEV_PATHS=$PWD/$O/FFB_MCE_NULL_paths.txt
zsh $B FFB_J2_R0 DEV_PATCH=$PATCH DEV_SET="$COMMON"
zsh $B FFB_J2_MCE DEV_MCE=1 DEV_SKIP_LR=1 DEV_PATCH=$PATCH DEV_SET="$COMMON" DEV_PATHS=$PWD/$O/FFB_J2_MCE_paths.txt
zsh $B FFB_J1_MCE DEV_MCE=1 DEV_SET="$COMMON,$PQFIX" DEV_PATHS=$PWD/$O/FFB_J1_MCE_paths.txt
zsh $B FFB_SINGLES_MCE DEV_MCE=1 DEV_SWEEP="au_ecm_pac_l=0.162838;au_ecm_pac_consumption=0.07"
zsh $B FFB_J2C04_MCE DEV_MCE=1 DEV_PATCH=$PATCH DEV_SET="$C04" DEV_PATHS=$PWD/$O/FFB_J2C04_MCE_paths.txt
zsh $B FFB_J2C14_MCE DEV_MCE=1 DEV_PATCH=$PATCH DEV_SET="$C14" DEV_PATHS=$PWD/$O/FFB_J2C14_MCE_paths.txt
zsh $B FFB_J3_R0 DEV_PATCH=$PATCH DEV_SET="$COMMON,$POL"
zsh $B FFB_J3_MCE DEV_MCE=1 DEV_SKIP_LR=1 DEV_PATCH=$PATCH DEV_SET="$COMMON,$POL" DEV_PATHS=$PWD/$O/FFB_J3_MCE_paths.txt
echo "B CHAIN DONE $(date '+%H:%M:%S')" >> $O/b_chain.txt
