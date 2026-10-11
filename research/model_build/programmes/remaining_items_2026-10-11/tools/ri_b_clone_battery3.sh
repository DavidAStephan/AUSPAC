#!/bin/zsh
# RI.B: the clone battery re-run (RIBC3) after RIBC1's class-table leg aborted on a file the clone lacked (research/open project issues.md,
# class_table_probe.m:495) and the export leg on the clone's commit-less git. Clone-side fixes only; the model and key are RIBC1's.
set -u
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/ribc/AUSPAC; EV=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/remaining_items_2026-10-11/evidence/ri_b/clone; LOG=$EV/clone_chain.log
echo "---- $(date '+%H:%M:%S') RIBC2 VOID at D5 (HY exhibit C-H9: the clone commit tracked generated files; no .gitignore). Clone fixed (repo .gitignore, recommit). RE-RUN RIBC3 (BATTERY_FORCE=1, same key) | swap $(sysctl -n vm.swapusage)" >> $LOG
( cd $C && BATTERY_FORCE=1 zsh auspac/run_step_fast.sh RIBC3 > $EV/clone_battery_RIBC3.log 2>&1 )
if [ -f $C/auspac/ledger/RIBC3.done ]; then
  cp $C/auspac/ledger/RIBC3.done $EV/RIBC3.done
  grep -h "THREE-REGIME SCOREBOARD: \|D[0-9]'\?: \|2x-EDGE\|BATTERY KEY\|KILL" $C/auspac/ledger/RIBC3.done | cut -c1-200 >> $LOG
  for f in probes/lr_neutrality_report.txt gates/pf_gates_auspac_report.txt probes/class_table_report.txt; do cp $C/auspac/$f $EV/clone_$(basename $f) 2>/dev/null; done
else echo "clone battery: no RIBC3.done" >> $LOG; fi
echo "RI.B CLONE BATTERY3 END $(date '+%H:%M:%S')" >> $LOG
