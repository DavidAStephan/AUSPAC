#!/bin/zsh
# em_landing_chain3.sh -- ROW EM LANDING (the principal 2026-11-25: "Commit then undertake the landing"; register 1.-1206; checkpoint e560d7348).
# The live tree holds the row at au_c_nfa 0.0197 (joint 426d9158728e) and the level-fed control re-pointed (R473). ONE light battery (pilot reused from
# EMC1, same joint; the recalibration and the class table in R0, MCE and HY), the forward walls alone, the R0 long-run rows at 200 and 400, then the
# landing tail (the eight EXAMPLE reports, the sector / IO / CA probes and checks, the guard sweep). One MATLAB at a time; tokens, never exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; D=$REPO/research/model_build/programmes/exchange_rate_closure_2026-11-24; EV=$D/evidence; TAG=EML3
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
[ -e auspac/ledger/$TAG.done ] && { say "STOP: tag $TAG is used"; exit 1; }
grep -q "au_c_nfa = 0.0197;" auspac/model/apply_review_rows.m || { say "STOP: the coherent loading is not set"; exit 1; }
grep -q "R473" auspac/gates/pf_gates_auspac.m || { say "STOP: the control is not re-pointed"; exit 1; }
cp auspac/probes/lr_neutrality_report.txt $EV/${TAG}_lr_report_keep.txt; cp auspac/probes/class_table_report.txt $EV/${TAG}_class_table_record.txt
cp $EV/EML2_pf_gates_record.txt $EV/${TAG}_pf_gates_record.txt
say "LIGHT $TAG start (pilot reused from EMC1, joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12))"
LIGHT_PILOT_REUSE=$EV/EMC1_pilot.log caffeinate -ims zsh auspac/run_light.sh $TAG > $EV/$TAG.out 2>&1
cat auspac/ledger/logs/$TAG.light.txt 2>/dev/null
grep -q "LIGHT VERDICT: CONVERGES" auspac/ledger/$TAG.done 2>/dev/null || { say "LIGHT BATTERY DID NOT CONVERGE -- STOP"; exit 0; }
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
python3 $REPO/research/model_build/programmes/close_out_2026-11-13/tools/a3/lr_diff.py $REPO/research/model_build/programmes/close_out_2026-11-13/evidence/a3/rv/ABL1_lr_R0_report.txt $EV/${TAG}_lr_R0_report.txt | head -1
say "---- the landing tail: the eight EXAMPLE reports"
for s in auspac/scenario/specs/EXAMPLE_*.json; do n=$(basename $s .json); caffeinate -ims zsh auspac/scenario/run_scenario.sh $s > $EV/${TAG}_ex_$n.log 2>&1; say "$n: $(tail -1 $EV/${TAG}_ex_$n.log | cut -c1-160)"; done
python3 auspac/aux/check_scenario_tool.py 2>&1 | tail -1 | cut -c1-240
say "---- sector, input-output and current-account probes"
caffeinate -ims zsh auspac/run_sector_probe.sh > $EV/${TAG}_sector_probe.log 2>&1
python3 auspac/aux/check_sector_layer.py 2>&1 | tail -1 | cut -c1-240; python3 auspac/aux/check_io_account.py 2>&1 | tail -1 | cut -c1-240; python3 auspac/aux/check_ca_account.py 2>&1 | tail -1 | cut -c1-240
say "---- guard sweep"
zsh auspac/aux/run_guard_sweep.sh > $EV/${TAG}_sweep.txt 2>&1; grep '!\|GUARD SWEEP' $EV/${TAG}_sweep.txt | cut -c1-220
say "EM LANDING CHAIN 3 END"
