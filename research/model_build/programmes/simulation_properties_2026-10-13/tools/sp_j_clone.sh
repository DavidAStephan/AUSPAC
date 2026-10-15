#!/bin/zsh
# sp_j_clone.sh -- ROW SP.J on a SCRATCH CLONE (PREREG_SP_J.md; R238); LEAN: no clone battery: clone (register, .gitignore, archive, the research folders the
# pilot reads) -> apply_SP_J.py --root -> pilot -> C1 (no declaration changes) -> recalibration + Check RC -> one commit -> T0 (the R0
# cells P1-P5, sp_d_knockout control row on the clone) -> export the model object (BEFORE the PF leg; a parameter was removed) -> mini ->
# landing battery SPD4C1. Nothing in the main tree is written except evidence. A STOP halts. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spj_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab
EV=$P/evidence/sp_j/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.J CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.J CLONE START $(date '+%H:%M:%S') | record blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp "$REPO/.gitignore" "$C/.gitignore"
(cd $C && git init -q . 2>/dev/null && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
python3 $P/apply_SP_J.py --root $C/auspac >> $LOG 2>&1 || stop "apply"
say "---- $(date '+%H:%M:%S') PILOT in the clone"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -10 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | head -2 >> $LOG; say "gate report $(date -r $C/auspac/gates/pilot_gate_report.txt '+%H:%M')"
grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
grep -h "au_consumption_tar_const" $C/auspac/blocks/consumption_block_report.txt | head -3 | cut -c1-200 >> $LOG
grep -h "apply_tg_history" $EV/clone_pilot.log | cut -c1-200 >> $LOG
python3 $P/tools/decl_diff.py $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1; cat $EV/c1_decl_diff.txt >> $LOG
grep -q "C1 verdict: PASS" $EV/c1_decl_diff.txt || stop "C1: a declaration changed"
say "C1: PASS (no declaration changes)"
grep -q "apply_tg_history: AU_HH_OCOR_L history" $EV/clone_pilot.log || stop "P1: apply_tg_history did not run"
grep -h "apply_tg_history:" $EV/clone_pilot.log | cut -c1-200 >> $LOG
say "P1: PASS (the gains term is in the history)"
say "---- $(date '+%H:%M:%S') recalibration + Check RC"
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/clone_recal.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) >> $LOG 2>&1 || stop "Check RC"
(cd $C && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPJ >/dev/null 2>&1); say "clone committed: status lines $(cd $C && git status --porcelain | wc -l)"
say "---- $(date '+%H:%M:%S') T0: the R0 cells P1-P5 on the clone (sp_d_knockout control row)"
( cd $P/tools && $M -batch "sp_d_knockout('$EV/t0_clone.txt', [], '$C/auspac')" > $EV/t0_clone.log 2>&1 )
grep -q "SP_D KNOCKOUT: DONE" $EV/t0_clone.txt 2>/dev/null || stop "T0 incomplete (t0_clone.log)"
grep -h "^control" $EV/t0_clone.txt | sed 's/^control (the record)/CLONE SP.J           /' >> $LOG
say "---- $(date '+%H:%M:%S') export the model object (BEFORE the PF leg: a parameter was removed)"
( cd $C && $M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/clone_export.log 2>&1 ); ( cd $C && python3 auspac/aux/model_facts.py --check ) >> $LOG 2>&1
# (no P1 in SP.E)
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPD4export >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') mini in the clone (+eps_g, eps_i, eps_s)"
( cd $C && MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm,eps_g,eps_i,eps_s zsh auspac/run_mini.sh SPJC > $EV/clone_mini.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/clone_mini.log | tail -1 | cut -c1-200 >> $LOG; grep -h "FAIL" $EV/clone_mini.log | grep "^   " | cut -c1-200 >> $LOG
say "SP.J CLONE END (lean: no clone battery) $(date '+%H:%M:%S')"
