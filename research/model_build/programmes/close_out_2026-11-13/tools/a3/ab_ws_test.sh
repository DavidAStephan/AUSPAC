#!/bin/zsh
# ab_ws_test.sh -- ROWS AB + AB2 (R470) tested in the dev workspace before they touch the live tree (tools/a3/apply_AB.py). Nothing in the live tree is
# written but evidence (evidence/a3/rv/ab_ws_*). (1) sync, apply, checkcode the two edited .m files; (2) the workspace pilot; (3) the joint diff
# against the live joint; (4) the R0 long-run rows on all eighteen arms (the D0 read RI.J's zero once failed) against RVL1's. One MATLAB at a time;
# every leg judged by its token.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/rv
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
J=$WS/auspac/model/consumption_joint.mod
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
python3 $P/tools/a3/apply_AB.py --root $WS > $EV/ab_ws_apply.txt 2>&1 || { say "STOP: apply failed"; cat $EV/ab_ws_apply.txt; exit 1; }
cat $EV/ab_ws_apply.txt
$AUSPAC_MATLAB -batch "for f = {'model/apply_review_rows', 'blocks/financial'}, r = checkcode(['$WS/auspac/' f{1} '.m']); m = {r.message}; e = m(contains(m, {'parse', 'Parse', 'invalid', 'Invalid', 'terminated', 'unbalanced', 'Unbalanced'})); fprintf('CHECKCODE %s: %d message(s), %d parse-class\n', f{1}, numel(m), numel(e)); for k = 1:numel(e), fprintf('   %s\n', e{k}); end, end" > $EV/ab_ws_checkcode.txt 2>&1
grep CHECKCODE $EV/ab_ws_checkcode.txt; [ "$(grep -c 'CHECKCODE .*, 0 parse-class' $EV/ab_ws_checkcode.txt)" = 2 ] || { say "STOP: a parse-class message"; cat $EV/ab_ws_checkcode.txt; exit 1; }
caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/ab_ws_pilot.log 2>&1
say "pilot: $(grep -E 'PILOT GATE|PILOT: ABORTED' $EV/ab_ws_pilot.log | tail -2 | tr '\n' ' ' | cut -c1-200)"
grep -q "PILOT: ABORTED" $EV/ab_ws_pilot.log && { say "STOP: the pilot aborted"; grep -n "rror\|assert\|FIRED" $EV/ab_ws_pilot.log | tail -6 | cut -c1-300; exit 0; }
grep -h "au_s_mom OLS\|ROW 3.7: au_s_nfa" $WS/auspac/blocks/financial_block_report.txt $EV/ab_ws_pilot.log 2>/dev/null | head -3 | cut -c1-250
diff <(grep -v '^\s*//' $LIVE/auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $J) > $EV/ab_ws_joint_diff.txt
say "joint diff: $(grep -c '^[<>]' $EV/ab_ws_joint_diff.txt) changed lines ($(grep '^>' $EV/ab_ws_joint_diff.txt | grep -vc 'h_pac') not expectation weights); candidate joint $(git hash-object $J | cut -c1-12)"
grep '^>' $EV/ab_ws_joint_diff.txt | grep -v 'h_pac' | cut -c1-170
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
MINI_REGIMES=R0 MINI_ARMS=$ARMS caffeinate -ims zsh auspac/run_mini.sh ABW1R0 > $EV/ab_ws_lr_mini.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/ab_ws_lr_R0_report.txt
say "R0 long-run rows, eighteen arms: $(grep -h 'LR NEUTRALITY PROBE' $EV/ab_ws_lr_R0_report.txt | tail -1 | cut -c1-170)"
python3 $P/tools/a3/lr_diff.py $EV/RVL1_lr_R0_report.txt $EV/ab_ws_lr_R0_report.txt | cut -c1-160
say "AB WS TEST END"
