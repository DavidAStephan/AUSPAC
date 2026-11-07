#!/bin/zsh
# isc_glance_m9d.sh -- after ISCL1: the Glance R0 lines (run_glance_r0.sh + glance_irfs.py), then row M9(a) Tier D (PREREG_ISB Addendum J). One MATLAB at a time.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/industry_setup_2026-11-06; C=$REPO/research/comparators/comparator_overlays_2026-09-29
LOG=$P/evidence/isc_post/glance_m9d.log; : > $LOG; cd $REPO
say() { echo "$*" >> $LOG; }
say "START $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
zsh $C/run_glance_r0.sh > $P/evidence/isc_post/glance_r0.log 2>&1; say "GLANCE R0: $(tail -2 $P/evidence/isc_post/glance_r0.log | tr '\n' ' ' | cut -c1-200) $(date '+%H:%M:%S')"
( cd $C && python3 glance_irfs.py --auspac glance_r0/auspac_ddform_glance_r0.csv --report glance_r0/comparator_arms_report_glance_r0.txt ) > $P/evidence/isc_post/glance_irfs.log 2>&1; say "GLANCE IRFS: $(tail -1 $P/evidence/isc_post/glance_irfs.log | cut -c1-200)"
DEV_MCE=1 DEV_PATCH=$P/tools/m9_dev_patch.py DEV_LR_ARMS=eps_pop_bar_B,eps_part_bar,eps_hours_bar,eps_ustar_A,eps_eff_bar,eps_c,eps_i,eps_g,eps_s,eps_pibar_au,eps_ustar_B,eps_tp,eps_pQ_nm,eps_pibar_perm,eps_wdr_perm,eps_tot_perm zsh auspac/run_dev.sh M9A > $P/evidence/dev_M9A.log 2>&1
say "M9A TIER D: $(grep -E 'DEV PANEL DIFF|LR|DONE|FAIL' $P/evidence/dev_M9A.log | tail -4 | tr '\n' ' ' | cut -c1-400) $(date '+%H:%M:%S')"
say "DONE $(date '+%H:%M:%S')"
