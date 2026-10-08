#!/bin/zsh
# db5_6_clone.sh -- ROW DB5.6 (R198a) in a SCRATCH CLONE (the db1_4b_clone.sh pattern): clone (+ data/), apply_DB5_6.py on the clone, the pilot
# (rebuilds the joint through build_joint -> apply_live_n_target 'ygap_rwT'), Tier-0 C-Q1 vs the live record, recalibration + re-read, the
# four R0 dumps and the R198a lobe statistic, the STOP-B control (the record form rebuilt on the clone must equal the live joint), the mini
# (its MCE/HY legs exercise build_joint_mce's T-base path). Nothing in the main tree is written. Judge by the pilot gate line and the tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad/db5_6_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
LOG=$DB/evidence/db5/clone_chain_db56.log; [ -f "$LOG" ] && mv "$LOG" "$DB/evidence/db5/clone_chain_db56_attempt$(date +%H%M).log"; : > "$LOG"
echo "DB5.6 CLONE START $(date '+%H:%M:%S') | clone $C | live record blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod)" >> "$LOG"
rm -rf "$SCR"; mkdir -p "$C/archive"
rsync -a --exclude '*.log' --exclude 'ledger/' "$REPO/auspac/" "$C/auspac/"; cp -R "$REPO/data" "$C/data"
cp "$REPO/archive/au_pac.mod" "$C/archive/"; cp -R "$REPO/archive/aux" "$C/archive/aux"
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  mkdir -p "$C/research/$(dirname $RD)"; rsync -a --exclude '*.log' "$REPO/research/$RD" "$C/research/$(dirname $RD)/" 2>>"$LOG" || echo "rsync $RD: $?" >> "$LOG"
done
cd "$C"; git init -q . 2>/dev/null; echo "clone ready $(date '+%H:%M:%S')" >> "$LOG"
python3 "$DB/apply_DB5_6.py" --root "$C/auspac" >> "$LOG" 2>&1 || { echo "DB5.6 CLONE: STOP -- apply failed" >> "$LOG"; exit 1; }
grep -c "ROW DB5.6" auspac/model/apply_live_n_target.m auspac/model/build_joint.m auspac/model/build_joint_pf.m auspac/model/build_joint_mce.m auspac/model/pf_solve_auspac.m auspac/parity/auspac_baseline.m >> "$LOG"
echo "---- $(date '+%H:%M:%S') PILOT in the clone" >> "$LOG"
$M -batch "run('$C/auspac/run_pilot.m')" > "$DB/evidence/db5/clone_pilot_db56.log" 2>&1
grep -q "PILOT: ABORTED" "$DB/evidence/db5/clone_pilot_db56.log" && echo "PILOT: ABORTED (see clone_pilot_db56.log)" >> "$LOG"
grep -h "PILOT GATE" "$C/auspac/gates/pilot_gate_report.txt" 2>/dev/null | head -2 >> "$LOG"
echo "clone joint blob: $(git hash-object auspac/model/consumption_joint.mod)" >> "$LOG"
grep -n "AU_N_TARGET *=\|^\s*AU_N_HAT *=" "$C/auspac/model/consumption_joint.mod" | cut -c1-220 >> "$LOG"
grep -c "au_n_rw" "$C/auspac/model/consumption_joint.mod" >> "$LOG"
echo "---- $(date '+%H:%M:%S') T0 read (C-Q1, before recalibration)" >> "$LOG"
$M -batch "addpath('$DB/tools'); db1_4_t0('$REPO/auspac', '$C/auspac', '$DB/evidence/db5/t0_db5_6.txt', 'clone before recalibration, vs the live record 8234b53d')" > "$DB/evidence/db5/clone_t0_db56.log" 2>&1
grep "C-Q1:" "$DB/evidence/db5/t0_db5_6.txt" >> "$LOG" 2>&1
echo "---- $(date '+%H:%M:%S') recalibration in the clone + T0 re-read" >> "$LOG"
( cd "$C" && zsh auspac/run_unconditional.sh 200 > "$DB/evidence/db5/clone_recal_db56.log" 2>&1 ); grep -h "REBASE_YUP" "$DB/evidence/db5/clone_recal_db56.log" | tail -1 >> "$LOG"; grep -h "D_n" "$DB/evidence/db5/clone_recal_db56.log" | sort -u >> "$LOG"
$M -batch "addpath('$DB/tools'); db1_4_t0('$REPO/auspac', '$C/auspac', '$DB/evidence/db5/t0_db5_6_postrecal.txt', 'clone after recalibration, vs the live record 8234b53d')" > "$DB/evidence/db5/clone_t0_db56_post.log" 2>&1
grep "C-Q1:" "$DB/evidence/db5/t0_db5_6_postrecal.txt" >> "$LOG" 2>&1; grep -A5 "first 12 quarters" "$DB/evidence/db5/t0_db5_6_postrecal.txt" >> "$LOG"
for spec in "eps_s:-9.5313587" "eps_pQ_nm:0.01" "eps_g:0.04373137" "eps_i:"; do cert=${spec%%:*}; sc=${spec#*:}; echo "---- $(date '+%H:%M:%S') dump $cert" >> "$LOG"
  ( cd "$C/auspac/model" && IRP_ARM="class:$cert" IRP_SCALE="$sc" IRP_TAG="db56clone_$cert" $M -batch "addpath('$DYN'); dynare_config; addpath('$C/auspac/model'); addpath('$DB/tools'); ir_probe" > "$DB/evidence/db5/clone_probe_db56_$cert.log" 2>&1; grep -h "ir_probe ->\|Error\|D_n\|state shifted" "$DB/evidence/db5/clone_probe_db56_$cert.log" >> "$LOG" ); done
python3 "$DB/tools/db5_6_lobes.py" db56clone_eps_s db56clone_eps_pQ_nm db56clone_eps_g db56clone_eps_i db1_4blive_eps_s > "$DB/evidence/db5/lobes_clone_db56.txt" 2>&1
grep -h "ratio\|\[eps" "$DB/evidence/db5/lobes_clone_db56.txt" >> "$LOG"
echo "---- $(date '+%H:%M:%S') STOP-B control: the record form (AUSPAC_NLEG=ygap_rw) rebuilt on the clone must equal the live joint" >> "$LOG"
( cd "$C/auspac/model" && AUSPAC_NLEG=ygap_rw $M -batch "addpath('$DYN'); dynare_config; addpath('$C/auspac/model'); build_joint" > "$DB/evidence/db5/clone_control_build_db56.log" 2>&1 )
echo "control joint blob (ygap_rw on the clone): $(git hash-object auspac/model/consumption_joint.mod)  live record: $(cd $REPO && git hash-object auspac/model/consumption_joint.mod)" >> "$LOG"
( cd "$C/auspac/model" && $M -batch "addpath('$DYN'); dynare_config; addpath('$C/auspac/model'); build_joint" > "$DB/evidence/db5/clone_rebuild_db56.log" 2>&1 )
echo "T joint rebuilt: $(git hash-object auspac/model/consumption_joint.mod)" >> "$LOG"
echo "---- $(date '+%H:%M:%S') mini in the clone (MCE/HY builds exercise the T base)" >> "$LOG"
( cd "$C" && zsh auspac/run_mini.sh DB5_6 > "$DB/evidence/db5/clone_mini_db56.log" 2>&1 ); grep -h "LR NEUTRALITY\|NOT SCOREABLE\|KILL\|ABSENT\|Error" "$DB/evidence/db5/clone_mini_db56.log" | tail -4 >> "$LOG"; grep -h "FAIL" "$DB/evidence/db5/clone_mini_db56.log" | grep "^   " >> "$LOG"
grep -h "ROW DB5.6\|X_AU_RWREF0" "$C/auspac/model/consumption_joint_mce.mod" | head -3 | cut -c1-200 >> "$LOG"
echo "DB5.6 CLONE END $(date '+%H:%M:%S')" >> "$LOG"
