#!/bin/zsh
# b_clone_chain.sh -- five-fixes RUN B, J4: the clone pilot (price 0.024 + consumption 0.07 patched in the clone's blocks, hours 0.162838 by the
# block's own hook AUSPAC_LK), then Tier D R0 + MCE on the clone's joint with the RER-gap and user-cost coefficients set on top (FF_SET).
# ONE MATLAB at a time; the pilot runs in the scratch clone only; judge by 'PILOT GATE' / 'PILOT: ABORTED' and 'DEV ... DONE'.
H=/Users/davidstephan/Documents/AUSPAC/research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/five_fixes/runs; C=$H/clone; O=$H/logs
( unset AUSPAC_ROOT; source $C/auspac/aux/auspac_env.sh; [ "$AUSPAC_ROOT" = "$C" ] || { echo "AUSPAC_ROOT is $AUSPAC_ROOT, not the clone"; exit 1; }
  cd $C && AUSPAC_LK=0.162838 caffeinate -ims "$AUSPAC_MATLAB" -batch "run('auspac/run_pilot.m')" > $O/FFB_J4_pilot.log 2>&1 )
grep -h "PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | tail -2 >> $O/b_chain.txt; grep -h "PILOT: ABORTED" $O/FFB_J4_pilot.log >> $O/b_chain.txt
echo "clone joint $(git -C $C hash-object auspac/model/consumption_joint.mod) $(date '+%H:%M:%S')" >> $O/b_chain.txt
cp $C/auspac/model/consumption_joint.mod $H/joint_ff_j4.mod; diff /Users/davidstephan/Documents/AUSPAC/auspac/model/consumption_joint.mod $H/joint_ff_j4.mod > $H/J4_joint_diff.txt
grep -q "PILOT: ABORTED" $O/FFB_J4_pilot.log && { echo "J4 PILOT ABORTED" >> $O/b_chain.txt; exit 1; }
UC="au_rkb_ar_L1=0.929,au_rkb_i10y=0.071,au_rkb_fisher=0.071,au_rkb_rpk=0.175647468,au_rkb_cgk=0.0700486,au_rkb_cit=0.250924954"
cd /Users/davidstephan/Documents/AUSPAC
zsh $H/b_run.sh FFB_J4_R0 DEV_PATCH=$H/devpatch_clone_joint.py FF_JOINT=$H/joint_ff_j4.mod FF_SET="au_s_rho=0.87,$UC"
zsh $H/b_run.sh FFB_J4_MCE DEV_MCE=1 DEV_SKIP_LR=1 DEV_PATCH=$H/devpatch_clone_joint.py FF_JOINT=$H/joint_ff_j4.mod FF_SET="au_s_rho=0.87,$UC" DEV_PATHS=$O/FFB_J4_MCE_paths.txt
echo "B CLONE CHAIN DONE $(date '+%H:%M:%S')" >> $O/b_chain.txt
