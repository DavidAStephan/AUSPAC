#!/bin/zsh
# ri_jk_clone.sh -- ROWS RI.J then RI.K on ONE SCRATCH CLONE (PREREG_RI_J.md §3; ri_g_clone.sh's pattern): clone (the register, the .gitignore,
# the whole archive) -> apply_RI_J.py --root -> pilot -> T0 read (C-Q1 REPORTED, ri_g_t0) -> recalibration + Check RC -> commit -> mini ->
# landing battery RIJC1 -> ONLY on NO KILL: apply_CN1.py (v3 staged) --root -> pilot -> T0B (cn1_t0b vs the RIJC1 clone state, copied
# before CN1 is applied) -> recalibration + Check RC -> commit -> mini -> landing battery CN1C5. Nothing in the main tree is written except
# evidence. Judge by tokens and mtimes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/remaining_items_2026-10-11
DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/rijc; C=$SCR/AUSPAC; J=$SCR/RIJ/auspac   # RI.K: io_content_weights reads data/ BESIDE auspac/, so the state copy gets its own folder
M=/Applications/MATLAB_R2026a.app/bin/matlab
EV=$P/evidence/ri_j/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
battery() {   # $1 tag
  say "---- $(date '+%H:%M:%S') LANDING BATTERY $1 IN THE CLONE | swap $(sysctl -n vm.swapusage)"
  ( cd $C && zsh auspac/run_step_fast.sh $1 > $EV/clone_battery_$1.log 2>&1 )
  if [ -f $C/auspac/ledger/$1.done ]; then
    cp $C/auspac/ledger/$1.done $EV/$1.done
    grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY" $C/auspac/ledger/$1.done | cut -c1-220 >> $LOG
    for f in probes/lr_neutrality_report.txt gates/pf_gates_auspac_report.txt probes/class_table_report.txt parity/hyb_monetary_irf_report.txt; do cp $C/auspac/$f $EV/$1_$(basename $f) 2>/dev/null; done
  else say "clone battery: no $1.done"; fi
}
recal_commit() {   # $1 label
  say "---- $(date '+%H:%M:%S') recalibration + Check RC ($1)"
  ( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/clone_recal_$1.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) >> $LOG 2>&1
  (cd $C && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m "$1" >/dev/null 2>&1); say "clone committed ($1): status lines $(cd $C && git status --porcelain | wc -l)"
}
say "RI.J/K CLONE START $(date '+%H:%M:%S') | record blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp "$REPO/.gitignore" "$C/.gitignore"
(cd $C && git init -q . 2>/dev/null && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
# ================= RI.J =================
python3 $P/apply_RI_J.py --root $C/auspac >> $LOG 2>&1 || { say "RI.J CLONE: STOP -- apply failed"; exit 1; }
say "---- $(date '+%H:%M:%S') RI.J PILOT in the clone"
$M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot_RIJ.log 2>&1
grep -q "PILOT: ABORTED" $EV/clone_pilot_RIJ.log && { say "PILOT: ABORTED (clone_pilot_RIJ.log)"; say "RI.J CLONE: STOP $(date '+%H:%M:%S')"; exit 1; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | head -2 >> $LOG
grep -h "IMPOSED (ROW RI.J" $C/auspac/blocks/financial_block_report.txt 2>/dev/null | cut -c1-220 >> $LOG || say "financial report: no RI.J line"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
say "---- $(date '+%H:%M:%S') RI.J T0 read (C-Q1 REPORTED, before recalibration)"
$M -batch "addpath('$P/tools'); ri_g_t0('$REPO/auspac', '$C/auspac', '$EV/t0_RIJ.txt', 'RI.J clone before recalibration, vs the live record')" > $EV/clone_t0_RIJ.log 2>&1
grep -h "C-Q1\|AU_\|+100 bp\|DONE" $EV/t0_RIJ.txt | cut -c1-220 >> $LOG 2>&1 || say "T0 report missing (clone_t0_RIJ.log)"
recal_commit RIJ
say "---- $(date '+%H:%M:%S') RI.J mini in the clone (+eps_pibar_au, eps_i)"
( cd $C && MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm,eps_pibar_au,eps_i zsh auspac/run_mini.sh RIJC > $EV/clone_mini_RIJ.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/clone_mini_RIJ.log | tail -1 | cut -c1-200 >> $LOG; grep -h "FAIL" $EV/clone_mini_RIJ.log | grep "^   " | cut -c1-200 >> $LOG
battery RIJC1
grep -q "THREE-REGIME SCOREBOARD: NO KILL" $EV/RIJC1.done 2>/dev/null || { say "RI.J: not NO KILL -- RI.K NOT RUN. END $(date '+%H:%M:%S')"; exit 0; }
# ================= RI.K (CN1 v5 = v3 on RI.J) =================
rm -rf $SCR/RIJ; mkdir -p $SCR/RIJ; rsync -a --exclude 'ledger/' $C/auspac/ $J/; cp -R $C/data $SCR/RIJ/data   # the RI.J state, the T0B's 'record' side
python3 $DB/apply_CN1.py --root $C/auspac >> $LOG 2>&1 || { say "RI.K CLONE: STOP -- apply_CN1 failed"; exit 1; }
say "---- $(date '+%H:%M:%S') RI.K PILOT in the clone"
$M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot_RIK.log 2>&1
grep -q "PILOT: ABORTED" $EV/clone_pilot_RIK.log && { say "PILOT: ABORTED (clone_pilot_RIK.log)"; say "RI.K CLONE: STOP $(date '+%H:%M:%S')"; exit 1; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | head -2 >> $LOG
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod) | X_AU_SREF lines $(grep -c X_AU_SREF $C/auspac/model/consumption_joint.mod)"
say "---- $(date '+%H:%M:%S') RI.K T0B (C-Q1, construction, purpose, sides) vs the RI.J clone state"
$M -batch "addpath('$DB/tools'); cn1_t0b('$J', '$C/auspac', '$EV/t0b_RIK.txt', 'CN1 v5 clone before recalibration, vs the RI.J clone')" > $EV/clone_t0b_RIK.log 2>&1
grep -h "C-Q1\|construction\|PURPOSE\|SIDE\|T0B: DONE" $EV/t0b_RIK.txt >> $LOG 2>&1 || say "T0B report missing (clone_t0b_RIK.log)"
grep -q "C-Q1 verdict: PASS" $EV/t0b_RIK.txt 2>/dev/null || { say "RI.K CLONE: STOP at C-Q1 $(date '+%H:%M:%S')"; exit 0; }
recal_commit RIK
say "---- $(date '+%H:%M:%S') RI.K mini in the clone"
( cd $C && zsh auspac/run_mini.sh CN1C > $EV/clone_mini_RIK.log 2>&1 )
grep -h "LR NEUTRALITY PROBE" $EV/clone_mini_RIK.log | tail -1 | cut -c1-200 >> $LOG; grep -h "FAIL" $EV/clone_mini_RIK.log | grep "^   " | cut -c1-200 >> $LOG
battery CN1C5
say "RI.J/K CLONE END $(date '+%H:%M:%S')"
