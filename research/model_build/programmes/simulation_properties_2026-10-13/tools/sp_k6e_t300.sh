#!/bin/zsh
# sp_k6e_t300.sh -- R253 (PREREG_SP_K6.md Addendum D): the R0 eps_pibar_au LR rows at T = 300 on the EC-only clone and the record's copy.
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13; EV=$P/evidence/sp_k/live_k6e
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad; LOG=$EV/t300.log; : > $LOG
for W in "CLONE:$SCR/spk6e_clone/AUSPAC" "RECORD:$SCR/spk6_rec/AUSPAC"; do
  N=${W%%:*}; D=${W#*:}; echo "== $N $(date +%H:%M:%S) blob $(git hash-object $D/auspac/model/consumption_joint.mod | cut -c1-12)" >> $LOG
  ( cd $D && MINI_ARMS=eps_pibar_au MINI_REGIMES=R0 MINI_T=300 caffeinate -i zsh auspac/run_mini.sh SPK6ET300 > $EV/t300_$N.log 2>&1 )
  grep -h "LRROW | LR3 | eps_pibar_au | R0 | \(AU_IB \|AU_K \|AU_KB_NM\)" $D/auspac/probes/lr_neutrality_report.txt >> $LOG
done
echo "T300 END $(date +%H:%M:%S)" >> $LOG
