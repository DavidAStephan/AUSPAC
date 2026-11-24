#!/bin/zsh
# ibd_ws_test.sh -- ROW IBD (tools/a3/apply_IBD.py; ruling R465) tested in the dev workspace before it touches the live tree. Nothing in the live
# tree is written but evidence (evidence/a3/ibd/). (1) sync, apply in the workspace, checkcode prices.m; (2) the workspace pilot; (3) the joint diff
# (expected: four parameter lines) and the prices block report's (3b) lines. One MATLAB at a time; every leg judged by its token.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/ibd; mkdir -p $EV
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
J=$WS/auspac/model/consumption_joint.mod
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
python3 $P/tools/a3/apply_IBD.py --root $WS > $EV/apply.txt 2>&1 || { say "STOP: apply failed"; cat $EV/apply.txt; exit 1; }
$AUSPAC_MATLAB -batch "r = checkcode('$WS/auspac/blocks/prices.m'); m = {r.message}; e = m(contains(m, {'parse', 'Parse', 'invalid', 'Invalid', 'terminated', 'unbalanced', 'Unbalanced'})); fprintf('CHECKCODE: %d messages, %d parse-class\n', numel(m), numel(e)); for k = 1:numel(e), disp(e{k}); end" > $EV/checkcode.txt 2>&1
say "$(grep CHECKCODE $EV/checkcode.txt)"; grep -q "CHECKCODE: [0-9]* messages, 0 parse-class" $EV/checkcode.txt || { say "STOP: a parse-class message"; cat $EV/checkcode.txt; exit 1; }
caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1
say "pilot: $(grep -E 'PILOT GATE|PILOT: ABORTED' $EV/pilot.log | tail -2 | tr '\n' ' ' | cut -c1-200)"
grep -q "PILOT: ABORTED" $EV/pilot.log && { say "STOP: the pilot aborted"; grep -n "rror\|assert\|FIRED" $EV/pilot.log | tail -6 | cut -c1-300; exit 0; }
grep -h "pib\|(3b)" $WS/auspac/blocks/prices_block_report.txt | grep -i "ROW DF\|ROW IBD\|(3b)" | cut -c1-420
diff <(grep -v '^\s*//' $LIVE/auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $J) > $EV/joint_diff.txt
say "joint diff: $(grep -c '^[<>]' $EV/joint_diff.txt) changed lines; candidate joint $(git hash-object $J | cut -c1-12)"; grep '^[<>]' $EV/joint_diff.txt | cut -c1-200
say "IBD WS TEST END"
