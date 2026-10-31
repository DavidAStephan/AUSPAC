#!/bin/zsh
# bc2u_lrlong.sh -- after BCUL1's D0 KILL (8 new rows: AU_M/AU_K eps_i and AU_K, K_over_YSTAR, AU_IG, AU_M, AU_YSTAR_L eps_pibar_au, HY/MCE/R0): the arms eps_i, eps_pibar_au and
# eps_pibar_perm in all three regimes at T = 200 (control: must reproduce BCUL1's dev@T) and T = 300, 400, on a clone of the live tree (BC2.U, joint 3c8f01f2de49). DIAGNOSTIC ONLY
# (the probe downgrades its token when LR_ARMS or LR_T is set; R70: T = 200 is the only scoreable horizon). R203's test (§1.-774/-775), as R385 (§1.-1085).
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/prima_lessons_workflow_2026-10-30; EV=$P/evidence/bc2u_row/lrlong; mkdir -p $EV
S=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/bc2u_lrlong; R=$S/AUSPAC
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; LOG=$EV/lrlong.log; : > $LOG
rm -rf $S; mkdir -p $R; rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $R/auspac/; cp -R $REPO/data $R/data; rsync -a --exclude '*.log' $REPO/archive/ $R/archive/
echo "clone joint $(git -C $REPO hash-object $R/auspac/model/consumption_joint.mod)" >> $LOG
for T in 200 300 400; do
  echo "---- $(date '+%T') T=$T" >> $LOG
  ( cd $R && LR_ARMS=eps_i,eps_pibar_au,eps_pibar_perm LR_T=$T $M -batch "run('auspac/probes/run_lr_probe.m')" > $EV/lr_T${T}.log 2>&1 )
  cp $R/auspac/probes/lr_neutrality_report.txt $EV/lr_neutrality_T${T}.txt
  grep "LR NEUTRALITY PROBE" $EV/lr_neutrality_T${T}.txt | cut -c1-200 >> $LOG
done
echo "LRLONG END $(date '+%T')" >> $LOG
