#!/bin/zsh
# sp_k6b_clone.sh -- ROW SP.K6 (+ K6b, EC 0.07) on a SCRATCH CLONE (PREREG_SP_K6.md); LEAN: clone (register, .gitignore, archive, the research folders
# the pilot reads) -> apply_SP_K6.py --root -> pilot -> C1 (exactly: parameter +au_binv_qtar) -> P1 (the joint target) -> recalibration
# + Check RC -> one commit -> T0 (sp_k_knockout control row: the record, then the clone; the BGP check) -> export -> mini. A STOP halts.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spk6b_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab
EV=$P/evidence/sp_k/clone_k6b; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.K6 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.K6 CLONE START $(date '+%H:%M:%S') | record blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp "$REPO/.gitignore" "$C/.gitignore"
(cd $C && git init -q . 2>/dev/null && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
python3 $P/apply_SP_K6.py --root $C/auspac >> $LOG 2>&1 || stop "apply"; python3 $P/apply_SP_K6b.py --root $C/auspac >> $LOG 2>&1 || stop "apply K6b"
say "---- $(date '+%H:%M:%S') PILOT in the clone"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -10 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | head -2 >> $LOG; say "gate report $(date -r $C/auspac/gates/pilot_gate_report.txt '+%H:%M')"
grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
grep -h "au_binv_df\|au_binv_kacc  \|ANCHOR TEST au_binv_df" $C/auspac/blocks/business_inv_block_report.txt | head -6 | cut -c1-200 >> $LOG
python3 $P/tools/decl_diff.py $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1; cat $EV/c1_decl_diff.txt >> $LOG
grep -q "C1 var .*added \[\] | removed \[\]" $EV/c1_decl_diff.txt && grep -q "C1 varexo .*added \[\] | removed \[\]" $EV/c1_decl_diff.txt \
  && grep -q "C1 parameters .*added \['au_binv_qtar'\] | removed \[\]" $EV/c1_decl_diff.txt || stop "C1: not exactly parameter +au_binv_qtar"
say "C1: PASS (exactly parameter +au_binv_qtar)"
H=$(grep -A1 "name='AU_IB_NM_TARGET'" $C/auspac/model/consumption_joint.mod | tail -1)
echo "$H" | grep -q "au_binv_qtar\*AU_Y_GAP(-1)\|AU_Y_GAP(-1)\*au_binv_qtar" || stop "P1: the joint target does not carry the gap"
grep -h "^au_binv_qtar = " $C/auspac/model/consumption_joint.mod | grep -q "= 1;" || stop "P1: au_binv_qtar not 1"
python3 -c "import re,sys; v=float(re.search(r'(?m)^au_ecm_pac_binv = ([^;]+);', open(sys.argv[1]).read()).group(1)); sys.exit(0 if abs(v-0.07)<1e-12 else 1)" $C/auspac/model/consumption_joint.mod || stop "P1: au_ecm_pac_binv not 0.07"
say "P1: PASS (au_ecm_pac_binv 0.07; the joint target carries au_binv_qtar*AU_Y_GAP(-1) at 1): $H"
say "---- $(date '+%H:%M:%S') recalibration + Check RC"
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/clone_recal.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) >> $LOG 2>&1 || stop "Check RC"
(cd $C && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPK6 >/dev/null 2>&1); say "clone committed: status lines $(cd $C && git status --porcelain | wc -l)"
say "---- $(date '+%H:%M:%S') T0: the knock-out control row, the record then the clone (+ the BGP check)"
( cd $P/tools && $M -batch "sp_k_knockout('$EV/t0_record.txt', '', 1)" > $EV/t0_record.log 2>&1 )
grep -q "SP_K KNOCKOUT: DONE" $EV/t0_record.txt 2>/dev/null || stop "T0 record incomplete"
( cd $P/tools && $M -batch "sp_k_knockout('$EV/t0_clone.txt', '$C/auspac', 1)" > $EV/t0_clone.log 2>&1 )
( cd $P/tools && $M -batch "sp_k_knockout('$EV/t0_clone_off.txt', '$C/auspac', 1, {'au_binv_qtar', 0})" > $EV/t0_clone_off.log 2>&1 )
grep -q "SP_K KNOCKOUT: DONE" $EV/t0_clone_off.txt 2>/dev/null || stop "T0 clone-off incomplete"
grep -q "SP_K KNOCKOUT: DONE" $EV/t0_clone.txt 2>/dev/null || stop "T0 clone incomplete (t0_clone.log)"
grep -h "^control\|^BGP" $EV/t0_record.txt | sed 's/^control (the record)/RECORD               /' >> $LOG
grep -h "^control\|^BGP" $EV/t0_clone.txt | sed 's/^control (the record)/CLONE SP.K6          /' >> $LOG
grep -h "^control\|^BGP" $EV/t0_clone_off.txt | sed 's/^control (the record)/CLONE qtar=0 (EC 0.07 only)/' >> $LOG
say "---- $(date '+%H:%M:%S') export the model object (BEFORE the PF leg: a parameter was added)"
( cd $C && $M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/clone_export.log 2>&1 ); ( cd $C && python3 auspac/aux/model_facts.py --check ) >> $LOG 2>&1
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPK6export >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') mini in the clone (+eps_g, eps_i, eps_s)"
( cd $C && MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm,eps_g,eps_i,eps_pibar_au zsh auspac/run_mini.sh SPK6BC > $EV/clone_mini.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/clone_mini.log | tail -1 | cut -c1-200 >> $LOG; grep -hE "FAIL|MOVING" $EV/clone_mini.log | grep "^   " | cut -c1-200 >> $LOG
say "SP.K6 CLONE END (lean: no clone battery) $(date '+%H:%M:%S')"
