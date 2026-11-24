#!/bin/zsh
# sw_tierd.sh <label> "<SW_SET>" [extra patch ...] -- PROGRAMME SW: one Tier D run (R0 + MCE class panel, 18-arm R0 LR mini) on B0 + sw_A_patch.py (+ any
# extra patches) with the SW parameters in SW_SET. Copies the variant panel csv and the LR report to ../evidence/td_<label>_*. Judged by its token.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; D=$LIVE/research/model_build/programmes/exchange_rate_closure_2026-11-24; EV=$D/evidence; WS=$HOME/AUSPAC_devws
LAB=$1; SET=$2; shift 2
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
cd $LIVE
SW_PATCH_LIST="$D/tools/sw_A_patch.py ${*:-}" SW_SET=$SET DEV_PATCH=$D/tools/sw_patch_set.py DEV_SET="au_ga_on=0,au_pcib_theta=0" DEV_MCE=1 DEV_LR_ARMS=$ARMS \
  caffeinate -ims zsh auspac/run_dev.sh SW$LAB > $EV/td_$LAB.out 2>&1
grep -q "the dev panel did not finish" $EV/td_$LAB.out && { echo "td_$LAB: NOT MEASURED (a dev panel did not finish)"; exit 1; }   # run_dev prints DONE even then (S2, 2B2E)
grep -q "^DEV SW$LAB: DONE" $EV/td_$LAB.out || { echo "td_$LAB: NOT MEASURED"; tail -5 $EV/td_$LAB.out | cut -c1-200; exit 1; }
LOGF=$(grep -o "log /[^ ]*" $EV/td_$LAB.out | tail -1 | cut -c5-)
cp ${LOGF%.log}_v1.csv $EV/td_${LAB}_panel.csv; cp $WS/auspac/probes/lr_neutrality_report.txt $EV/td_${LAB}_lr.txt
echo "[$(date '+%H:%M:%S')] td_$LAB: $(grep -E 'DEV PANEL DIFF:|LR NEUTRALITY PROBE' $EV/td_$LAB.out | tr '\n' ' ' | cut -c1-260)"
