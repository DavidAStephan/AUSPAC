#!/bin/zsh
# db1_4b_post.sh -- after battery DB1L1: (1) the DB1.1 decomposition on the LANDED model (clause 4 control: S <= 0 on the three named
# cells, binv REPORTED); (2) the sector probe (Check SEC NOT MEASURED after a model change).
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
M=/Applications/MATLAB_R2026a.app/bin/matlab; LOG=$DB/evidence/db1/post_chain_b.log; : > "$LOG"
echo "DB1.4b POST START $(date '+%H:%M:%S') | live blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod)" >> "$LOG"
for spec in "eps_i:" "eps_g:0.04373137" "eps_s:-9.5313587" "eps_pQ_nm:0.01"; do cert=${spec%%:*}; sc=${spec#*:}; echo "---- $(date '+%H:%M:%S') dump $cert" >> "$LOG"
  ( cd "$REPO/auspac/model" && IRP_ARM="class:$cert" IRP_SCALE="$sc" IRP_TAG="db1_4blive_$cert" $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; addpath('$REPO/auspac/model'); addpath('$DB/tools'); ir_probe" 2>&1 | grep "ir_probe ->\|Error" >> "$LOG" ); done
python3 "$DB/tools/db1_host_decomposition.py" --prefix db1_4blive_ --arms eps_i,eps_g,eps_s,eps_pQ_nm --hosts consumption,binv,employment,prices --out S_table_live.md >> "$LOG" 2>&1
echo "---- $(date '+%H:%M:%S') sector probe" >> "$LOG"
( cd "$REPO" && zsh auspac/run_sector_probe.sh > "$DB/evidence/db1/live_sector_probe.log" 2>&1 ); tail -2 "$DB/evidence/db1/live_sector_probe.log" >> "$LOG"
python3 "$REPO/auspac/aux/check_sector_layer.py" 2>&1 | tail -1 >> "$LOG"
echo "DB1.4b POST END $(date '+%H:%M:%S')" >> "$LOG"
