#!/bin/zsh
# oi_landing_chain.sh <TAG> -- batch OI (rows RY, DW, IHR; specs/ROW_OI.md), 2026-11-16 night (the principal: "push through any remaining open rows ...").
# The rows are ALREADY applied to the live tree (apply_RY.py, apply_DW.py, apply_IHR.py --root <live>). This chain: the pilot on the live tree (its
# gate judged; the joint compared with the tested workspace joint), the model-object export, then tools/tr_full_chain.sh: the launch recalibration,
# Check RC, the FULL landing battery with the pilot reused (R417), and the STALE count. The landing tail is NOT run here: the disclosure line is
# written from the battery's class table first. One MATLAB at a time; every leg is judged by its own token, never the exit code.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13; E=$P/evidence; TAG=$1
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f MATLAB_R2026a > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
[ -e auspac/ledger/$TAG.done ] && { echo "STOP: battery tag $TAG is used"; exit 1; }
echo "CHAIN START $(date '+%m-%d %H:%M:%S')"
caffeinate -dims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $E/${TAG}_pilot0.log 2>&1
if grep -q "PILOT: ABORTED" $E/${TAG}_pilot0.log || ! grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt; then echo "STOP: the live pilot did not pass"; grep -n "ABORTED\|rror" $E/${TAG}_pilot0.log | tail -5 | cut -c1-300; exit 0; fi
JL=$(git hash-object auspac/model/consumption_joint.mod); JW=$(git hash-object $HOME/AUSPAC_devws/auspac/model/consumption_joint.mod)
echo "[$(date '+%H:%M:%S')] live pilot PASS | joint $JL | workspace joint $JW | $([ $JL = $JW ] && echo IDENTICAL || echo DIFFERENT)"
caffeinate -dims $AUSPAC_MATLAB -batch "addpath('auspac/aux'); export_auspac_model_object" > $E/${TAG}_export0.log 2>&1
echo "[$(date '+%H:%M:%S')] $(python3 auspac/aux/model_facts.py --check 2>&1 | tail -1 | cut -c1-200)"
zsh $P/tools/tr_full_chain.sh $TAG $E/${TAG}_pilot0.log
echo "CHAIN END $(date '+%m-%d %H:%M:%S')"
