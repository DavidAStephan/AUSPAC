#!/bin/zsh
# sp_b_clone.sh -- ROW SP.B on a SCRATCH CLONE (PREREG_SP_B.md §3; ri_jk_clone.sh's pattern): clone (register, .gitignore, whole archive,
# research folders the pilot reads) -> apply_SP_B.py --root -> pilot -> C1 (declarations; changed lines) -> T0 (C2, S1, C-Q1, R0 cells)
# -> recalibration + Check RC -> one commit -> mini -> landing battery SPBC1. Nothing in the main tree is written except evidence.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spbc; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab
EV=$P/evidence/sp_b/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
say "SP.B CLONE START $(date '+%H:%M:%S') | record blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp "$REPO/.gitignore" "$C/.gitignore"
(cd $C && git init -q . 2>/dev/null && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
python3 $P/apply_SP_B.py --root $C/auspac >> $LOG 2>&1 || { say "SP.B CLONE: STOP -- apply failed"; exit 1; }
say "---- $(date '+%H:%M:%S') PILOT in the clone"
$M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { say "PILOT: ABORTED (clone_pilot.log)"; say "SP.B CLONE: STOP $(date '+%H:%M:%S')"; exit 1; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | head -2 >> $LOG
grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || { say "SP.B CLONE: STOP -- pilot gate not ALL PASS"; exit 1; }
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1; cat $EV/c1_decl_diff.txt >> $LOG
grep -q "C1 verdict: PASS" $EV/c1_decl_diff.txt || { say "SP.B CLONE: STOP at C1 $(date '+%H:%M:%S')"; exit 1; }
say "---- $(date '+%H:%M:%S') T0 read (C2, S1, C-Q1, R0 cells; before recalibration)"
$M -batch "addpath('$P/tools'); sp_b_t0('$REPO/auspac', '$C/auspac', '$EV/t0_SPB.txt', 'SP.B clone before recalibration, vs the live record')" > $EV/clone_t0.log 2>&1
cat $EV/t0_SPB.txt >> $LOG 2>/dev/null || say "T0 report missing (clone_t0.log)"
grep -q "SP_B T0: DONE" $EV/t0_SPB.txt 2>/dev/null || { say "SP.B CLONE: STOP -- T0 incomplete"; exit 1; }
awk '/construction C2/ { if ($0 ~ /USD\)\| on history [0-9.e-]+;/) {} }' $EV/t0_SPB.txt
say "---- $(date '+%H:%M:%S') recalibration + Check RC"
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/clone_recal.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) >> $LOG 2>&1
(cd $C && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPB >/dev/null 2>&1); say "clone committed: status lines $(cd $C && git status --porcelain | wc -l)"
say "---- $(date '+%H:%M:%S') mini in the clone (+eps_pibar_au, eps_i)"
( cd $C && MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm,eps_pibar_au,eps_i zsh auspac/run_mini.sh SPBC > $EV/clone_mini.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/clone_mini.log | tail -1 | cut -c1-200 >> $LOG; grep -h "FAIL" $EV/clone_mini.log | grep "^   " | cut -c1-200 >> $LOG
say "---- $(date '+%H:%M:%S') LANDING BATTERY SPBC1 IN THE CLONE | swap $(sysctl -n vm.swapusage)"
( cd $C && zsh auspac/run_step_fast.sh SPBC1 > $EV/clone_battery_SPBC1.log 2>&1 )
if [ -f $C/auspac/ledger/SPBC1.done ]; then
  cp $C/auspac/ledger/SPBC1.done $EV/SPBC1.done
  grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY" $C/auspac/ledger/SPBC1.done | cut -c1-220 >> $LOG
  for f in probes/lr_neutrality_report.txt gates/pf_gates_auspac_report.txt probes/class_table_report.txt parity/hyb_monetary_irf_report.txt blocks/mining_block_report.txt blocks/imports_block_report.txt; do cp $C/auspac/$f $EV/SPBC1_$(basename $f) 2>/dev/null; done
else say "clone battery: no SPBC1.done"; fi
say "SP.B CLONE END $(date '+%H:%M:%S')"
