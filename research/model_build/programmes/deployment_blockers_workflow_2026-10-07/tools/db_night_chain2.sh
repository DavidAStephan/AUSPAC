#!/bin/zsh
# db_night_chain2.sh -- the night's second MATLAB queue, after db_night_chain.sh's regeneration: (a) DB4.6 scale ladder R0; (b) DB5.1 knock-out
# dumps on eps_s; (c) DB5.4 eps_wdr dump; (d) DB3.5 refusal demonstration; (e) DB4.7 T=300 re-solves (MCE, HY); (f) DB7.1 control battery
# DB7L1 (the purge must change no report); (g) the six landing examples once more (DISCLOSURES lines 6 and 33 changed during the regeneration).
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; DB=$REPO/research/model_build/programmes/deployment_blockers_workflow_2026-10-07
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; LOG=$DB/evidence/db4/night_chain2.log; : > "$LOG"
until grep -q "NIGHT CHAIN END" $DB/evidence/db4/night_chain.log 2>/dev/null; do sleep 30; done
until ! pgrep -x MATLAB_maca64 > /dev/null; do sleep 20; done
echo "NIGHT CHAIN 2 START $(date '+%H:%M:%S')" >> "$LOG"
echo "---- $(date '+%H:%M:%S') (a) scale ladder R0" >> "$LOG"
( cd $REPO/auspac/model && $M -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$REPO/auspac'); addpath('$REPO/auspac/probes'); addpath('$REPO/auspac/parity'); scale_ladder_r0" > $DB/evidence/db4/scale_ladder.log 2>&1 )
tail -2 $REPO/auspac/probes/scale_ladder_report.txt >> "$LOG"
for ko in "rw:au_n_rw=0" "dy:au_n_dy=0" "l1native:au_n_pac_L1=0.2003813331"; do
  tag=${ko%%:*}; set_=${ko#*:}; echo "---- $(date '+%H:%M:%S') (b) DB5.1 knock-out $tag ($set_)" >> "$LOG"
  ( cd $REPO/auspac/model && IRP_ARM="class:eps_s" IRP_SCALE="-9.5313587" IRP_SET="$set_" IRP_TAG="db51_ko_$tag" $M -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$REPO/auspac/model'); addpath('$DB/tools'); ir_probe" >> "$LOG" 2>&1 )
  python3 $DB/tools/db5_1_ugap.py db51_ko_$tag > /dev/null 2>&1 && echo "   ugap table written for $tag" >> "$LOG"
done
echo "---- $(date '+%H:%M:%S') (c) DB5.4 eps_wdr dump" >> "$LOG"
( cd $REPO/auspac/model && IRP_ARM="class:eps_wdr" IRP_SCALE="0.01" IRP_TAG="db1_eps_wdr" $M -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$REPO/auspac/model'); addpath('$DB/tools'); ir_probe" >> "$LOG" 2>&1 )
python3 $DB/tools/db1_host_decomposition.py --arms eps_wdr --hosts binv --out S_table_wdr.md >> "$LOG" 2>&1
echo "---- $(date '+%H:%M:%S') (d) DB3.5 refusal demonstration" >> "$LOG"
( cd $REPO && zsh auspac/scenario/run_scenario.sh auspac/scenario/specs/REFUSE_rule_change.json >> "$LOG" 2>&1; grep -h "C-RULE" ${TMPDIR:-/tmp}/run_scenario_REFUSE_rule_change.log | head -2 >> "$LOG" )
for s in EXAMPLE_policy_rate_MCE EXAMPLE_policy_rate_HY; do
  echo "---- $(date '+%H:%M:%S') (e) DB4.7 $s at T=300" >> "$LOG"
  ( cd $REPO && AUSPAC_FWD_T=300 zsh auspac/scenario/run_scenario.sh auspac/scenario/specs/$s.json >> "$LOG" 2>&1 )
done
echo "---- $(date '+%H:%M:%S') (f) DB7.1 control battery DB7L1" >> "$LOG"
( cd $REPO && zsh auspac/run_step_fast.sh DB7L1 > $REPO/auspac/DB7L1_runner.log 2>&1 ); grep -h "SCOREBOARD:\|BATTERY KEY" $REPO/auspac/ledger/DB7L1.done | head -2 >> "$LOG"
echo "---- $(date '+%H:%M:%S') (g) the six landing examples" >> "$LOG"
for s in $REPO/auspac/scenario/specs/EXAMPLE_*.json; do ( cd $REPO && zsh auspac/scenario/run_scenario.sh $s >> "$LOG" 2>&1 ); done
echo "NIGHT CHAIN 2 END $(date '+%H:%M:%S')" >> "$LOG"
