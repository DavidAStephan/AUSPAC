#!/bin/zsh
# The PHASE set on the new close anchor HMC1 (sealed by citation of full battery HMF1; joint 87a34d84bad6): the three band twins (Check SCN S3/S8)
# and the seven optimal-control reports (S6), then oc_cite.py snapshot and Check SCN. Judge each by its own token, never an exit code.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; cd $REPO; source auspac/aux/auspac_env.sh
export REQUIRE_AC=0
L=$REPO/research/model_build/programmes/ausm_ideas_2026-12-01/hours_mkt/phase
LOG=$L/hm_phase.log
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*" >> $LOG; }
caffeinate -ims -w $$ &
say "PHASE START | joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
for S in PHASE_EXAMPLE_commodity_price_bands PHASE_EXAMPLE_policy_rate_bands PHASE_EXAMPLE_world_demand_bands \
         PHASE_OC_EXAMPLE_R0 PHASE_OC_EXAMPLE_R0_ELB PHASE_OC_EXAMPLE_SCN_R0 PHASE_OC_EXAMPLE_MCE PHASE_OC_EXAMPLE_SCN_MCE \
         PHASE_OC_EXAMPLE_SCN_MCE_FLOOR PHASE_OC_EXAMPLE_HY; do
  say "$S start"
  zsh auspac/scenario/run_scenario.sh auspac/scenario/specs/$S.json > $L/$S.out 2>&1
  say "$S: $(grep -h '^SCENARIO' $L/$S.out | tail -1) | $(grep -h 'model sha1' auspac/scenario/out/$S/report.txt 2>/dev/null | head -1 | cut -c1-80)"
done
say "oc_cite snapshot: $(python3 auspac/scenario/oc_cite.py snapshot 2>&1 | tail -1)"
say "$(python3 auspac/aux/check_scenario_tool.py 2>&1 | grep -E '^CHECK' | tail -1)"
say "PHASE DONE"
