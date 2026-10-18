#!/bin/zsh
# sp_p4_t300.sh -- R269 (PREREG_SP_P3.md Addendum F): the R0 eps_pibar_au LR rows at T = 300 on the combined price clone and a scratch copy of the record.
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13; EV=$P/evidence/sp_p/clone_p4
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad; LOG=$EV/t300.log; : > $LOG
R=$SCR/spp4_rec/AUSPAC; rm -rf $SCR/spp4_rec; mkdir -p $R/archive $R/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $R/auspac/; cp -R $REPO/data $R/data; rsync -a --exclude '*.log' $REPO/archive/ $R/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  [ -d $REPO/research/$RD ] && { mkdir -p $R/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' $REPO/research/$RD $R/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$R/research/"
for W in "CLONE:$SCR/spp4_clone/AUSPAC" "RECORD:$R"; do
  N=${W%%:*}; D=${W#*:}; echo "== $N $(date +%H:%M:%S) blob $(git -C $REPO hash-object $D/auspac/model/consumption_joint.mod | cut -c1-12)" >> $LOG
  ( cd $D && MINI_ARMS=eps_pibar_au MINI_REGIMES=R0 MINI_T=300 caffeinate -i zsh auspac/run_mini.sh SPP4T300 > $EV/t300_$N.log 2>&1 )
  grep -h "run stamp\|LRROW | LR3 | eps_pibar_au | R0 | \(AU_NFA_GDP\|AU_K \|AU_KB_NM\|RER\)" $D/auspac/probes/lr_neutrality_report.txt | cut -c1-200 >> $LOG
done
echo "T300 END $(date +%H:%M:%S)" >> $LOG
