#!/bin/zsh
# db2_2_clone.sh -- ROW DB2.2 in a SCRATCH CLONE (from db5_6_clone.sh): clone, apply_DB2_2.py, the pilot, then STOP V (no value line moved; the joint blob identical).
# (rebuilds the joint through build_joint -> apply_live_n_target 'ygap_rwT'), Tier-0 C-Q1 vs the live record, recalibration + re-read, the
# four R0 dumps and the R198a lobe statistic, the STOP-B control (the record form rebuilt on the clone must equal the live joint), the mini
# (its MCE/HY legs exercise build_joint_mce's T-base path). Nothing in the main tree is written. Judge by the pilot gate line and the tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad/db2_2_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
LOG=$DB/evidence/db2/clone_chain_db22.log; [ -f "$LOG" ] && mv "$LOG" "$DB/evidence/db2/clone_chain_db22_attempt$(date +%H%M).log"; : > "$LOG"
echo "DB2.2 CLONE START $(date '+%H:%M:%S') | clone $C | live record blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod)" >> "$LOG"
rm -rf "$SCR"; mkdir -p "$C/archive"
rsync -a --exclude '*.log' --exclude 'ledger/' "$REPO/auspac/" "$C/auspac/"; cp -R "$REPO/data" "$C/data"
cp "$REPO/archive/au_pac.mod" "$C/archive/"; cp -R "$REPO/archive/aux" "$C/archive/aux"
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  mkdir -p "$C/research/$(dirname $RD)"; rsync -a --exclude '*.log' "$REPO/research/$RD" "$C/research/$(dirname $RD)/" 2>>"$LOG" || echo "rsync $RD: $?" >> "$LOG"
done
cd "$C"; git init -q . 2>/dev/null; echo "clone ready $(date '+%H:%M:%S')" >> "$LOG"
python3 "$DB/apply_DB2_2.py" --root "$C/auspac" >> "$LOG" 2>&1 || { echo "DB2.2 CLONE: STOP -- apply failed" >> "$LOG"; exit 1; }
grep -c "ROW DB2.2" auspac/blocks/*.m | grep -v ":0" >> "$LOG"
echo "---- $(date '+%H:%M:%S') PILOT in the clone" >> "$LOG"
$M -batch "run('$C/auspac/run_pilot.m')" > "$DB/evidence/db2/clone_pilot_db22.log" 2>&1
grep -q "PILOT: ABORTED" "$DB/evidence/db2/clone_pilot_db22.log" && echo "PILOT: ABORTED (see clone_pilot_db22.log)" >> "$LOG"
grep -h "PILOT GATE" "$C/auspac/gates/pilot_gate_report.txt" 2>/dev/null | head -1 >> "$LOG"
echo "---- $(date '+%H:%M:%S') STOP V: value lines of every block report, record vs clone (timestamps excluded); joint blob" >> "$LOG"
for r in $REPO/auspac/blocks/*_block_report.txt; do b=$(basename $r); d=$(diff <(grep "=" $r | grep -v "stamp\|ANCHOR TEST\|20[0-9][0-9]-[0-9][0-9]-[0-9][0-9][T ][0-9][0-9]:") <(grep "=" $C/auspac/blocks/$b | grep -v "stamp\|ANCHOR TEST\|20[0-9][0-9]-[0-9][0-9]-[0-9][0-9][T ][0-9][0-9]:") | grep -c "^[<>]"); echo "$b: $d differing value lines; $(grep -c 'ANCHOR TEST' $C/auspac/blocks/$b) ANCHOR TEST lines" >> "$LOG"; done
echo "clone joint blob $(git hash-object auspac/model/consumption_joint.mod) vs record $(cd $REPO && git hash-object auspac/model/consumption_joint.mod)" >> "$LOG"
grep -h "ANCHOR TEST" $C/auspac/blocks/*_block_report.txt > "$DB/evidence/db2/anchor_tests_clone.txt"; wc -l < "$DB/evidence/db2/anchor_tests_clone.txt" >> "$LOG"
echo "DB2.2 CLONE END $(date '+%H:%M:%S')" >> "$LOG"
