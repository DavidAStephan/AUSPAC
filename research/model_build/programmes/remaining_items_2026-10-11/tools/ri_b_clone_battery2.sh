#!/bin/zsh
# RI.B: the clone battery re-run (RIBC2) after RIBC1's class-table leg aborted on a file the clone lacked (research/open project issues.md,
# class_table_probe.m:495) and the export leg on the clone's commit-less git. Clone-side fixes only; the model and key are RIBC1's.
set -u
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/ribc/AUSPAC; EV=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/remaining_items_2026-10-11/evidence/ri_b/clone; LOG=$EV/clone_chain.log
echo "---- $(date '+%H:%M:%S') RIBC1 INCOMPLETE (class table aborted: the register absent from the clone; export: no HEAD). Clone fixed (register copied, one git commit). RE-RUN RIBC2 (BATTERY_FORCE=1, same key) | swap $(sysctl -n vm.swapusage)" >> $LOG
( cd $C && BATTERY_FORCE=1 zsh auspac/run_step_fast.sh RIBC2 > $EV/clone_battery_RIBC2.log 2>&1 )
if [ -f $C/auspac/ledger/RIBC2.done ]; then
  cp $C/auspac/ledger/RIBC2.done $EV/RIBC2.done
  grep -h "THREE-REGIME SCOREBOARD: \|D[0-9]'\?: \|2x-EDGE\|BATTERY KEY\|KILL" $C/auspac/ledger/RIBC2.done | cut -c1-200 >> $LOG
  for f in probes/lr_neutrality_report.txt gates/pf_gates_auspac_report.txt probes/class_table_report.txt; do cp $C/auspac/$f $EV/clone_$(basename $f) 2>/dev/null; done
else echo "clone battery: no RIBC2.done" >> $LOG; fi
echo "RI.B CLONE BATTERY2 END $(date '+%H:%M:%S')" >> $LOG
