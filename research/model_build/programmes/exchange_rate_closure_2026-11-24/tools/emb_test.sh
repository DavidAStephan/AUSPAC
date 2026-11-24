#!/bin/zsh
# emb_test.sh -- option (b), the principal 11-25: a SIMPLE test of faster external adjustment, au_c_nfa 0.2 -> 0.4 (wealth MPC 0.10 -> 0.20), on the
# live candidate tree. Pilot (rebuilds the joint), then the forward walls alone. NO recalibration (disclosed: the launch add-factors are the 0.2 joint's;
# the walls read shocked-minus-no-shock ratios, where a constant add-factor cancels). Judged by the report tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; EV=$REPO/research/model_build/programmes/exchange_rate_closure_2026-11-24/evidence; TAG=EMB1
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
grep -q "au_c_nfa = 0.4;" auspac/model/apply_review_rows.m || { say "STOP: the test value is not set"; exit 1; }
caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $EV/${TAG}_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/${TAG}_pilot.log && { say "STOP: PILOT ABORTED"; exit 1; }
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || { say "STOP: pilot gate not ALL PASS"; exit 1; }
say "pilot PASS; joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12); au_c_nfa in the joint: $(grep -m1 '^au_c_nfa' auspac/model/consumption_joint.mod)"
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${TAG}_pfg.log 2>&1 ); cp auspac/gates/pf_gates_auspac_report.txt $EV/${TAG}_pf_gates.txt
say "walls (run stamp $(grep -m1 'run stamp' $EV/${TAG}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${TAG}_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "PE_MCE_AU_" $EV/${TAG}_pf_gates.txt | head -6
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${TAG}_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
grep -E "STALE|rebase: scalars" $EV/${TAG}_pfg.log | sort -u | head -3
say "EMB TEST END"
