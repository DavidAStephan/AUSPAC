#!/bin/zsh
# ri_g_clone.sh -- ROW RI.G G3 on a SCRATCH CLONE (PREREG_RI_G.md; ri_b_clone.sh's pattern with its three fixes): clone (the register, the
# .gitignore, the whole archive) -> apply_RI_G.py --root -> pilot -> T0 read (the record's two treated estimates; C-Q1 REPORTED; R0 monetary
# cells) -> recalibration + Check RC -> one git commit (clean status before the battery: the HY exhibit's C-H9) -> mini -> landing battery
# RIGC1 in the clone. Nothing in the main tree is written except evidence. Judge by tokens and mtimes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/remaining_items_2026-10-11
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/rigc; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
EV=$P/evidence/ri_g/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
say "RI.G CLONE START $(date '+%H:%M:%S') | record blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp "$REPO/.gitignore" "$C/.gitignore"
python3 $P/apply_RI_G.py --root $C/auspac >> $LOG 2>&1 || { say "RI.G CLONE: STOP -- apply failed"; exit 1; }
say "---- $(date '+%H:%M:%S') PILOT in the clone"
$M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { say "PILOT: ABORTED (clone_pilot.log)"; say "RI.G CLONE: STOP $(date '+%H:%M:%S')"; exit 1; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | head -2 >> $LOG
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
say "---- $(date '+%H:%M:%S') T0 read (before recalibration)"
$M -batch "addpath('$P/tools'); ri_g_t0('$REPO/auspac', '$C/auspac', '$EV/t0_clone.txt', 'clone before recalibration, vs the live record')" > $EV/clone_t0.log 2>&1
grep -h "estimates\|record\|clone \|C-Q1\|AU_\|+100 bp\|DONE" $EV/t0_clone.txt | cut -c1-220 >> $LOG 2>&1 || say "T0 report missing (clone_t0.log)"
say "---- $(date '+%H:%M:%S') recalibration + Check RC (clone)"
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/clone_recal.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) >> $LOG 2>&1
(cd $C && git init -q . 2>/dev/null && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1); say "clone committed (clean status before the mini and battery)"
say "---- $(date '+%H:%M:%S') mini in the clone"
( cd $C && zsh auspac/run_mini.sh RIGC > $EV/clone_mini.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/clone_mini.log | tail -1 | cut -c1-200 >> $LOG; grep -h "FAIL" $EV/clone_mini.log | grep "^   " | cut -c1-200 >> $LOG
say "---- $(date '+%H:%M:%S') LANDING BATTERY IN THE CLONE | swap $(sysctl -n vm.swapusage)"
( cd $C && zsh auspac/run_step_fast.sh RIGC1 > $EV/clone_battery_RIGC1.log 2>&1 )
if [ -f $C/auspac/ledger/RIGC1.done ]; then
  cp $C/auspac/ledger/RIGC1.done $EV/RIGC1.done
  grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY" $C/auspac/ledger/RIGC1.done | cut -c1-200 >> $LOG
  for f in probes/lr_neutrality_report.txt gates/pf_gates_auspac_report.txt probes/class_table_report.txt parity/hyb_monetary_irf_report.txt; do cp $C/auspac/$f $EV/clone_$(basename $f) 2>/dev/null; done
else say "clone battery: no RIGC1.done"; fi
say "RI.G CLONE END $(date '+%H:%M:%S')"
