#!/bin/zsh
# sp_k4_t300.sh -- R245 (PREREG_SP_K4.md Addendum B): the MCE eps_g LR row at T = 300 on the SP.K4 clone and on a scratch copy of the record.
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13; EV=$P/evidence/sp_k/clone
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad
C=$SCR/spk4_clone/AUSPAC; RC=$SCR/spk4_rec/AUSPAC; LOG=$EV/t300.log; : > $LOG
rm -rf $SCR/spk4_rec; mkdir -p $RC; rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $RC/auspac/; cp -R $REPO/data $RC/data; rsync -a --exclude '*.log' $REPO/archive/ $RC/archive/
for W in "CLONE:$C" "RECORD:$RC"; do
  N=${W%%:*}; D=${W#*:}; echo "== $N $(date +%H:%M:%S)" >> $LOG
  ( cd $D && MINI_ARMS=eps_g MINI_REGIMES=MCE MINI_T=300 caffeinate -i zsh auspac/run_mini.sh SPK4T300 > $EV/t300_$N.log 2>&1 )
  grep -h "LRROW | LR3 | eps_g | MCE | AU_G " $D/auspac/probes/lr_neutrality_report.txt >> $LOG
done
echo "T300 END $(date +%H:%M:%S)" >> $LOG
