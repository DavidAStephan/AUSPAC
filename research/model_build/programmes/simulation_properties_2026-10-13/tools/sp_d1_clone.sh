#!/bin/zsh
# sp_d1_clone.sh -- ROW SP.D1 on a SCRATCH CLONE (PREREG_SP_D1.md; R217): clone (register, .gitignore, archive, the research folders the
# pilot reads) -> apply_SP_D1.py --root -> pilot -> C1 (exactly w_nm_g removed) -> recalibration + Check RC -> one commit -> T0 (the R0
# cells P1-P5, sp_d_knockout control row on the clone) -> export the model object (BEFORE the PF leg; a parameter was removed) -> mini ->
# landing battery SPDC1. Nothing in the main tree is written except evidence. A STOP halts. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spd1; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab
EV=$P/evidence/sp_d/d1_clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.D1 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.D1 CLONE START $(date '+%H:%M:%S') | record blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp "$REPO/.gitignore" "$C/.gitignore"
(cd $C && git init -q . 2>/dev/null && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
python3 $P/apply_SP_D1.py --root $C/auspac >> $LOG 2>&1 || stop "apply"
say "---- $(date '+%H:%M:%S') PILOT in the clone"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -10 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | head -2 >> $LOG; say "gate report $(date -r $C/auspac/gates/pilot_gate_report.txt '+%H:%M')"
grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
grep -h "au_consumption_tar_const" $C/auspac/blocks/consumption_block_report.txt | head -3 | cut -c1-200 >> $LOG
python3 $P/tools/decl_diff.py $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1; cat $EV/c1_decl_diff.txt >> $LOG
grep -q "^C1 var  .*added \[\] | removed \[\]" $EV/c1_decl_diff.txt && grep -q "^C1 varexo .*added \[\] | removed \[\]" $EV/c1_decl_diff.txt \
  && grep -q "^C1 parameters .*added \[\] | removed \['w_nm_g'\]" $EV/c1_decl_diff.txt || stop "C1: the declaration diff is not exactly the removal of w_nm_g"
say "C1: PASS (exactly w_nm_g removed)"
say "---- $(date '+%H:%M:%S') recalibration + Check RC"
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/clone_recal.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) >> $LOG 2>&1 || stop "Check RC"
(cd $C && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPD1 >/dev/null 2>&1); say "clone committed: status lines $(cd $C && git status --porcelain | wc -l)"
say "---- $(date '+%H:%M:%S') T0: the R0 cells P1-P5 on the clone (sp_d_knockout control row)"
( cd $P/tools && $M -batch "sp_d_knockout('$EV/t0_clone.txt', [], '$C/auspac')" > $EV/t0_clone.log 2>&1 )
grep -q "SP_D KNOCKOUT: DONE" $EV/t0_clone.txt 2>/dev/null || stop "T0 incomplete (t0_clone.log)"
grep -h "^control" $EV/t0_clone.txt | sed 's/^control (the record)/CLONE SP.D1          /' >> $LOG
say "---- $(date '+%H:%M:%S') export the model object (BEFORE the PF leg: a parameter was removed)"
( cd $C && $M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/clone_export.log 2>&1 ); ( cd $C && python3 auspac/aux/model_facts.py --check ) >> $LOG 2>&1
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPD1export >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') mini in the clone (+eps_g, eps_i)"
( cd $C && MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm,eps_g,eps_i zsh auspac/run_mini.sh SPDC > $EV/clone_mini.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/clone_mini.log | tail -1 | cut -c1-200 >> $LOG; grep -h "FAIL" $EV/clone_mini.log | grep "^   " | cut -c1-200 >> $LOG
say "---- $(date '+%H:%M:%S') LANDING BATTERY SPDC1 IN THE CLONE | swap $(sysctl -n vm.swapusage)"
( cd $C && zsh auspac/run_step_fast.sh SPDC1 > $EV/clone_battery_SPDC1.log 2>&1 )
if [ -f $C/auspac/ledger/SPDC1.done ]; then
  cp $C/auspac/ledger/SPDC1.done $EV/SPDC1.done
  grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY" $C/auspac/ledger/SPDC1.done | cut -c1-220 >> $LOG
  for f in probes/lr_neutrality_report.txt gates/pf_gates_auspac_report.txt probes/class_table_report.txt aux/three_regime_report.txt blocks/consumption_block_report.txt; do cp $C/auspac/$f $EV/SPDC1_$(basename $f) 2>/dev/null; done
else say "clone battery: no SPDC1.done"; tail -30 $EV/clone_battery_SPDC1.log >> $LOG; fi
say "SP.D1 CLONE END $(date '+%H:%M:%S')"
