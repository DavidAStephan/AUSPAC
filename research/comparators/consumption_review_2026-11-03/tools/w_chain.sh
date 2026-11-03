#!/bin/zsh
# w_chain.sh -- row CW trial on the CT clone: wealth leg unsmoothed, housing composite, weight 0.102 at the block level; ROW SCREEN, R0 arms, three-regime class table, scoreboard. Touches nothing live.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; G=$REPO/research/comparators/consumption_review_2026-11-03; HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; DY=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad; C=$SCR/cte/AUSPAC; EV=$G/evidence/cw; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
ARMS=mon_100bp,fisc_1pct_rho09_ruleoff_neerw,costpush_1pct_ruleoff_neerw,prod_1pct_phased_ruleoff_neerw
say "CW CHAIN START $(date '+%m-%d %H:%M:%S')"
cp $REPO/auspac/probes/class_table_report.txt $EV/record_class_table.txt; cp $REPO/auspac/parity/sdn_share_path.txt $EV/record_sdn.txt
( cd $C && SCREEN_RECORD_CT=$EV/record_class_table.txt zsh auspac/run_screen.sh CWT > $EV/screen.log 2>&1 )
cat $EV/screen.log >> $LOG; cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/ 2>/dev/null
grep -qE "ROW SCREEN CWT: (PASS|STOP at S6)" $EV/screen.log || { say "CW CHAIN: STOP, the screen did not reach S6; no arms or scoreboard"; exit 1; }
if true; then
mkdir -p $SCR/ctrial/CW/dump
COMPARM_ONLY=$ARMS COMPARM_REGIMES=R0 COMPARM_OUTDIR=$SCR/ctrial/CW COMPARM_SUFFIX=CW COMPARM_DUMP=$SCR/ctrial/CW/dump COMPARM_SET="" $M -batch "addpath('$DY'); addpath('$HERE'); cd('$C/auspac/model'); comparator_arms_probe" > $EV/arms.log 2>&1
say "[$(date '+%H:%M:%S')] arms: $(tail -1 $SCR/ctrial/CW/comparator_arms_report_CW.txt | cut -c1-80)"
  ( cd $C && $M -batch "run('auspac/probes/run_class_table_probe.m')" > $EV/class_table.log 2>&1 ); cp $C/auspac/probes/class_table_report.txt $EV/cw_class_table.txt
  ( cd $C && python3 auspac/aux/check_three_regime.py > $EV/three_regime.txt 2>&1 ); grep -E "^ *D[0-9]'?:|SCOREBOARD:|pfgates" $EV/three_regime.txt | cut -c1-200 >> $LOG
fi
cp $C/auspac/model/consumption_joint.mod $EV/cw_joint.mod
say "CW CHAIN: DONE $(date '+%H:%M:%S')"
