#!/bin/zsh
# db5_3_post.sh -- after DB5L2 + the text hand acts (register §1.-776): the sector probe (Check SEC), the seven landing examples (Check SCN; they
# carry the rewritten disclosure 11), the comparator sentinel DB5L2. One MATLAB at a time.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; EV=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07/evidence/db5
LOG=$EV/post_chain_db53.log; : > "$LOG"; cd "$REPO"
echo "DB5.3 POST START $(date '+%H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)" >> "$LOG"
zsh auspac/run_sector_probe.sh > "$EV/post_sector_probe.log" 2>&1; python3 auspac/aux/check_sector_layer.py 2>&1 | tail -1 | cut -c1-200 >> "$LOG"
for s in $REPO/auspac/scenario/specs/EXAMPLE_*.json; do zsh auspac/scenario/run_scenario.sh $s > "$EV/post_example_$(basename $s .json).log" 2>&1; echo "$(basename $s): $(grep -h '^SCENARIO\|RUN FAILED\|REFUSED\|C-DISC' "$EV/post_example_$(basename $s .json).log" | tail -2 | tr '\n' ' ' | cut -c1-200)" >> "$LOG"; done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -1 | cut -c1-200 >> "$LOG"
echo "---- $(date '+%H:%M:%S') comparator sentinel DB5L2" >> "$LOG"
( cd research/comparators/comparator_overlays_2026-09-29 && zsh run_rerun_sentinel.sh DB5L2 > "$EV/post_sentinel_db53.log" 2>&1 && python3 sentinel_compare.py DB5L2 > "$EV/sentinel_compare_DB5L2.txt" 2>&1 ); tail -6 "$EV/sentinel_compare_DB5L2.txt" >> "$LOG" 2>&1
zsh auspac/aux/run_guard_sweep.sh > "$EV/post_sweep_db53.log" 2>&1; grep "^  !\|GUARD SWEEP" "$EV/post_sweep_db53.log" | cut -c1-200 >> "$LOG"
echo "DB5.3 POST END $(date '+%H:%M:%S')" >> "$LOG"
