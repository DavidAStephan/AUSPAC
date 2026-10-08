#!/bin/zsh
# db1_4_clone_post.sh -- ROW DB1.4, clone-only measurements AFTER the C-Q1 STOP fired (evidence for the ruling; nothing on the live tree):
#   1. recalibrate in the clone (run_unconditional.sh 200) and re-read C-Q1 (R147's other reading);
#   2. ir_probe dumps of the four named arms on the clone's model; 3. the DB1.1 decomposition on them (the remedy's own control).
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/5c9188da-9f5f-4e08-922c-da102069888c/scratchpad/db1_4_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$DB/evidence/db1/clone_post.log; : > "$LOG"
echo "DB1.4 CLONE POST START $(date '+%H:%M:%S')" >> "$LOG"
( cd "$C" && zsh auspac/run_unconditional.sh 200 > "$DB/evidence/db1/clone_recal.log" 2>&1 ); grep -h "REBASE_YUP\|REBASE_NADD\|CHECK RC\|UNCONDITIONAL" "$DB/evidence/db1/clone_recal.log" | tail -4 >> "$LOG"
echo "---- $(date '+%H:%M:%S') T0 re-read after recalibration" >> "$LOG"
$M -batch "addpath('$DB/tools'); db1_4_t0('$REPO/auspac', '$C/auspac', '$DB/evidence/db1/t0_db1_4_postrecal.txt')" > "$DB/evidence/db1/clone_t0_post.log" 2>&1
grep "C-Q1" "$DB/evidence/db1/t0_db1_4_postrecal.txt" >> "$LOG" 2>&1
for spec in "eps_i:" "eps_g:0.04373137" "eps_s:-9.5313587" "eps_pQ_nm:0.01"; do
  cert=${spec%%:*}; sc=${spec#*:}; echo "---- $(date '+%H:%M:%S') clone DUMP $cert" >> "$LOG"
  ( cd "$C/auspac/model" && IRP_ARM="class:$cert" IRP_SCALE="$sc" IRP_TAG="db1_4clone_$cert" $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; addpath('$C/auspac/model'); addpath('$DB/tools'); ir_probe" >> "$LOG" 2>&1 )
done
python3 "$DB/tools/db1_host_decomposition.py" --prefix db1_4clone_ --arms eps_i,eps_g,eps_s,eps_pQ_nm --hosts consumption,binv,employment,prices --out S_table_clone.md >> "$LOG" 2>&1
echo "DB1.4 CLONE POST END $(date '+%H:%M:%S')" >> "$LOG"
