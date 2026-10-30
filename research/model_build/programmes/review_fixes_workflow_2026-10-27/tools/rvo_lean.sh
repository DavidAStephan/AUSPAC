#!/bin/zsh
# rvl2_lean.sh -- R378 v2 lean test (COVID-dummy set; the code is ALREADY applied by apply_RVL.py + apply_RVO.py) (the principal: "try fast gap, slow error" -- the hours host native set): apply -> pilot -> export -> host roots -> recal ->
# class table (R0/MCE/HY) -> scoreboard -> hours wobble Tier 0 on the rebuilt model. No landing battery; nothing committed.
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/review_fixes_workflow_2026-10-27; EV=$P/evidence/rvo; LOG=$EV/chain.log; : > $LOG
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; cd $REPO
say() { echo "$*" >> $LOG; }; stop() { say "RVO: STOP -- $1"; exit 1; }
say "RVO START $(date '+%H:%M:%S')"
grep -q "R381" auspac/blocks/prices.mod && grep -q "R380" auspac/blocks/consumption.m && grep -q "R383" auspac/blocks/consumption.mod || stop "R380/R381 not applied"
$M -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1; grep -h "PILOT GATE" auspac/gates/pilot_gate_report.txt | head -1 >> $LOG; grep -h "consumption R380\|prices R381\|employment ROW SP.C1 v2: HOURS" $EV/pilot.log | cut -c1-260 >> $LOG
grep -q "PILOT: ABORTED" $EV/pilot.log && stop "pilot aborted"
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop pilot
say "joint $(git hash-object auspac/model/consumption_joint.mod) | $(grep -n '^au_l_pac_L1 =' auspac/model/consumption_joint.mod)"
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/export.log 2>&1; python3 auspac/aux/model_facts.py --check | head -1 >> $LOG
python3 auspac/aux/check_host_roots.py > $EV/host_roots.txt 2>&1; grep -h -i "employment\|CHECK ROOTS" $EV/host_roots.txt | cut -c1-200 >> $LOG
zsh auspac/run_unconditional.sh 200 > $EV/recal.log 2>&1; python3 auspac/aux/check_rebase_calibration.py | tail -1 | cut -c1-160 >> $LOG
$M -batch "run('auspac/probes/run_class_table_probe.m')" > $EV/classtab.log 2>&1; grep -h "^CLASS TABLE PROBE" auspac/probes/class_table_report.txt | cut -c1-200 >> $LOG
python3 auspac/aux/check_three_regime.py > $EV/three_regime.txt 2>&1; grep -h "  D[0-9]'\?: \|INSIDE .*banded\|2x-EDGE\|NEW beyond\|NEW --" $EV/three_regime.txt | cut -c1-200 >> $LOG
zsh $P/tools/cons_screen.sh rvo "" >> $LOG 2>&1; python3 $P/tools/cons_ratio_screen.py $P/evidence/cons_screen/live/auspac_ddform_live.csv $P/evidence/cons_screen/rvn/auspac_ddform_rvn.csv $P/evidence/cons_screen/rvn2/auspac_ddform_rvn2.csv $P/evidence/cons_screen/rvo/auspac_ddform_rvo.csv > $EV/cons_ratio.txt 2>&1; grep -c consumption $EV/cons_ratio.txt >> $LOG
$M -batch "addpath('$P/tools'); mce_costpush_dwelling('$EV/mce_costpush_dwelling.txt')" > $EV/mce_dw.log 2>&1; grep -h "lobe\|C0" $EV/mce_costpush_dwelling.txt >> $LOG
say "RVO LEAN END $(date '+%H:%M:%S')"
