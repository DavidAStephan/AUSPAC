#!/bin/zsh
# db1_4b_clone.sh -- ROW DB1.4 in a SCRATCH CLONE (workflow §0 0.10; run_origin.sh's clone pattern): clone, apply_DB1_4b.py on the clone,
# the pilot in the clone (re-mint + rebuild the joint), then the Tier-0 reads (db1_4_t0.m) against the record. Nothing in the main tree
# is written. Judge by the pilot gate line and the T0 'DB1.4 T0: DONE' token.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad/db1_4b_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$DB/evidence/db1/clone_chain_b.log; : > "$LOG"
echo "DB1.4b CLONE START $(date '+%H:%M:%S') | clone $C" >> "$LOG"
rm -rf "$SCR"; mkdir -p "$C/archive"
rsync -a --exclude '*.log' --exclude 'ledger/' "$REPO/auspac/" "$C/auspac/"; cp -R "$REPO/data" "$C/data"
cp "$REPO/archive/au_pac.mod" "$C/archive/"; cp -R "$REPO/archive/aux" "$C/archive/aux"
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  mkdir -p "$C/research/$(dirname $RD)"; rsync -a --exclude '*.log' "$REPO/research/$RD" "$C/research/$(dirname $RD)/" 2>>"$LOG" || echo "rsync $RD: $?" >> "$LOG"
done
cd "$C"; git init -q . 2>/dev/null; echo "clone ready $(date '+%H:%M:%S')" >> "$LOG"
python3 "$DB/apply_DB1_4b.py" --root "$C/auspac" >> "$LOG" 2>&1
grep -c "ROW DB1.4" auspac/blocks/consumption.mod auspac/blocks/employment.mod auspac/blocks/business_inv.mod auspac/blocks/prices.mod >> "$LOG"; grep -c "HOLD_N" auspac/blocks/employment.m >> "$LOG"
echo "---- $(date '+%H:%M:%S') PILOT in the clone" >> "$LOG"
$M -batch "run('$C/auspac/run_pilot.m')" > "$DB/evidence/db1/clone_pilot_b.log" 2>&1
grep -h "PILOT GATE\|PILOT: ABORTED\|WALL 5\|mint" "$C/auspac/gates/pilot_gate_report.txt" 2>/dev/null | head -5 >> "$LOG"
echo "clone joint blob: $(git hash-object auspac/model/consumption_joint.mod)" >> "$LOG"
echo "---- $(date '+%H:%M:%S') T0 reads" >> "$LOG"
$M -batch "addpath('$DB/tools'); db1_4_t0('$REPO/auspac', '$C/auspac', '$DB/evidence/db1/t0_db1_4b.txt')" > "$DB/evidence/db1/clone_t0_b.log" 2>&1
tail -3 "$DB/evidence/db1/t0_db1_4b.txt" >> "$LOG" 2>&1
grep -h "au_n_pac_L1\|au_n_dy" "$C/auspac/blocks/employment_block_report.txt" | grep "HELD\|ESTIMATED\|IMPOSED" | head -3 >> "$LOG"
echo "---- $(date '+%H:%M:%S') recalibration in the clone + T0 re-read" >> "$LOG"
( cd "$C" && zsh auspac/run_unconditional.sh 200 > "$DB/evidence/db1/clone_recal_b.log" 2>&1 ); grep -h "REBASE_YUP" "$DB/evidence/db1/clone_recal_b.log" | tail -1 >> "$LOG"
$M -batch "addpath('$DB/tools'); db1_4_t0('$REPO/auspac', '$C/auspac', '$DB/evidence/db1/t0_db1_4b_postrecal.txt')" > "$DB/evidence/db1/clone_t0_b_post.log" 2>&1; grep "C-Q1" "$DB/evidence/db1/t0_db1_4b_postrecal.txt" >> "$LOG"
for spec in "eps_i:" "eps_g:0.04373137" "eps_s:-9.5313587" "eps_pQ_nm:0.01"; do cert=${spec%%:*}; sc=${spec#*:}; echo "---- $(date '+%H:%M:%S') remedy control dump $cert" >> "$LOG"
  ( cd "$C/auspac/model" && IRP_ARM="class:$cert" IRP_SCALE="$sc" IRP_TAG="db1_4bclone_$cert" $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; addpath('$C/auspac/model'); addpath('$DB/tools'); ir_probe" >> "$LOG" 2>&1 ); done
python3 "$DB/tools/db1_host_decomposition.py" --prefix db1_4bclone_ --arms eps_i,eps_g,eps_s,eps_pQ_nm --hosts consumption,binv,employment,prices --out S_table_clone_b.md >> "$LOG" 2>&1
echo "---- $(date '+%H:%M:%S') mini in the clone" >> "$LOG"
( cd "$C" && zsh auspac/run_mini.sh DB1_4b > "$DB/evidence/db1/clone_mini_b.log" 2>&1 ); grep -h "LR NEUTRALITY\|NOT SCOREABLE\|KILL\|FAIL" "$DB/evidence/db1/clone_mini_b.log" | tail -4 >> "$LOG"
echo "DB1.4b CLONE END $(date '+%H:%M:%S')" >> "$LOG"
