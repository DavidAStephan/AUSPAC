#!/bin/zsh
# rvj_lean.sh -- R376 lean landing (the principal: the rule's smoothing 0.85): apply -> pilot -> export -> recal -> class table (R0/MCE/HY)
# -> scoreboard -> R0 consumption Tier 0. No landing battery (the principal's standing instruction for this session's rows).
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/review_fixes_workflow_2026-10-27; EV=$P/evidence/rvj; LOG=$EV/chain.log; : > $LOG
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; cd $REPO
say() { echo "$*" >> $LOG; }; stop() { say "RVJ: STOP -- $1"; exit 1; }
python3 $P/apply_RVJ.py --root $REPO/auspac >> $LOG 2>&1 || stop apply
$M -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1; grep -h "PILOT GATE" auspac/gates/pilot_gate_report.txt | head -1 >> $LOG; grep -h "policy R376" $EV/pilot.log >> $LOG
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop pilot
say "joint $(git hash-object auspac/model/consumption_joint.mod)"
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/export.log 2>&1; python3 auspac/aux/model_facts.py --check | head -1 >> $LOG
for v in au_taylor_rho au_taylor_pi_r au_taylor_u_r; do python3 auspac/aux/model_facts.py $v | sed -n 2p | sed "s/^/$v /" >> $LOG; done
zsh auspac/run_unconditional.sh 200 > $EV/recal.log 2>&1; python3 auspac/aux/check_rebase_calibration.py | tail -1 | cut -c1-160 >> $LOG
$M -batch "run('auspac/probes/run_class_table_probe.m')" > $EV/classtab.log 2>&1; grep -h "^CLASS TABLE PROBE" auspac/probes/class_table_report.txt | cut -c1-200 >> $LOG
python3 auspac/aux/check_three_regime.py > $EV/three_regime.txt 2>&1; grep -h "  D[0-9]'\?: \|INSIDE .*banded\|2x-EDGE\|NEW beyond\|NEW --" $EV/three_regime.txt | cut -c1-200 >> $LOG
$M -batch "addpath('$P/tools'); cons_mon_tier0('$EV/cons_after.txt')" > $EV/cons_after.log 2>&1; grep -h "C0\|^consumption %\|^policy rate" $EV/cons_after.txt | cut -c1-200 >> $LOG
say "RVJ LEAN END $(date '+%H:%M:%S')"
