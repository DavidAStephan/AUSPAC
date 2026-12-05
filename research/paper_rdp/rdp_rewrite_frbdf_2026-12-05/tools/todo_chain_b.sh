#!/bin/zsh
# todo_chain_b.sh -- programme RW, Stage 5 TODOs (register §1.-1244), after chain A: (1) rw_todo_probe (R0); (2) the announced-for-Q20 rate
# rise in MCE and HY (specs in evidence/specs; their out/ folders are moved into evidence/ so Check SCN never sees them); (3) the seven
# PHASE_OC optimal-control examples (the record's own specs). One MATLAB at a time; judge each by its report token.
cd "$(dirname "$0")/../../../.." || exit 1
source auspac/aux/auspac_env.sh
EV=research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence
M="$AUSPAC_MATLAB"
echo "chain B start $(date '+%F %T') model $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
echo "(1) rw_todo_probe $(date '+%T')"
"$M" -batch "run('research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/tools/run_rw_todo_probe.m')" > "$EV/rw_todo_probe.log" 2>&1
tail -1 "$EV/rw_todo_probe_report.txt"
for R in MCE HY; do
  echo "(2) announced Q20 $R $(date '+%T')"
  zsh auspac/scenario/run_scenario.sh "$EV/specs/RW_announced_q20_$R.json" > "$EV/RW_announced_q20_$R.log" 2>&1
  head -1 "auspac/scenario/out/RW_announced_q20_$R/report.txt"
  rm -rf "$EV/out_RW_announced_q20_$R"; mv "auspac/scenario/out/RW_announced_q20_$R" "$EV/out_RW_announced_q20_$R"
done
for S in auspac/scenario/specs/PHASE_OC_*.json; do
  N=$(basename "$S" .json)
  echo "(3) $N $(date '+%T')"
  zsh auspac/scenario/run_scenario.sh "$S" > "$EV/$N.log" 2>&1
  head -1 "auspac/scenario/out/$N/report.txt"
done
echo "chain B end $(date '+%F %T')"
