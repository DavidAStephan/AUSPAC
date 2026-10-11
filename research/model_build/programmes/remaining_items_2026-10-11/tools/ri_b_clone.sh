#!/bin/zsh
# ri_b_clone.sh -- ROW RI.B on a SCRATCH CLONE (PREREG_RI_B.md §3; cn1_clone.sh's pattern): clone -> apply_RI_B.py --root -> pilot -> C1 (R0 blob
# unchanged; MCE/HY differ on the AU_PV_I_UIP line only) -> P1 (ri_b_mce_legs in the clone) -> mini (+eps_pibar_au, eps_i) -> the full landing
# battery in the clone (run_step_fast.sh RIBC1). Nothing in the main tree is written except evidence. Judge by tokens and mtimes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/remaining_items_2026-10-11
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/ribc; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
EV=$P/evidence/ri_b/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
say "RI.B CLONE START $(date '+%H:%M:%S') | record blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"   # RI.B (§1.-790): class_table_probe.m:495 greps the register; without it the D2/D3 leg ABORTS
cp "$REPO/.gitignore" "$C/.gitignore"   # RI.B: hyb_monetary_irf C-H9 counts git-status lines outside the gitignored set
(cd $C && git init -q . 2>/dev/null && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)   # export_auspac_model_object asserts git rev-parse HEAD; say "clone ready $(date '+%H:%M:%S')"
python3 $P/apply_RI_B.py --root $C/auspac >> $LOG 2>&1 || { say "RI.B CLONE: STOP -- apply failed"; exit 1; }
cp $REPO/auspac/model/consumption_joint_mce.mod $EV/record_mce.mod; cp $REPO/auspac/model/consumption_joint_hyb.mod $EV/record_hyb.mod
say "---- $(date '+%H:%M:%S') PILOT in the clone"
$M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { say "PILOT: ABORTED (clone_pilot.log)"; say "RI.B CLONE: STOP $(date '+%H:%M:%S')"; exit 1; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | head -2 >> $LOG
B=$(cd $C && git hash-object auspac/model/consumption_joint.mod); say "C1 clone R0 blob $B (record 56c8b9d48061...)"
[[ $B == 56c8b9d48061* ]] || { say "C1: STOP -- the R0 joint moved"; exit 1; }
for R in mce hyb; do
  N=$(diff $EV/record_$R.mod $C/auspac/model/consumption_joint_$R.mod | grep -c '^[<>]'); say "C1 $R diff lines: $N"
  diff $EV/record_$R.mod $C/auspac/model/consumption_joint_$R.mod | grep '^[<>]' | cut -c1-160 >> $LOG
  [ "$N" = 2 ] || { say "C1: STOP -- $R differs on more than one line"; exit 1; }
done
say "---- $(date '+%H:%M:%S') P1 (ri_b_mce_legs in the clone)"
( cd $C/auspac/model && PF_SETUP_CACHE=1 RIB_TAG=clone_built $M -batch "addpath('$DYN'); addpath('$P/tools'); ri_b_mce_legs" > $EV/clone_p1.log 2>&1 )
grep -h "RI_B MCE LEGS: DONE\|W2 ratio" -A1 $P/evidence/ri_b/ri_b_mce_legs_clone_built.txt >> $LOG 2>&1 || say "P1 report missing (clone_p1.log)"
say "---- $(date '+%H:%M:%S') mini in the clone (+eps_pibar_au, eps_i)"
( cd $C && MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm,eps_pibar_au,eps_i zsh auspac/run_mini.sh RIBC > $EV/clone_mini.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/clone_mini.log | tail -1 | cut -c1-200 >> $LOG; grep -h "FAIL" $EV/clone_mini.log | grep "^   " | cut -c1-200 >> $LOG
cp $C/auspac/probes/lr_neutrality_report.txt $EV/clone_mini_lr_report.txt 2>/dev/null
say "---- $(date '+%H:%M:%S') LANDING BATTERY IN THE CLONE | swap: $(sysctl -n vm.swapusage)"
( cd $C && zsh auspac/run_step_fast.sh RIBC1 > $EV/clone_battery_RIBC1.log 2>&1 )
if [ -f $C/auspac/ledger/RIBC1.done ]; then
  cp $C/auspac/ledger/RIBC1.done $EV/RIBC1.done
  grep -h "THREE-REGIME SCOREBOARD: \|D[0-9]'\?: \|2x-EDGE\|BATTERY KEY\|KILL" $C/auspac/ledger/RIBC1.done | cut -c1-200 >> $LOG
  for f in probes/lr_neutrality_report.txt gates/pf_gates_auspac_report.txt probes/class_table_report.txt; do cp $C/auspac/$f $EV/clone_$(basename $f) 2>/dev/null; done
else say "clone battery: no RIBC1.done"; fi
say "RI.B CLONE END $(date '+%H:%M:%S') | clone blob $(cd $C && git hash-object auspac/model/consumption_joint.mod)"
