#!/bin/zsh
# sp_c2_battery.sh -- SP.C stage C2: the landing battery SPCC2 in the development clone (PREREG_SP_C1.md §6). Judge by tokens.
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spc1/AUSPAC; EV=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/simulation_properties_2026-10-13/evidence/sp_c/v3/battery; LOG=$EV/chain.log; : > $LOG
echo "SPCC2 START $(date '+%H:%M:%S') | clone blob $(git -C /Users/davidstephan/Documents/AUSPAC hash-object $C/auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)" >> $LOG
( cd $C && zsh auspac/run_step_fast.sh SPCC2 > $EV/battery.log 2>&1 )
if [ -f $C/auspac/ledger/SPCC2.done ]; then cp $C/auspac/ledger/SPCC2.done $EV/; grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY" $C/auspac/ledger/SPCC2.done | cut -c1-220 >> $LOG
  for f in probes/lr_neutrality_report.txt gates/pf_gates_auspac_report.txt probes/class_table_report.txt parity/hyb_monetary_irf_report.txt; do cp $C/auspac/$f $EV/SPCC2_$(basename $f) 2>/dev/null; done
else echo "no SPCC2.done" >> $LOG; tail -30 $EV/battery.log >> $LOG; fi
echo "SPCC2 END $(date '+%H:%M:%S')" >> $LOG
