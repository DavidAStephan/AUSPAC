#!/bin/zsh
# uf_chain1.sh -- PROGRAMME SW stage S11, ROW UF (register §1.-1210, R478-R482 PROVISIONAL; the principal 2026-11-26: "implement the entire
# recommended workflow ... dont pause for review"). The live tree holds row UF (apply_review_rows, build_joint_mce, pf_solve_auspac,
# pf_emref_attach, auspac_baseline). (1) the record's reports kept; (2) a PILOT (the joint and histories regenerated) judged by its tokens;
# (3) the pilot's parity verdicts; (4) the R0 long-run rows, eighteen arms, at the battery's horizon and at 400; (5) the forward walls alone
# (MCE: W1, W2, W3e; builds and solves the forward UIP in production code). One MATLAB at a time; tokens, never exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; D=$REPO/research/model_build/programmes/exchange_rate_closure_2026-11-24; EV=$D/evidence; TAG=${UF_TAG:-UF1}
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
grep -q "ROW UF (2026-11-26, programme SW stage S11" auspac/model/apply_review_rows.m || { say "STOP: row UF is not in apply_review_rows.m"; exit 1; }
cp -n auspac/probes/lr_neutrality_report.txt $EV/UF_record_lr_report.txt; cp -n auspac/probes/class_table_report.txt $EV/UF_record_class_table.txt
cp -n auspac/gates/pf_gates_auspac_report.txt $EV/UF_record_pf_gates.txt; cp -n auspac/parity/cutover_package_report.txt $EV/UF_record_cutover.txt
cp -n auspac/gates/pilot_gate_report.txt $EV/UF_record_pilot_gate.txt
say "PILOT $TAG start (record joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)) | $(pmset -g batt | tail -1 | cut -c1-50)"
caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/${TAG}_pilot.log 2>&1
grep -h "ROW UF" $EV/${TAG}_pilot.log | sort -u | cut -c1-230
grep -q "PILOT: ABORTED" $EV/${TAG}_pilot.log && { say "STOP: PILOT ABORTED"; grep -n "ABORTED\|Error\|error" $EV/${TAG}_pilot.log | head -14 | cut -c1-240; exit 1; }
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || { say "STOP: pilot gate not ALL PASS"; grep -n "FAIL\|false" auspac/gates/pilot_gate_report.txt | head -10 | cut -c1-220; exit 1; }
grep -q "AU_S_PREM" auspac/model/consumption_joint.mod || { say "STOP: the joint does not carry row UF"; exit 1; }
say "pilot PASS; joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12); $(grep -m1 '^au_sp_rho' auspac/model/consumption_joint.mod | cut -c1-60)"
say "parity verdicts: $(tail -1 auspac/parity/cutover_package_report.txt | cut -c1-80) | $(grep -h '^PARITY 1' auspac/parity/monetary_irf_report.txt | tail -1 | cut -c1-110) | $(tail -1 auspac/parity/tot_parking_report.txt 2>/dev/null | cut -c1-80)"
grep -n "WALL\|FAIL" auspac/parity/cutover_package_report.txt | head -12 | cut -c1-200
$AUSPAC_MATLAB -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/${TAG}_export.log 2>&1; python3 auspac/aux/model_facts.py --check | tail -1
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
MINI_REGIMES=R0 MINI_ARMS=$ARMS caffeinate -ims zsh auspac/run_mini.sh ${TAG}R0 > $EV/${TAG}_lr_mini.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/${TAG}_lr_R0_report.txt
say "R0 long-run rows, eighteen arms: $(grep -h 'LR NEUTRALITY PROBE' $EV/${TAG}_lr_R0_report.txt | tail -1 | cut -c1-170)"
MINI_REGIMES=R0 MINI_ARMS=$ARMS MINI_T=400 caffeinate -ims zsh auspac/run_mini.sh ${TAG}Q400 > $EV/${TAG}_q400_R0.log 2>&1; cp auspac/probes/lr_neutrality_report.txt $EV/${TAG}_q400_R0_report.txt
say "the same at 400 quarters: $(grep -h 'LR NEUTRALITY PROBE' $EV/${TAG}_q400_R0_report.txt | tail -1 | cut -c1-170)"
cp $EV/UF_record_lr_report.txt auspac/probes/lr_neutrality_report.txt
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${TAG}_pfg.log 2>&1 ); cp auspac/gates/pf_gates_auspac_report.txt $EV/${TAG}_pf_gates.txt
grep -h "ROW UF" $EV/${TAG}_pfg.log | sort -u | cut -c1-200
say "walls (run stamp $(grep -m1 'run stamp' $EV/${TAG}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${TAG}_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "level-fed|W3E-R WARN|^PF GATES" $EV/${TAG}_pf_gates.txt | cut -c1-220
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${TAG}_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
say "UF CHAIN 1 END"
