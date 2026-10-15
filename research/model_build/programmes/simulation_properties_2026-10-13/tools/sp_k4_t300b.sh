#!/bin/zsh
# sp_k4_t300b.sh -- R247 (PREREG_SP_K4.md Addendum C): the HY eps_pibar_au LR rows at T = 300 on the SP.K4 clone and the record's scratch copy.
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13; EV=$P/evidence/sp_k/live
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad
LOG=$EV/t300b.log; : > $LOG
for W in "CLONE:$SCR/spk4_clone/AUSPAC" "RECORD:$SCR/spk4_rec/AUSPAC"; do
  N=${W%%:*}; D=${W#*:}; echo "== $N $(date +%H:%M:%S) blob $(git hash-object $D/auspac/model/consumption_joint.mod | cut -c1-12)" >> $LOG
  ( cd $D && MINI_ARMS=eps_pibar_au MINI_REGIMES=HY MINI_T=300 caffeinate -i zsh auspac/run_mini.sh SPK4T300B > $EV/t300b_$N.log 2>&1 )
  grep -h "LRROW | LR3 | eps_pibar_au | HY | \(AU_IB \|AU_K \|AU_KB_NM\)" $D/auspac/probes/lr_neutrality_report.txt >> $LOG
done
echo "T300B END $(date +%H:%M:%S)" >> $LOG
