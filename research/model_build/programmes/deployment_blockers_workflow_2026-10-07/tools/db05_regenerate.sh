#!/bin/zsh
# db05_regenerate.sh -- row DB0.5: the ONE MATLAB pass that regenerates every example report after the tier split
# (six EXAMPLE_* landing specs first, then the three PHASE_EXAMPLE_*_bands twins, then the seven PHASE_OC_EXAMPLE_*).
# One MATLAB at a time; each run is judged by the verdict line run_scenario.sh prints (C-FRESH), never by the exit code.
# Log: research/model_build/programmes/deployment_blockers_workflow_2026-10-07/evidence/db0/db05_regen.log
set -u
cd "$(dirname "$0")/../../../../.."
LOG=research/model_build/programmes/deployment_blockers_workflow_2026-10-07/evidence/db0/db05_regen.log
: > "$LOG"
echo "DB05 REGEN START $(date '+%Y-%m-%d %H:%M:%S') | $(sysctl vm.swapusage)" >> "$LOG"
for s in auspac/scenario/specs/EXAMPLE_*.json auspac/scenario/specs/PHASE_EXAMPLE_*.json auspac/scenario/specs/PHASE_OC_EXAMPLE_*.json; do
  T0=$(date +%s)
  echo "---- $(date '+%H:%M:%S') RUN $s" >> "$LOG"
  zsh auspac/scenario/run_scenario.sh "$s" >> "$LOG" 2>&1
  echo "---- $(date '+%H:%M:%S') DONE $s in $(( $(date +%s) - T0 )) s" >> "$LOG"
done
echo "DB05 REGEN END $(date '+%Y-%m-%d %H:%M:%S') | $(sysctl vm.swapusage)" >> "$LOG"
