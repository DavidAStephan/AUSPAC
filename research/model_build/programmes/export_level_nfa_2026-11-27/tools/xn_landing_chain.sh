#!/bin/zsh
# xn_landing_chain.sh -- ROW XN LANDING, part A (the principal 2026-11-27: "Commit then a3 then a2 then b1"). The live tree holds row XN with A3
# (au_gsc_on 1) and A2 (au_wdn_on 1) ON and B1 OFF (au_nfx_on 0: on at 0.02 it failed wall W3e in chain XN3, strip XS1 passes with it off).
# ONE light battery (its own pilot: the switch changed the joint after XN3), the three-regime read, the forward walls and the R0 long-run rows
# on the light battery's fresh launch calibration, diffed against UFL1. The landing tail is part B. One MATLAB at a time; tokens, never exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; D=$REPO/research/model_build/programmes/export_level_nfa_2026-11-27; EV=$D/evidence; TAG=XNL1
U=$REPO/research/model_build/programmes/exchange_rate_closure_2026-11-24/evidence
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
[ -e auspac/ledger/$TAG.done ] && { say "STOP: tag $TAG is used"; exit 1; }
git ls-files auspac/ledger | grep -q "/$TAG\." && { say "STOP: tag $TAG is tracked"; exit 1; }
grep -q "au_nfx_on = 0;" auspac/model/apply_review_rows.m || { say "STOP: B1 is not switched off in apply_review_rows.m"; exit 1; }
say "LIGHT $TAG start | joint before $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12) | $(pmset -g batt | tail -1 | cut -c1-60)"
caffeinate -ims zsh auspac/run_light.sh $TAG > $EV/$TAG.out 2>&1
cat auspac/ledger/logs/$TAG.light.txt 2>/dev/null | cut -c1-220
grep -q "LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done 2>/dev/null || { say "LIGHT BATTERY DID NOT CONVERGE -- STOP"; exit 0; }
say "joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12); $(grep -E '^au_(gsc|wdn|nfx)_on' auspac/model/consumption_joint.mod | cut -c1-15 | tr '\n' ' ')"
grep -h "STALE" auspac/ledger/logs/${TAG}_* 2>/dev/null | sort -u | head -3
python3 auspac/aux/check_three_regime.py 2>&1 | grep "⛔ \(R0\|MCE\|HY\)\|D3:\|THREE-REGIME\|D0\|D1\|D2\|D4\|D5" | head -20 | cut -c1-220
cp auspac/probes/class_table_report.txt $EV/${TAG}_class_table.txt
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${TAG}_pfg.log 2>&1 ); cp auspac/gates/pf_gates_auspac_report.txt $EV/${TAG}_pf_gates.txt
say "walls (run stamp $(grep -m1 'run stamp' $EV/${TAG}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${TAG}_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "W3E-R WITNESS \(v2|W3E-R WITNESS-NEG|W3E-R WARN|^PF GATES" $EV/${TAG}_pf_gates.txt | cut -c1-220
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${TAG}_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
cp -n auspac/probes/lr_neutrality_report.txt $EV/${TAG}_lr_report_keep.txt
MINI_REGIMES=R0 MINI_ARMS=$ARMS caffeinate -ims zsh auspac/run_mini.sh ${TAG}R0 > $EV/${TAG}_lr_mini.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/${TAG}_lr_R0_report.txt
say "R0 long-run rows, eighteen arms: $(grep -h 'LR NEUTRALITY PROBE' $EV/${TAG}_lr_R0_report.txt | tail -1 | cut -c1-170)"
MINI_REGIMES=R0 MINI_ARMS=$ARMS MINI_T=400 caffeinate -ims zsh auspac/run_mini.sh ${TAG}Q400 > $EV/${TAG}_q400_R0.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/${TAG}_q400_R0_report.txt
say "the same at 400 quarters: $(grep -h 'LR NEUTRALITY PROBE' $EV/${TAG}_q400_R0_report.txt | tail -1 | cut -c1-170)"
cp $EV/${TAG}_lr_report_keep.txt auspac/probes/lr_neutrality_report.txt
python3 $REPO/research/model_build/programmes/close_out_2026-11-13/tools/a3/lr_diff.py $U/UFL1_lr_R0_report.txt $EV/${TAG}_lr_R0_report.txt | head -1
python3 $REPO/research/model_build/programmes/close_out_2026-11-13/tools/a3/lr_diff.py $U/UFL1_q400_R0_report.txt $EV/${TAG}_q400_R0_report.txt | head -1
say "XN LANDING CHAIN A END"
