#!/bin/zsh
# db2_4_clone.sh -- ROW DB2.4 in a SCRATCH CLONE: clone, hook (apply_DB2_4_hook.py), the pilot with AUSPAC_EC_PROFILE=1 (the three hosts'
# profiles are written during their blocks), collect blocks/*_ec_profile.txt into evidence/db2/. The clone's joint must equal the live blob
# (the hook restores every value). Nothing in the main tree is written.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad/db2_4_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$DB/evidence/db2/clone_chain_db24.log; : > "$LOG"
echo "DB2.4 CLONE START $(date '+%H:%M:%S') | live blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod)" >> "$LOG"
rm -rf "$SCR"; mkdir -p "$C/archive"
rsync -a --exclude '*.log' --exclude 'ledger/' "$REPO/auspac/" "$C/auspac/"; cp -R "$REPO/data" "$C/data"
cp "$REPO/archive/au_pac.mod" "$C/archive/"; cp -R "$REPO/archive/aux" "$C/archive/aux"
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  mkdir -p "$C/research/$(dirname $RD)"; rsync -a --exclude '*.log' "$REPO/research/$RD" "$C/research/$(dirname $RD)/" 2>>"$LOG"
done
cd "$C"; git init -q . 2>/dev/null
python3 "$DB/apply_DB2_4_hook.py" --root "$C/auspac" >> "$LOG" 2>&1 || { echo "STOP: hook failed" >> "$LOG"; exit 1; }
echo "---- $(date '+%H:%M:%S') PILOT in the clone with AUSPAC_EC_PROFILE=1" >> "$LOG"
AUSPAC_EC_PROFILE=1 $M -batch "run('$C/auspac/run_pilot.m')" > "$DB/evidence/db2/clone_pilot_db24.log" 2>&1
grep -q "PILOT: ABORTED" "$DB/evidence/db2/clone_pilot_db24.log" && echo "PILOT: ABORTED (see clone_pilot_db24.log)" >> "$LOG"
grep -h "PILOT GATE" "$C/auspac/gates/pilot_gate_report.txt" 2>/dev/null | head -1 >> "$LOG"
echo "clone joint blob $(git hash-object auspac/model/consumption_joint.mod) (must equal the live blob)" >> "$LOG"
grep -h "db2_ec_profile" "$DB/evidence/db2/clone_pilot_db24.log" >> "$LOG"
for b in employment dwelling business_inv; do cp "$C/auspac/blocks/${b}_ec_profile.txt" "$DB/evidence/db2/ec_profile_$b.txt" 2>/dev/null && grep -h "95 %\|SSR minimum" "$DB/evidence/db2/ec_profile_$b.txt" >> "$LOG" || echo "$b: NO PROFILE" >> "$LOG"; done
echo "DB2.4 CLONE END $(date '+%H:%M:%S')" >> "$LOG"
