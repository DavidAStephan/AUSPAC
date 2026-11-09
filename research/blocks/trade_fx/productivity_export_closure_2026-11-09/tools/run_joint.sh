#!/bin/zsh
# run_joint.sh -- §1.-1160 follow-up, Tier D: variants REC record; XA = R72 term off, constant re-based; XB = XA + the relative FEER;
# XC = XB + the world-demand capacity spillover off for shocks (nocap.py);
# each: run_dev.sh phase 1 (R0 class panel vs the record, LR skipped), then the R0 LR mini in the workspace on arms eps_eff_bar, eps_wdr_perm
# and the joint eps_eff_wdr (added to the WORKSPACE probe only). Reports copied to $OUTD.
REPO=/Users/davidstephan/Documents/AUSPAC; T=$REPO/research/blocks/trade_fx/productivity_export_closure_2026-11-09/tools; WS=$HOME/AUSPAC_devws
OUTD=${OUTD:?set OUTD}; mkdir -p $OUTD; cd $REPO
for V in ${=VARS:-REC XA XB}; do
  case $V in
    REC) SET=""; PATCH="" ;;
    XA)  SET="au_xnr_leff=0,au_exp_tar_const=2.928004219420333"; PATCH="" ;;
    XB)  SET="au_xnr_leff=0,au_exp_tar_const=2.928004219420333"; PATCH=$T/feer_rel.py ;;
    XC)  SET="au_xnr_leff=0,au_exp_tar_const=2.928004219420333"; PATCH=$T/patch_xc.py ;;
  esac
  DEV_SKIP_LR=1 DEV_SET="$SET" DEV_PATCH="$PATCH" zsh auspac/run_dev.sh J$V > $OUTD/tierD_$V.txt 2>&1
  grep -q "DONE (" $OUTD/tierD_$V.txt || { echo "$V: TIER D STOP"; continue; }
  python3 $T/lr_joint_arm.py $WS/auspac/probes/lr_probe.m
  ( cd $WS && MINI_REGIMES=R0 MINI_ARMS=eps_eff_bar,eps_wdr_perm,eps_eff_wdr zsh auspac/run_mini.sh DEV_J$V > $OUTD/lr_$V.log 2>&1 )
  cp $WS/auspac/probes/lr_neutrality_report.txt $OUTD/lr_report_$V.txt
  echo "$V: $(grep -h 'LR NEUTRALITY PROBE' $OUTD/lr_report_$V.txt | tail -1 | cut -c1-120)"
done
