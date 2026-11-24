#!/bin/zsh
# rv_ws_test.sh -- BATCH RV (the review after batch TR2: rows RK, WK, PHT, NR; tools/a3/apply_RK.py, apply_WK.py, apply_PHT.py, apply_NR.py) tested in the dev workspace before it touches the live tree.
# Nothing in the live tree is written but evidence (evidence/a3/rv/). (1) sync, apply both in the workspace, checkcode the three block files; (2) the
# workspace pilot; (3) the block reports' new lines and the joint diff (expected: parameter lines only); the candidate joint is kept OUTSIDE the
# repository for the Tier D patch (tr2_dev_patch.py). One MATLAB at a time; every leg judged by its token.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/rv; mkdir -p $EV
CAND=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/6dbfea0c-982e-4158-bed0-6b56dea61167/scratchpad/rv_candidate_joint.mod
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
J=$WS/auspac/model/consumption_joint.mod
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
( python3 $P/tools/a3/apply_RK.py --root $WS && python3 $P/tools/a3/apply_WK.py --root $WS && python3 $P/tools/a3/apply_PHT.py --root $WS && python3 $P/tools/a3/apply_NR.py --root $WS ) > $EV/apply.txt 2>&1 || { say "STOP: apply failed"; cat $EV/apply.txt; exit 1; }
cat $EV/apply.txt
$AUSPAC_MATLAB -batch "for f = {'blocks/wages', 'blocks/dwelling', 'parity/auspac_baseline'}, r = checkcode(['$WS/auspac/' f{1} '.m']); m = {r.message}; e = m(contains(m, {'parse', 'Parse', 'invalid', 'Invalid', 'terminated', 'unbalanced', 'Unbalanced'})); fprintf('CHECKCODE %s: %d messages, %d parse-class\n', f{1}, numel(m), numel(e)); end" > $EV/checkcode.txt 2>&1
grep CHECKCODE $EV/checkcode.txt; [ "$(grep -c 'CHECKCODE .*, 0 parse-class' $EV/checkcode.txt)" = 3 ] || { say "STOP: a parse-class message"; cat $EV/checkcode.txt; exit 1; }
caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1
say "pilot: $(grep -E 'PILOT GATE|PILOT: ABORTED' $EV/pilot.log | tail -2 | tr '\n' ' ' | cut -c1-200)"
grep -q "PILOT: ABORTED" $EV/pilot.log && { say "STOP: the pilot aborted"; grep -n "rror\|assert\|FIRED" $EV/pilot.log | tail -6 | cut -c1-300; exit 0; }
grep -h "ROW WK\|au_w_kappa" $WS/auspac/blocks/wages_block_report.txt | cut -c1-330
grep -h -A6 "REVIEW ROW 4.3 (register" $WS/auspac/blocks/dwelling_block_report.txt | cut -c1-260
grep -h "law roots" $WS/auspac/blocks/dwelling_block_report.txt | cut -c1-200
diff <(grep -v '^\s*//' $LIVE/auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $J) > $EV/joint_diff.txt
say "joint diff: $(grep -c '^[<>]' $EV/joint_diff.txt) changed lines ($(grep '^>' $EV/joint_diff.txt | grep -vc 'h_pac') not expectation weights); candidate joint $(git hash-object $J | cut -c1-12)"
grep '^>' $EV/joint_diff.txt | grep -v 'h_pac' | cut -c1-160
cp $J $CAND; say "candidate joint kept at $CAND"
say "RV WS TEST END"
