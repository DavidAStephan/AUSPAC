#!/bin/zsh
# em_ws_test.sh -- ROW EM (R471) tested in the dev workspace before it touches the live tree (tools/apply_EM.py). Nothing in the live tree is written but
# evidence (../evidence/em_ws_*). (1) sync, apply, checkcode the three edited .m files; (2) the workspace pilot; (3) the joint diff against the live joint;
# (4) the R0 permanent-arm panel (sw_solve, target none) on the BUILT joint, to compare with S3V's V4; (5) the R0 long-run rows on eighteen arms.
# One MATLAB at a time; every leg judged by its token.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; D=$LIVE/research/model_build/programmes/exchange_rate_closure_2026-11-24; EV=$D/evidence
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
J=$WS/auspac/model/consumption_joint.mod
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
python3 $D/tools/apply_EM.py --root $WS > $EV/em_ws_apply.txt 2>&1 || { say "STOP: apply failed"; cat $EV/em_ws_apply.txt; exit 1; }
cat $EV/em_ws_apply.txt
$AUSPAC_MATLAB -batch "for f = {'model/apply_review_rows', 'blocks/financial', 'parity/auspac_baseline'}, r = checkcode(['$WS/auspac/' f{1} '.m']); m = {r.message}; e = m(contains(m, {'parse', 'Parse', 'invalid', 'Invalid', 'terminated', 'unbalanced', 'Unbalanced'})); fprintf('CHECKCODE %s: %d messages, %d parse-class\n', f{1}, numel(m), numel(e)); for k = 1:numel(e), fprintf('   %s\n', e{k}); end, end" > $EV/em_ws_checkcode.txt 2>&1
grep CHECKCODE $EV/em_ws_checkcode.txt; [ "$(grep -c 'CHECKCODE .*, 0 parse-class' $EV/em_ws_checkcode.txt)" = 3 ] || { say "STOP: a parse-class message"; cat $EV/em_ws_checkcode.txt; exit 1; }
caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/em_ws_pilot.log 2>&1
say "pilot: $(grep -E 'PILOT GATE|PILOT: ABORTED' $EV/em_ws_pilot.log | tail -2 | tr '\n' ' ' | cut -c1-200)"
grep -q "PILOT: ABORTED" $EV/em_ws_pilot.log && { say "STOP: the pilot aborted"; grep -n "rror\|assert\|FIRED" $EV/em_ws_pilot.log | tail -6 | cut -c1-300; exit 0; }
grep -h "ROW EM" $EV/em_ws_pilot.log | head -4 | cut -c1-220
diff <(grep -v '^\s*//' $LIVE/auspac/model/consumption_joint.mod) <(grep -v '^\s*//' $J) > $EV/em_ws_joint_diff.txt
say "joint diff: $(grep -c '^[<>]' $EV/em_ws_joint_diff.txt) changed lines ($(grep '^>' $EV/em_ws_joint_diff.txt | grep -vc 'h_pac') not expectation weights); candidate joint $(git hash-object $J | cut -c1-12)"
grep '^>' $EV/em_ws_joint_diff.txt | grep -v 'h_pac' | cut -c1-200
cd $WS/auspac/model
export SL_IMP=$LIVE/auspac/probes/class_table_report.txt SL_OUT=$EV/em_ws_panel.txt SL_TARGET=none SL_SETS="" SL_Q=4,8,12,20,30,40,60,80,120,160,200,300,380,400
export SL_SHOCKS="eps_tot_perm;perm:AU_WDR_L=0.01;perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;perm:AU_EFF_L=0.01;perm:AU_UBAR=-1;eps_i;eps_c;eps_g;eps_s"
export SL_VARS=AU_U_GAP,AU_Y_GAP,AU_PI_GAP_TAR,AU_I_GAP,AU_S_BAR,AU_S_GAP,AU_NFA_GDP,AU_TB_GAP,AU_INC_OUT_GAP,AU_YER,AU_HH_COR,AU_IB,AU_X,AU_M
export SL_DIF=AU_U_GAP,AU_Y_GAP,AU_PI_GAP_TAR,AU_I_GAP,AU_S_BAR,AU_S_GAP,AU_NFA_GDP,AU_TB_GAP,AU_INC_OUT_GAP
caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$WS/auspac'); addpath(auspac_paths('dynare')); addpath('$D/tools'); sw_solve" > $EV/em_ws_panel.log 2>&1
grep -q "SW SOLVE: DONE" $EV/em_ws_panel.log && say "panel DONE" || { say "panel NOT MEASURED"; grep -n "rror" $EV/em_ws_panel.log | tail -4 | cut -c1-220; }
grep -E "^== |SCORE" $EV/em_ws_panel.txt | cut -c1-200
cd $WS
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
MINI_REGIMES=R0 MINI_ARMS=$ARMS caffeinate -ims zsh auspac/run_mini.sh EMW1R0 > $EV/em_ws_lr_mini.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/em_ws_lr_R0_report.txt
say "R0 long-run rows, eighteen arms: $(grep -h 'LR NEUTRALITY PROBE' $EV/em_ws_lr_R0_report.txt | tail -1 | cut -c1-170)"
say "EM WS TEST END"
