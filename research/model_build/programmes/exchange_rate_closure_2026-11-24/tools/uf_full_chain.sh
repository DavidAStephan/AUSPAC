#!/bin/zsh
# uf_full_chain.sh <TAG> <expected joint blob prefix> -- THE FULL BATTERY, once, on row UF's light record (programme SW stage S11; held since
# register §1.-1198; the principal 2026-11-26: "implement the entire recommended workflow"). Pre-checks the battery cannot be trusted without
# (memory: the full battery does not recalibrate; a baseline pass must work at the hybrid exhibit's T = 800; the light battery never runs the
# hybrid exhibit): (1) Check RC PASS on the live tree (the light battery's fresh calibration); (2) in the DEV WORKSPACE (rsync of the live
# tree): the baseline builder at T = 400, 600 and 800, and the hybrid monetary exhibit alone; (3) the battery itself, pilot reused (R417),
# BATTERY_FORCE=1 because the light battery recorded this identity key. One MATLAB at a time; every leg judged by its token.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; D=$REPO/research/model_build/programmes/exchange_rate_closure_2026-11-24; EV=$D/evidence; TAG=${1:?tag}
A3=$REPO/research/model_build/programmes/close_out_2026-11-13/tools/a3; WS=$HOME/AUSPAC_devws
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
[ -e auspac/ledger/$TAG.done ] && { say "STOP: tag $TAG is used"; exit 1; }
git ls-files auspac/ledger | grep -q "/$TAG\." && { say "STOP: tag $TAG is tracked"; exit 1; }
BLOB=$(git hash-object auspac/model/consumption_joint.mod); EXP=${2:?expected joint blob prefix}
[ "${BLOB:0:${#EXP}}" = "$EXP" ] || { say "STOP: the joint is not the light record's ($BLOB, expected $EXP)"; exit 1; }
RC=$(python3 auspac/aux/check_rebase_calibration.py 2>&1 | tail -1); case "$RC" in *PASS*) ;; *) say "STOP: Check RC is not PASS: ${RC:0:160}"; exit 1 ;; esac
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || { say "STOP: the pilot gate report is not ALL PASS"; exit 1; }
say "CHAIN START | joint ${BLOB:0:12} | ${RC:0:110} | $(pmset -g batt | tail -1 | cut -c1-60)"
# (2) the workspace pre-checks
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $WS/auspac/
rsync -a --delete $REPO/data/ $WS/data/; rsync -a --delete --exclude '*.log' $REPO/archive/ $WS/archive/
( cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh; cd auspac/model
  LB_OUT=$EV/${TAG}_long_baseline.txt LB_TS=400,600,800 caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$WS/auspac'); addpath(auspac_paths('dynare')); addpath('$A3'); for f={'parity','gates','probes','model'}, addpath(fullfile('$WS/auspac',f{1})); end; hh3_long_baseline_probe" > $EV/${TAG}_long_baseline.log 2>&1 )
grep -h "^BASELINE T=" $EV/${TAG}_long_baseline.txt | cut -c1-200
grep -q "BASELINE T=800: RETURNS" $EV/${TAG}_long_baseline.txt || { say "STOP: the baseline builder does not return at T = 800 (the hybrid exhibit's horizon)"; exit 1; }
( cd $WS; export AUSPAC_ROOT=$WS; HYB_TIER=landing caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$WS/auspac'); addpath(auspac_paths('dynare')); addpath('$A3'); run_hyb_only" > $EV/${TAG}_hyb_only.log 2>&1 )
cp $WS/auspac/parity/hyb_monetary_irf_report.txt $EV/${TAG}_hyb_only_report.txt 2>/dev/null
say "hybrid exhibit alone: $(grep -h 'HYB ONLY:' $EV/${TAG}_hyb_only.log | tail -1) | $(grep -h 'TIER 1' $EV/${TAG}_hyb_only_report.txt | tail -1 | cut -c1-120)"
grep -q "HYB ONLY: RETURNED" $EV/${TAG}_hyb_only.log || { say "STOP: the hybrid exhibit aborted in the workspace"; exit 1; }
# (3) the battery
[ "$(git hash-object auspac/model/consumption_joint.mod)" = "$BLOB" ] || { say "STOP: the joint changed"; exit 1; }
for f in probes/lr_neutrality_report.txt probes/class_table_report.txt gates/pf_gates_auspac_report.txt parity/cutover_package_report.txt parity/hyb_monetary_irf_report.txt parity/pf_monetary_irf_report.txt; do
  cp -n auspac/$f $EV/${TAG}_record_$(basename $f); done
say "FULL BATTERY $TAG start"
BATTERY_FORCE=1 PILOT_REUSE_LOG=$EV/UF9_pilot.log PILOT_REUSE_BLOB=$BLOB caffeinate -ims zsh auspac/run_step_fast.sh $TAG > $EV/$TAG.out 2>&1
say "battery $TAG ended | $(pmset -g batt | tail -1 | cut -c1-60)"
[ -e auspac/ledger/$TAG.done ] || { say "NO .done TOKEN -- the battery did not finish"; tail -5 $EV/$TAG.out | cut -c1-220; exit 0; }
say "PF BATTERY: ABORTED lines (must be 0): $(grep -c 'PF BATTERY: ABORTED' auspac/ledger/logs/${TAG}_pf.log 2>/dev/null)"
say "STALE lines in the battery's logs (must be 0): $(cat auspac/ledger/logs/${TAG}_*.log 2>/dev/null | grep -c STALE)"
grep -n "THREE-REGIME SCOREBOARD:\|D0 long-run\|D1 solves\|D2' plaus\|D3 class\|D4 regime\|D5 walls\|NEW FAILURE\|GUARD SWEEP:" auspac/ledger/$TAG.done | cut -c1-230
cp auspac/probes/lr_neutrality_report.txt $EV/${TAG}_lr_report.txt; cp auspac/gates/pf_gates_auspac_report.txt $EV/${TAG}_pf_gates.txt; cp auspac/probes/class_table_report.txt $EV/${TAG}_class_table.txt
say "forward walls (run stamp $(grep -m1 'run stamp' $EV/${TAG}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e|^PF GATES' $EV/${TAG}_pf_gates.txt | tr '\n' '|' | cut -c1-220)"
say "UF FULL CHAIN END"
