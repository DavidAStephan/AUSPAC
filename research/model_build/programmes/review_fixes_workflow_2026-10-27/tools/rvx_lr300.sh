#!/bin/zsh
# rvx_lr300.sh -- after RVXL2's D0 KILL (register §1.-1085): the killed row LR4/eps_pibar_perm/MCE/AU_K (+0.0503 vs tol 0.05; its component AU_KB_NM,
# pinned OPEN in the R143 slow-capital family, +0.0924) at T = 200 (control: must reproduce the battery's +0.050310) and T = 300, on a clone of the
# live tree (R384, joint 0b951ee2b478). DIAGNOSTIC ONLY (the probe downgrades its token when LR_ARMS/LR_REGIMES are set). R203's test (§1.-774/-775).
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/review_fixes_workflow_2026-10-27; EV=$P/evidence/rvx2/lr300; mkdir -p $EV
S=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/rvx_lr300; R=$S/AUSPAC
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; LOG=$EV/lr300.log; : > $LOG
rm -rf $S; mkdir -p $R; rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $R/auspac/; cp -R $REPO/data $R/data; rsync -a --exclude '*.log' $REPO/archive/ $R/archive/
echo "clone joint $(git -C $REPO hash-object $R/auspac/model/consumption_joint.mod)" >> $LOG
for T in 200 300; do
  echo "---- $(date '+%T') T=$T" >> $LOG
  ( cd $R && LR_ARMS=eps_pibar_perm LR_REGIMES=MCE LR_T=$T $M -batch "run('auspac/probes/run_lr_probe.m')" > $EV/lr_T${T}.log 2>&1 )
  grep "LRROW | LR4 | eps_pibar_perm | MCE | AU_KB_NM\|LRROW | LR4 | eps_pibar_perm | MCE | AU_K \|LRROW | LR4 | eps_pibar_perm | MCE | AU_KB_M \|LR NEUTRALITY PROBE" $R/auspac/probes/lr_neutrality_report.txt | cut -c1-200 >> $LOG
  cp $R/auspac/probes/lr_neutrality_report.txt $EV/lr_neutrality_T${T}.txt
done
echo "LR300 END $(date '+%T')" >> $LOG
