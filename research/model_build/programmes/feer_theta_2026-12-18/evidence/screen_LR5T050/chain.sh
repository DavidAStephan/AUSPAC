#!/bin/zsh
# chain.sh -- the LR5 screen at au_theta_feer 0.50 in a fresh clone (m9_chain.sh's recipe): clone, apply, syntax, pilot + gate, then
# run_screen.sh with SCREEN_SKIP_PILOT=1 against the live record's class table. Judge by tokens, never exit codes. Never writes to the live tree.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB
SCR=/private/tmp/claude-501/s/906467884473/scratchpad/screen; C=$SCR/AUSPAC; EV=$SCR/ev; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "LR5 SCREEN CHAIN: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "LR5 SCREEN CHAIN START $(date '+%m-%d %H:%M:%S') | live blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
rm -rf $C; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data; rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD/ $C/research/$RD/; }
done
mkdir -p $C/research/comparators/comparator_overlays_2026-09-29; cp $REPO/research/comparators/comparator_overlays_2026-09-29/twin_arm_map.csv $C/research/comparators/comparator_overlays_2026-09-29/
cp "$REPO/research/open project issues.md" "$C/research/"; cp $REPO/.gitignore $C/.gitignore
(cd $C && git init -q . && git add -A auspac research archive data >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
say "clone made: blob $(git -C $C hash-object auspac/model/consumption_joint.mod)"
python3 $SCR/apply_theta050.py --root $C >> $LOG 2>&1 || stop "apply"
cp $REPO/auspac/probes/class_table_report.txt $EV/record_class_table.txt
$M -batch "fs={'$C/auspac/blocks/feer_theta.m','$C/auspac/model/apply_review_rows.m'}; n=0; for i=1:numel(fs), r=checkcode(fs{i},'-id'); e=r(arrayfun(@(x) any(strcmp(x.id,{'SYNER','NOPAR','PRNBR','EOFER'})), r)); for j=1:numel(e), fprintf('%s:%d %s\n',fs{i},e(j).line,e(j).message); n=n+1; end, end; fprintf('SYNTAX CHECK: %d issue(s)\n', n);" > $EV/syntax.log 2>&1
grep -h "SYNTAX" $EV/syntax.log >> $LOG; grep -q "SYNTAX CHECK: 0 issue" $EV/syntax.log || stop "syntax check"
say "---- $(date '+%H:%M:%S') clone pilot"
( cd $C && $M -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $EV/pilot.log && stop "PILOT: ABORTED (read pilot.log)"
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | cut -c1-200 >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate"
say "clone joint blob $(git -C $C hash-object auspac/model/consumption_joint.mod) | theta line: $(grep -m1 '^au_theta_feer' $C/auspac/model/consumption_joint.mod | cut -c1-60)"
say "---- $(date '+%H:%M:%S') ROW SCREEN"
( cd $C && SCREEN_SKIP_PILOT=1 SCREEN_RECORD_CT=$EV/record_class_table.txt \
  SCREEN_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm,eps_pibar_au,eps_tot_perm,eps_g,eps_i,eps_pQ_nm,eps_wdr_perm zsh auspac/run_screen.sh LR5T050 > $EV/screen.log 2>&1 )
cat $EV/screen.log >> $LOG; cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/ 2>/dev/null; cp $C/auspac/probes/lr_neutrality_report.txt $EV/ 2>/dev/null
grep -q "ROW SCREEN LR5T050: PASS" $EV/screen.log || stop "the screen did not PASS (read screen.log)"
say "LR5 SCREEN CHAIN: DONE $(date '+%H:%M:%S')"
