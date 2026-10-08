#!/bin/zsh
# db8_examples.sh -- ROW DB8.3: run the new surprise example, then re-run the six other landing-set examples so every live report carries the
# rewritten DISCLOSURES line 9 (Check SCN S8 counts lines; the text is re-printed only by a re-run). One MATLAB at a time, under caffeinate.
set -u; cd /Users/davidstephan/Documents/AUSPAC
LOG=research/model_build/programmes/deployment_blockers_workflow_2026-10-07/evidence/db8/examples_chain.log; mkdir -p "$(dirname $LOG)"
echo "DB8 examples chain START $(date '+%F %T')" > "$LOG"
for s in auspac/scenario/specs/EXAMPLE_policy_rate_MCE_surprise.json auspac/scenario/specs/EXAMPLE_policy_rate.json auspac/scenario/specs/EXAMPLE_commodity_price.json auspac/scenario/specs/EXAMPLE_world_demand.json auspac/scenario/specs/EXAMPLE_policy_rate_MCE.json auspac/scenario/specs/EXAMPLE_policy_rate_HY.json auspac/scenario/specs/EXAMPLE_world_demand_MCE.json; do
  echo "---- $(date '+%T') $s" >> "$LOG"; caffeinate -i zsh auspac/scenario/run_scenario.sh "$s" >> "$LOG" 2>&1
done
python3 auspac/aux/check_scenario_tool.py >> "$LOG" 2>&1; echo "DB8 examples chain END $(date '+%F %T')" >> "$LOG"
