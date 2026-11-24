#!/bin/zsh
# emc_chain.sh -- row EM at the coherent wealth loading au_c_nfa 0.0197 (the principal 11-25): pilot, the forward walls alone at T = 200, then option (a),
# W2 read at T = 400 (tools/w2_t400_probe.m; a measurement). No recalibration (disclosed: launch add-factors of an earlier joint; the walls read
# shocked-minus-no-shock ratios). Judged by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; D=$REPO/research/model_build/programmes/exchange_rate_closure_2026-11-24; EV=$D/evidence; TAG=EMC1
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
grep -q "au_c_nfa = 0.0197;" auspac/model/apply_review_rows.m || { say "STOP: the value is not set"; exit 1; }
$AUSPAC_MATLAB -batch "r=checkcode('$D/tools/w2_t400_probe.m'); fprintf('CHECKCODE %d\n', sum(contains({r.message},'Parse')))" 2>&1 | grep CHECKCODE
caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/${TAG}_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/${TAG}_pilot.log && { say "STOP: PILOT ABORTED"; exit 1; }
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || { say "STOP: pilot gate not ALL PASS"; exit 1; }
say "pilot PASS; joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12); $(grep -m1 -o '^au_c_nfa = [0-9.]*' auspac/model/consumption_joint.mod)"
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${TAG}_pfg.log 2>&1 ); cp auspac/gates/pf_gates_auspac_report.txt $EV/${TAG}_pf_gates.txt
say "walls (run stamp $(grep -m1 'run stamp' $EV/${TAG}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${TAG}_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "PE_MCE_AU_" $EV/${TAG}_pf_gates.txt | head -6
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${TAG}_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('$D/tools/w2_t400_probe.m')" > $EV/${TAG}_w2t400.log 2>&1 )
grep -q "W2 T400 PROBE: DONE" $EV/w2_t400_report.txt && cat $EV/w2_t400_report.txt || { say "W2 T400 probe NOT MEASURED"; grep -A5 ABORTED $EV/${TAG}_w2t400.log | head -8; }
grep -E "CACHE (HIT|MISS)" $EV/${TAG}_w2t400.log | head -2
say "EMC CHAIN END"
