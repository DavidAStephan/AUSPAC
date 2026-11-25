#!/bin/zsh
# eu_landing_chain.sh -- ROW EU LANDING, part A (the principal 2026-11-25: "1. use 1.0; 2. real spread for a real exchange rate ...; 3. once 1, 2 done
# move onto landing"; register 1.-1208, ruling R475). The live tree holds row EU in apply_review_rows.m and the harness. A PILOT (the joint is
# regenerated), the pilot's parity verdicts read BEFORE anything else (the cutover package's wall C1 surfaced only at the guard sweep on EML3), ONE light
# battery, the forward walls alone, the R0 long-run rows at 200 and 400. The landing tail is part B, after the disclosure line is written.
# One MATLAB at a time; tokens, never exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; D=$REPO/research/model_build/programmes/exchange_rate_closure_2026-11-24; EV=$D/evidence; TAG=EUL1
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
[ -e auspac/ledger/$TAG.done ] && { say "STOP: tag $TAG is used"; exit 1; }
grep -q "ROW EU (2026-11-25, register §1.-1208" auspac/model/apply_review_rows.m || { say "STOP: row EU is not in apply_review_rows.m"; exit 1; }
cp -n auspac/probes/lr_neutrality_report.txt $EV/${TAG}_lr_report_keep.txt; cp -n auspac/probes/class_table_report.txt $EV/${TAG}_class_table_record.txt   # -n: a re-run keeps the first copies (the record's)
cp -n auspac/gates/pf_gates_auspac_report.txt $EV/${TAG}_pf_gates_record.txt; cp -n auspac/parity/cutover_package_report.txt $EV/${TAG}_cutover_record.txt
say "PILOT start (record joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12))"
caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/${TAG}_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/${TAG}_pilot.log && { say "STOP: PILOT ABORTED"; grep -n "ABORTED" -A8 $EV/${TAG}_pilot.log | head -14 | cut -c1-220; exit 1; }
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || { say "STOP: pilot gate not ALL PASS"; grep -n "FAIL\|false" auspac/gates/pilot_gate_report.txt | head -8 | cut -c1-200; exit 1; }
grep -q "AU_PV_PID" auspac/model/consumption_joint.mod || { say "STOP: the joint does not carry row EU"; exit 1; }
say "pilot PASS; joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12); $(grep -h 'ROW EU: histories written' $EV/${TAG}_pilot.log | tail -1 | cut -c1-160)"
grep -h "financial ROW RX1: au_s_mom" $EV/${TAG}_pilot.log | tail -1 | cut -c1-200
say "the pilot's parity verdicts: $(tail -1 auspac/parity/cutover_package_report.txt | cut -c1-80) | $(grep -h '^PARITY 1' auspac/parity/monetary_irf_report.txt | tail -1 | cut -c1-110) | $(tail -1 auspac/parity/tot_parking_report.txt | cut -c1-60) | $(grep -h 'WALL C1' auspac/parity/cutover_package_report.txt | cut -c1-80)"
sed -n '/§6.4 THE/,/WALL C1/p' auspac/parity/cutover_package_report.txt | grep "peak" | cut -c1-110
grep -q "ALL WALLS PASS" auspac/parity/cutover_package_report.txt || { say "THE CUTOVER PACKAGE HAS A WALL FAILURE -- STOP"; exit 0; }
$AUSPAC_MATLAB -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/${TAG}_export.log 2>&1; python3 auspac/aux/model_facts.py --check | tail -1
say "LIGHT $TAG start"
LIGHT_PILOT_REUSE=$EV/${TAG}_pilot.log caffeinate -ims zsh auspac/run_light.sh $TAG > $EV/$TAG.out 2>&1
cat auspac/ledger/logs/$TAG.light.txt 2>/dev/null | cut -c1-200
grep -q "LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done 2>/dev/null || { say "LIGHT BATTERY DID NOT CONVERGE -- STOP"; exit 0; }
python3 auspac/aux/check_three_regime.py 2>&1 | grep "⛔ \(R0\|MCE\|HY\)\|D3:" | cut -c1-200
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${TAG}_pfg.log 2>&1 ); cp auspac/gates/pf_gates_auspac_report.txt $EV/${TAG}_pf_gates.txt
say "walls (run stamp $(grep -m1 'run stamp' $EV/${TAG}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${TAG}_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "level-fed|W3E-R WARN|^PF GATES" $EV/${TAG}_pf_gates.txt | cut -c1-220
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${TAG}_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
grep -qE "WALL W2 : true" $EV/${TAG}_pf_gates.txt && grep -qE "WALL W3e : true" $EV/${TAG}_pf_gates.txt && grep -qE "WALL W1 : true" $EV/${TAG}_pf_gates.txt || { say "A FORWARD WALL FAILED -- STOP"; exit 0; }
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
MINI_REGIMES=R0 MINI_ARMS=$ARMS caffeinate -ims zsh auspac/run_mini.sh ${TAG}R0 > $EV/${TAG}_lr_mini.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/${TAG}_lr_R0_report.txt
say "R0 long-run rows, eighteen arms: $(grep -h 'LR NEUTRALITY PROBE' $EV/${TAG}_lr_R0_report.txt | tail -1 | cut -c1-170)"
MINI_REGIMES=R0 MINI_ARMS=$ARMS MINI_T=400 caffeinate -ims zsh auspac/run_mini.sh ${TAG}Q400 > $EV/${TAG}_q400_R0.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/${TAG}_q400_R0_report.txt
say "the same at 400 quarters: $(grep -h 'LR NEUTRALITY PROBE' $EV/${TAG}_q400_R0_report.txt | tail -1 | cut -c1-170)"
cp $EV/${TAG}_lr_report_keep.txt auspac/probes/lr_neutrality_report.txt
say "the record's long-run report restored (the R0 reads are in evidence)"
python3 $REPO/research/model_build/programmes/close_out_2026-11-13/tools/a3/lr_diff.py $EV/EML3_lr_R0_report.txt $EV/${TAG}_lr_R0_report.txt | head -1
python3 $REPO/research/model_build/programmes/close_out_2026-11-13/tools/a3/lr_diff.py $REPO/research/model_build/programmes/close_out_2026-11-13/evidence/a3/rv/ABL1_lr_R0_report.txt $EV/${TAG}_lr_R0_report.txt | head -1
say "EU LANDING CHAIN A END"
