#!/bin/zsh
# eu_full_chain.sh <TAG> -- THE FULL BATTERY owed since register 1.-1198, on row EU's model (joint 23fbb13836c9, light record EUL1); the principal
# 2026-11-26: "on those open items, implement your recommendations" (register 1.-1209, ruling R477). The joint and the launch calibration are EUL1's:
# the pilot (EUL1_pilot.log), Check RC, the forward walls alone and the R0 long-run rows were all run on this joint and this calibration on 2026-11-25
# (EUL1_chain.out), so the pre-checks of tools/a3/a3_landing_chain.sh are already on record and are not repeated. What is new before the battery:
#   (1) the cutover package ALONE, with imports walled again in wall C1 (R477; cutover_package.m is outside the battery key);
#   (2) the battery itself, pilot reused (R417), BATTERY_FORCE=1 because the light battery EUL1 recorded this identity key without the full legs.
# The hybrid exhibit was run alone in the dev workspace first (evidence/S6_hyb_only_ws_report.txt), since the light battery never runs it (HHF1's
# lesson). One MATLAB at a time; every leg is judged by its token, never the exit code. The landing tail is not run here.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; D=$REPO/research/model_build/programmes/exchange_rate_closure_2026-11-24; EV=$D/evidence; TAG=$1
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $REPO; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
[ -e auspac/ledger/$TAG.done ] && { say "STOP: tag $TAG is used"; exit 1; }
git ls-files auspac/ledger | grep -q "/$TAG\." && { say "STOP: tag $TAG is tracked"; exit 1; }
BLOB=$(git hash-object auspac/model/consumption_joint.mod)
[ "${BLOB:0:12}" = 23fbb13836c9 ] || { say "STOP: the joint is not EUL1's ($BLOB)"; exit 1; }
RC=$(python3 auspac/aux/check_rebase_calibration.py 2>&1 | tail -1); case "$RC" in *PASS*) ;; *) say "STOP: Check RC is not PASS: ${RC:0:160}"; exit 1 ;; esac
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || { say "STOP: the pilot gate report is not ALL PASS"; exit 1; }
say "CHAIN START | joint ${BLOB:0:12} | ${RC:0:110} | $(pmset -g batt | tail -1 | cut -c1-70)"
for f in probes/lr_neutrality_report.txt probes/class_table_report.txt gates/pf_gates_auspac_report.txt parity/cutover_package_report.txt parity/hyb_monetary_irf_report.txt parity/pf_monetary_irf_report.txt; do
  cp -n auspac/$f $EV/${TAG}_record_$(basename $f); done   # the record's copies (EUL1's light legs, HHF2's full legs)
( cd auspac/model; caffeinate -ims $AUSPAC_MATLAB -batch "addpath('..'); addpath(auspac_paths('dynare')); dynare_config; for f={'','parity','gates','probes','model'}, addpath(fullfile('..',f{1})); end; dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime'); cutover_package" > $EV/${TAG}_cutover_R477.log 2>&1 )
say "cutover package alone (R477): $(tail -1 auspac/parity/cutover_package_report.txt | cut -c1-80) | $(grep -h 'WALL C1' auspac/parity/cutover_package_report.txt | cut -c1-80)"
sed -n '/§6.4 THE/,/WALL C1/p' auspac/parity/cutover_package_report.txt | grep "peak" | cut -c1-110
[ "$(git hash-object auspac/model/consumption_joint.mod)" = "$BLOB" ] || { say "STOP: the joint changed"; exit 1; }
grep -q "ALL WALLS PASS" auspac/parity/cutover_package_report.txt || { say "THE CUTOVER PACKAGE HAS A WALL FAILURE -- STOP"; exit 0; }
say "FULL BATTERY $TAG start"
BATTERY_FORCE=1 PILOT_REUSE_LOG=$EV/EUL1_pilot.log PILOT_REUSE_BLOB=$BLOB caffeinate -ims zsh auspac/run_step_fast.sh $TAG > $EV/$TAG.out 2>&1
say "battery $TAG ended | $(pmset -g batt | tail -1 | cut -c1-70)"
[ -e auspac/ledger/$TAG.done ] || { say "NO .done TOKEN -- the battery did not finish"; tail -5 $EV/$TAG.out | cut -c1-220; exit 0; }
say "PF BATTERY: ABORTED lines (must be 0): $(grep -c 'PF BATTERY: ABORTED' auspac/ledger/logs/${TAG}_pf.log)"
say "STALE lines in the battery's logs (must be 0): $(cat auspac/ledger/logs/${TAG}_pf.log auspac/ledger/logs/${TAG}_classtab.log auspac/ledger/logs/${TAG}_lr.log auspac/ledger/logs/${TAG}_coherence.log auspac/ledger/logs/${TAG}_sens.log 2>/dev/null | grep -c 'STALE')"
grep -n "THREE-REGIME SCOREBOARD:\|D0 long-run\|D1 solves\|D2' plaus\|D3 class\|D4 regime\|D5 walls\|NEW FAILURE\|GUARD SWEEP:" auspac/ledger/$TAG.done | cut -c1-230
cp auspac/probes/lr_neutrality_report.txt $EV/${TAG}_lr_report.txt; cp auspac/gates/pf_gates_auspac_report.txt $EV/${TAG}_pf_gates.txt; cp auspac/probes/class_table_report.txt $EV/${TAG}_class_table.txt
say "forward walls (run stamp $(grep -m1 'run stamp' $EV/${TAG}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e|^PF GATES' $EV/${TAG}_pf_gates.txt | tr '\n' '|' | cut -c1-220)"
say "EU FULL CHAIN END"
