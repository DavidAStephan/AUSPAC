#!/bin/zsh
# db5_3_clone.sh -- ROW DB5.3 (R202) Tier 0 in a SCRATCH CLONE (db5_6_clone.sh's pattern; PREREG_DB5_3.md §1): clone (+ data/, the
# comparator folder ir_probe's comp route reads), apply_DB5_3.py on the clone, the pilot, the T0 read (C-Q1 construction stop, the class
# arms), the fuel arm in R0/HY/MCE on the clone AND the live record (the control), the purpose statistic. Nothing in the main tree is written
# except the evidence folder and the live tree's own Dynare compile artefacts. Judge by the tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad/db5_3_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
EV=$DB/evidence/db5; LOG=$EV/clone_chain_db53.log; [ -f "$LOG" ] && mv "$LOG" "$EV/clone_chain_db53_attempt$(date +%H%M).log"; : > "$LOG"
echo "DB5.3 CLONE START $(date '+%H:%M:%S') | clone $C | live record blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod)" >> "$LOG"
rm -rf "$SCR"; mkdir -p "$C/archive"
rsync -a --exclude '*.log' --exclude 'ledger/' "$REPO/auspac/" "$C/auspac/"; cp -R "$REPO/data" "$C/data"
cp "$REPO/archive/au_pac.mod" "$C/archive/"; cp -R "$REPO/archive/aux" "$C/archive/aux"
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  mkdir -p "$C/research/$(dirname $RD)"; rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' "$REPO/research/$RD" "$C/research/$(dirname $RD)/" 2>>"$LOG" || echo "rsync $RD: $?" >> "$LOG"
done
cd "$C"; git init -q . 2>/dev/null; echo "clone ready $(date '+%H:%M:%S')" >> "$LOG"
python3 "$DB/apply_DB5_3.py" --root "$C/auspac" >> "$LOG" 2>&1 || { echo "DB5.3 CLONE: STOP -- apply failed" >> "$LOG"; exit 1; }
echo "---- $(date '+%H:%M:%S') PILOT in the clone" >> "$LOG"
$M -batch "run('$C/auspac/run_pilot.m')" > "$EV/clone_pilot_db53.log" 2>&1
grep -q "PILOT: ABORTED" "$EV/clone_pilot_db53.log" && echo "PILOT: ABORTED (see clone_pilot_db53.log)" >> "$LOG"
grep -h "PILOT GATE" "$C/auspac/gates/pilot_gate_report.txt" 2>/dev/null | head -2 >> "$LOG"
grep -h "apply_import_income_gap" "$EV/clone_pilot_db53.log" | head -2 | cut -c1-200 >> "$LOG"
echo "clone joint blob: $(git hash-object auspac/model/consumption_joint.mod) | X_AU_RPREF lines: $(grep -c X_AU_RPREF auspac/model/consumption_joint.mod)" >> "$LOG"
echo "---- $(date '+%H:%M:%S') T0 read (C-Q1 construction stop, class arms; before recalibration)" >> "$LOG"
$M -batch "addpath('$DB/tools'); db5_3_t0('$REPO/auspac', '$C/auspac', '$EV/t0_db5_3.txt', 'clone before recalibration, vs the live record')" > "$EV/clone_t0_db53.log" 2>&1
grep -h "C-Q1\|baseline call\|EXPORT CONTROL\|T0: DONE" "$EV/t0_db5_3.txt" >> "$LOG" 2>&1 || echo "T0 report missing (see clone_t0_db53.log)" >> "$LOG"
if ! grep -q "C-Q1 verdict: PASS" "$EV/t0_db5_3.txt" 2>/dev/null; then echo "DB5.3 CLONE: STOP at C-Q1 (or the T0 read did not finish) $(date '+%H:%M:%S')" >> "$LOG"; exit 0; fi
for tree in clone live; do
  if [ $tree = clone ]; then MD=$C/auspac/model; else MD=$REPO/auspac/model; fi
  echo "---- $(date '+%H:%M:%S') fuel arm oil_10pct_8q_ruleoff, R0/HY/MCE, $tree" >> "$LOG"
  ( cd "$MD" && IRP_ARM="comp:oil_10pct_8q_ruleoff" IRP_REGIMES="R0,HY,MCE" IRP_TAG="db53${tree}_fuel" $M -batch "addpath('$DYN'); dynare_config; addpath('$MD'); addpath('$DB/tools'); ir_probe" > "$EV/fuel_${tree}_db53.log" 2>&1 )
  tail -1 "$DB/evidence/probe/db53${tree}_fuel/STAMP.txt" >> "$LOG" 2>&1
done
python3 "$DB/tools/db5_3_fuel.py" db53clone_fuel db53live_fuel > "$EV/purpose_db53.txt" 2>&1; cat "$EV/purpose_db53.txt" >> "$LOG"
echo "DB5.3 CLONE END $(date '+%H:%M:%S')" >> "$LOG"
