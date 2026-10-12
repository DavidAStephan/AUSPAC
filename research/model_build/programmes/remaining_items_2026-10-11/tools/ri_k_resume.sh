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
EV=$P/evidence/ri_j/clone; LOG=$EV/clone_chain.log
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
# ri_k_resume.sh: resumes ri_jk_clone.sh at RI.K's T0B (the first T0B died on a missing sibling data/ beside the RI.J state copy; harness, not a measurement)
say "==== RI.K RESUME $(date '+%H:%M:%S') at T0B (state copy moved to $J with data/ beside it)"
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
