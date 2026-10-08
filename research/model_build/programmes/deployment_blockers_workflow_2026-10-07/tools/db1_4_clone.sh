#!/bin/zsh
# db1_4_clone.sh -- ROW DB1.4 in a SCRATCH CLONE (workflow §0 0.10; run_origin.sh's clone pattern): clone, apply_DB1_4.py on the clone,
# the pilot in the clone (re-mint + rebuild the joint), then the Tier-0 reads (db1_4_t0.m) against the record. Nothing in the main tree
# is written. Judge by the pilot gate line and the T0 'DB1.4 T0: DONE' token.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad/db1_4_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$DB/evidence/db1/clone_chain.log; : > "$LOG"
echo "DB1.4 CLONE START $(date '+%H:%M:%S') | clone $C" >> "$LOG"
rm -rf "$SCR"; mkdir -p "$C/archive"
rsync -a --exclude '*.log' --exclude 'ledger/' "$REPO/auspac/" "$C/auspac/"; cp -R "$REPO/data" "$C/data"
cp "$REPO/archive/au_pac.mod" "$C/archive/"; cp -R "$REPO/archive/aux" "$C/archive/aux"
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  mkdir -p "$C/research/$(dirname $RD)"; rsync -a --exclude '*.log' "$REPO/research/$RD" "$C/research/$(dirname $RD)/" 2>>"$LOG" || echo "rsync $RD: $?" >> "$LOG"
done
cd "$C"; git init -q . 2>/dev/null; echo "clone ready $(date '+%H:%M:%S')" >> "$LOG"
python3 "$DB/apply_DB1_4.py" --root "$C/auspac" >> "$LOG" 2>&1
grep -c "ROW DB1.4" auspac/blocks/consumption.mod auspac/blocks/employment.mod auspac/blocks/business_inv.mod auspac/blocks/prices.mod >> "$LOG"
echo "---- $(date '+%H:%M:%S') PILOT in the clone" >> "$LOG"
$M -batch "run('$C/auspac/run_pilot.m')" > "$DB/evidence/db1/clone_pilot.log" 2>&1
grep -h "PILOT GATE\|PILOT: ABORTED\|WALL 5\|mint" "$C/auspac/gates/pilot_gate_report.txt" 2>/dev/null | head -5 >> "$LOG"
echo "clone joint blob: $(git hash-object auspac/model/consumption_joint.mod)" >> "$LOG"
echo "---- $(date '+%H:%M:%S') T0 reads" >> "$LOG"
$M -batch "addpath('$DB/tools'); db1_4_t0('$REPO/auspac', '$C/auspac', '$DB/evidence/db1/t0_db1_4.txt')" > "$DB/evidence/db1/clone_t0.log" 2>&1
tail -3 "$DB/evidence/db1/t0_db1_4.txt" >> "$LOG" 2>&1
echo "DB1.4 CLONE END $(date '+%H:%M:%S')" >> "$LOG"
