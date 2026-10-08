#!/bin/zsh
# db2_2_live.sh -- ROW DB2.2 on the LIVE tree after STOP V passed in the clone: apply, the pilot (P49 chain rule), the value-line control
# against the committed reports (git HEAD), the joint blob (must stay 8234b53d3a93), the guards, the table.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$DB/evidence/db2/live_chain_db22.log; : > "$LOG"; cd "$REPO"
echo "DB2.2 LIVE START $(date '+%H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)" >> "$LOG"
python3 "$DB/apply_DB2_2.py" >> "$LOG" 2>&1 || { echo "STOP: apply failed" >> "$LOG"; exit 1; }
echo "---- $(date '+%H:%M:%S') PILOT (live)" >> "$LOG"
mkdir -p auspac/ledger/logs
$M -batch "run('auspac/run_pilot.m')" > auspac/ledger/logs/DB2_2_pilot.log 2>&1
grep -q "PILOT: ABORTED" auspac/ledger/logs/DB2_2_pilot.log && echo "PILOT: ABORTED" >> "$LOG"
grep -h "PILOT GATE" auspac/gates/pilot_gate_report.txt | head -1 >> "$LOG"; echo "blob after: $(git hash-object auspac/model/consumption_joint.mod)" >> "$LOG"
echo "---- STOP V vs the committed reports (HEAD): differing value lines per report" >> "$LOG"
for r in auspac/blocks/*_block_report.txt; do
  d=$(diff <(git show HEAD:$r | grep "=" | grep -v "stamp\|ANCHOR TEST\|20[0-9][0-9]-[0-9][0-9]-[0-9][0-9][T ][0-9][0-9]:") <(grep "=" $r | grep -v "stamp\|ANCHOR TEST\|20[0-9][0-9]-[0-9][0-9]-[0-9][0-9][T ][0-9][0-9]:") | grep -c "^[<>]")
  echo "$(basename $r): $d differing; $(grep -c 'ANCHOR TEST' $r) tests" >> "$LOG"
done
grep -o "T [0-9]* (" auspac/blocks/*_block_report.txt | sed 's/.*://' | sort | uniq -c >> "$LOG"
echo "---- guards" >> "$LOG"
python3 auspac/aux/check_provenance.py 2>&1 | tail -1 >> "$LOG"; python3 auspac/aux/check_param_shadowing.py 2>&1 | tail -1 >> "$LOG"; python3 auspac/aux/check_provenance_table.py 2>&1 | tail -1 >> "$LOG"
python3 "$DB/tools/db2_2_table.py" >> "$LOG" 2>&1
zsh auspac/aux/run_guard_sweep.sh > "$DB/evidence/db2/live_sweep_db22.log" 2>&1; tail -1 "$DB/evidence/db2/live_sweep_db22.log" >> "$LOG"; grep "^  ! " "$DB/evidence/db2/live_sweep_db22.log" >> "$LOG"
echo "DB2.2 LIVE END $(date '+%H:%M:%S')" >> "$LOG"
