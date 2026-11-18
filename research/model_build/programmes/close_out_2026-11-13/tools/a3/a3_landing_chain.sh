#!/bin/zsh
# a3_landing_chain.sh <TAG> [precheck-only] -- programme A3 (2026-11-18). The batch's rows are ALREADY applied to the live tree (tools/a3/apply_*.py
# --root <live>). The chain: (1) the pilot on the live tree, its gate judged; (2) the model-object export; (3) the launch recalibration and Check RC;
# (4) a PRE-CHECK the earlier chains did not have: the forward walls alone on the live, freshly calibrated model, because the workspace read of the
# W3e witness sat 3 % under its bar and a workspace joint carries a stale launch calibration; the chain STOPS unless W1 and W2 hold, every W3e
# host but the price host the ruling opens passes, and the witness is INVARIANT; (5) the FULL landing battery with the pilot reused (R417) and the
# STALE count. One MATLAB at a time; every leg is judged by its own token, never the exit code. The landing tail is not run here.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13; E=$P/evidence/a3/landing; mkdir -p $E; TAG=$1; MODE=${2:-}
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
[ -e auspac/ledger/$TAG.done ] && { echo "STOP: battery tag $TAG is used"; exit 1; }
git ls-files auspac/ledger | grep -q "/$TAG\." && { echo "STOP: battery tag $TAG is tracked"; exit 1; }
echo "CHAIN START $(date '+%m-%d %H:%M:%S') | $(pmset -g batt | tail -1 | cut -c1-80)"
caffeinate -dims $AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')" > $E/${TAG}_pilot0.log 2>&1
if grep -q "PILOT: ABORTED" $E/${TAG}_pilot0.log || ! grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt; then echo "STOP: the live pilot did not pass"; grep -n "ABORTED\|rror" $E/${TAG}_pilot0.log | tail -5 | cut -c1-300; exit 0; fi
BLOB=$(git hash-object auspac/model/consumption_joint.mod)
echo "[$(date '+%H:%M:%S')] live pilot PASS | joint $BLOB"
caffeinate -dims $AUSPAC_MATLAB -batch "addpath('auspac/aux'); export_auspac_model_object" > $E/${TAG}_export0.log 2>&1
echo "[$(date '+%H:%M:%S')] $(python3 auspac/aux/model_facts.py --check 2>&1 | tail -1 | cut -c1-200)"
caffeinate -dims zsh auspac/run_unconditional.sh 200 > $E/${TAG}_recal.log 2>&1
RC=$(python3 auspac/aux/check_rebase_calibration.py 2>&1 | tail -1); echo "[$(date '+%H:%M:%S')] recalibration: ${RC:0:200}"
case "$RC" in *PASS*) ;; *) echo "STOP: Check RC is not PASS; battery not run"; exit 1 ;; esac
[ "$(git hash-object auspac/model/consumption_joint.mod)" = "$BLOB" ] || { echo "STOP: the recalibration changed the joint"; exit 1; }
env PF_SETUP_CACHE=1 caffeinate -dims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $E/${TAG}_pfg_precheck.log 2>&1; cp auspac/gates/pf_gates_auspac_report.txt $E/${TAG}_pf_gates_precheck.txt
R=$E/${TAG}_pf_gates_precheck.txt
echo "[$(date '+%H:%M:%S')] forward walls, live and freshly calibrated: $(grep -E 'WALL W1 |WALL W2 |WALL W3e|W3E-R WITNESS \(v2|^PF GATES' $R | tr '\n' '|' | cut -c1-420)"
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $R | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
grep "STALE" $E/${TAG}_pfg_precheck.log | head -2
OK=1
grep -q "WALL W1 : true" $R || OK=0; grep -q "WALL W2 : true" $R || OK=0
grep "W3E-R WITNESS (v2" $R | grep -q -- "-- INVARIANT" || OK=0
[ "$(grep -E '^    AU_[A-Z_]+ +ec [0-9.]+ rho1' $R | grep -v '^    AU_PQ_NM ' | grep -c 'FAIL')" = 0 ] || OK=0
[ "$(grep -cE '^    AU_[A-Z_]+ +ec [0-9.]+ rho1' $R)" = 6 ] || OK=0
[ $OK = 1 ] || { echo "STOP: the forward-wall pre-check does not hold; battery not run"; exit 0; }
echo "[$(date '+%H:%M:%S')] pre-check holds"
# The R0 long-run mini on every level arm (a minute): added after A3F1, whose battery lost two hours to a quarter-2 solver stall in the long-run probe
# that the forward walls above cannot see. It must print its token and no ABORTED line; its FAIL rows are printed for the read against the record.
MINI_REGIMES=R0 MINI_ARMS=eps_pop_bar_B,eps_part_bar,eps_hours_bar,eps_ustar_A,eps_eff_bar,eps_eff_wdr,eps_s,eps_pibar_perm,eps_tot_perm,eps_i,eps_g caffeinate -dims zsh auspac/run_mini.sh ${TAG}PRE > $E/${TAG}_lr_mini_precheck.log 2>&1
cp auspac/probes/lr_neutrality_report.txt $E/${TAG}_lr_R0_precheck.txt 2>/dev/null
echo "[$(date '+%H:%M:%S')] R0 long-run mini: $(grep -h 'LR NEUTRALITY PROBE' $E/${TAG}_lr_mini_precheck.log | tail -1 | cut -c1-170)"; grep -E "LRROW.*FAIL" $E/${TAG}_lr_R0_precheck.txt | cut -c1-170
{ grep -q "LR NEUTRALITY PROBE" $E/${TAG}_lr_mini_precheck.log && ! grep -q "ABORTED" $E/${TAG}_lr_mini_precheck.log; } || { echo "STOP: the R0 long-run mini did not finish; battery not run"; exit 0; }
[ "$MODE" = precheck-only ] && { echo "CHAIN END (pre-check only) $(date '+%m-%d %H:%M:%S')"; exit 0; }
PILOT_REUSE_LOG=$E/${TAG}_pilot0.log PILOT_REUSE_BLOB=$BLOB caffeinate -dims zsh auspac/run_step_fast.sh $TAG
echo "[$(date '+%H:%M:%S')] battery $TAG ended | $(pmset -g batt | tail -1 | cut -c1-80)"
echo "STALE lines in the battery's logs (must be 0): $(cat auspac/ledger/logs/${TAG}_pf.log auspac/ledger/logs/${TAG}_classtab.log auspac/ledger/logs/${TAG}_lr.log auspac/ledger/logs/${TAG}_coherence.log auspac/ledger/logs/${TAG}_sens.log 2>/dev/null | grep -c 'STALE')"
grep -n "THREE-REGIME SCOREBOARD:\|D0 long-run\|D1 solves\|D2' plaus\|D3 class\|D5 walls\|NEW FAILURE\|GUARD SWEEP:" auspac/ledger/$TAG.done | cut -c1-230
echo "CHAIN END $(date '+%m-%d %H:%M:%S')"
