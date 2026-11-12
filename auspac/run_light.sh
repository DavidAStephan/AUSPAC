#!/bin/zsh
source "$(cd "$(dirname "$0")" && pwd)/./aux/auspac_env.sh"   # the one config file (AUSPAC_MATLAB, AUSPAC_DYNARE, AUSPAC_ROOT)
# run_light.sh <TAG> -- TIER L, THE LIGHT BATTERY (ruling R418, register §1.-1146; the principal, 2026-11-07: "we only really need one test, which is
# does the model converge in the three regimes. if it converges then we can test the IRFs"). On the tree it is run in, after a row's apply script:
#   L1 the pilot (re-estimation) -- its gate and Check H are correctness walls; LIGHT_PILOT_REUSE=<log> skips it under R417 item 3's conditions
#   L2 the model object export + model_facts --check
#   L3 the recalibration + Check RC (wall: the class table launches from this baseline)
#   L4 THE TEST: the class table on production settings, all three regimes (run_class_table_probe.m). CONVERGES = its DONE token, the PF (MCE) and
#      HY no-shock references converged, and check_three_regime.py's D1 (every regime solves the standard shock set) PASS
#   L5 IF IT CONVERGES, THE IRFs ARE READ (not walled): D2, D2', D3 from check_three_regime.py on the new table, and every class cell against the
#      record's table in all three regimes (aux/class_table_diff3.py)
# NOT RUN, and the token says so: the PF gates (W3e, LEG C, W1-W3), the LR probe (D0), the sensitivity leg, the examples, the comparator, the guard
# sweep (run it after: it is MATLAB-free). The record is auspac/ledger/<TAG>.done with 'BATTERY TIER light'. Judge by the tokens, never the exit code.
set -u
S=${1:?usage: run_light.sh <TAG>}; M=$AUSPAC_MATLAB
cd "$(dirname "$0")/.."; mkdir -p auspac/ledger/logs
auspac_keepawake
if [ -e "auspac/ledger/$S.done" ] || git ls-files --error-unmatch "auspac/ledger/$S.done" >/dev/null 2>&1; then echo "TAG REFUSED: auspac/ledger/$S.done exists -- a tag must be UNUSED"; exit 2; fi
PREV=$(python3 auspac/aux/battery_key.py --match)
if [ -n "$PREV" ] && [ "${BATTERY_FORCE:-0}" != 1 ]; then echo "NO BATTERY OWED (R97): the identity key equals battery $PREV -- cite auspac/ledger/$PREV.done"; exit 0; fi
G=auspac/ledger/logs/${S}; OUT=$G.light.txt; : > $OUT; t0=$(date +%s)
lap() { echo "$(( ($(date +%s) - t0) / 60 )) min"; }
say() { echo "$*" | tee -a $OUT; }
stop() { say "LIGHT $S: STOP -- $1 ($(lap))"; say "LIGHT VERDICT: NOT MEASURED -- $1"; cp $OUT auspac/ledger/$S.done; echo "BATTERY TIER light" >> auspac/ledger/$S.done; exit 1; }
cp auspac/probes/class_table_report.txt $G.ct_record.txt          # the record's table, for L5 (before L4 overwrites it)
say "LIGHT $S START $(date '+%Y-%m-%d %H:%M:%S') | joint before $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12) | record table copied"
# ---- L1 the pilot
if [ -n "${LIGHT_PILOT_REUSE:-}" ] && [ -f "$LIGHT_PILOT_REUSE" ] && ! grep -q "PILOT: ABORTED" "$LIGHT_PILOT_REUSE" && grep -q "=== PILOT step 10" "$LIGHT_PILOT_REUSE" \
   && grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt; then
  { echo "PILOT REUSED (R417/R418): $LIGHT_PILOT_REUSE"; cat "$LIGHT_PILOT_REUSE"; } > ${G}_pilot.log; say "L1 pilot REUSED from $LIGHT_PILOT_REUSE"
else
  $M -batch "run('auspac/run_pilot.m')" > ${G}_pilot.log 2>&1
fi
grep -q "PILOT: ABORTED" ${G}_pilot.log && stop "L1 PILOT: ABORTED (read ${G}_pilot.log)"
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "L1 the pilot gate is not ALL PASS"
JB=$(git hash-object auspac/model/consumption_joint.mod); say "L1 pilot PASS -- joint $JB ($(lap))"
# ---- L2 export
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > ${G}_export.log 2>&1
say "L2 $(python3 auspac/aux/model_facts.py --check 2>&1 | head -1 | cut -c1-160)"
# ---- L3 recalibration
zsh auspac/run_unconditional.sh 200 > ${G}_recal.log 2>&1
RC=$(python3 auspac/aux/check_rebase_calibration.py 2>&1 | tail -1); say "L3 ${RC:0:200} ($(lap))"
echo "$RC" | grep -q "CHECK RC: PASS" || stop "L3 Check RC"
# ---- L4 THE TEST: convergence in R0, MCE and HY. The step-5 solve cache, as the landing battery uses it (cleared first, so no other model's cache is read).
export PF_SETUP_CACHE=1; rm -rf auspac/model/pf_setup_cache
$M -batch "run('auspac/probes/run_class_table_probe.m')" > ${G}_classtab.log 2>&1
CT=auspac/probes/class_table_report.txt
[ $CT -nt $G.ct_record.txt ] || stop "L4 the class table did not rewrite its report (read ${G}_classtab.log)"
grep -h "NO-SHOCK REFERENCE" $CT | sed 's/^/L4 /' | tee -a $OUT
SB=$(python3 auspac/aux/check_three_regime.py 2>&1)
D1=$(echo "$SB" | grep -E "^\s+D1:" | head -1 | sed 's/^ *//'); say "L4 $D1"
CONV=1
grep -q "^PF NO-SHOCK REFERENCE: converged true.*: true" $CT || CONV=0
grep -q "^HY NO-SHOCK REFERENCE: converged true.*: true" $CT || CONV=0
echo "$D1" | grep -q "^D1: PASS" || CONV=0
# ---- L5 the IRFs, read
say "L5 the IRFs (READ, not walled; R418):"
echo "$SB" | grep -E "^\s+D2'?:|^\s+D3:|^\s+(R0|MCE|HY)\s+INSIDE" | sed 's/^ */L5   /' | tee -a $OUT
python3 auspac/aux/class_table_diff3.py $G.ct_record.txt $CT --top 25 | sed 's/^/L5 /' | tee -a $OUT
if [ $CONV = 1 ]; then V="CONVERGES in R0, MCE and HY (the no-shock references and every standard shock solve)"; else V="DOES NOT CONVERGE -- read the L4 lines"; fi
# R434 (register §1.-1167/-1168, review phase 0): the IRFs are still READ, not walled, with ONE exception -- a NEWLY LOST class sign (D3 KILL). A row
# that loses a sign does not land on this token until the loss is owned (fixed, or re-pinned under a ruling that names the cell).
D3K=0; echo "$SB" | grep -qE "^\s+D3: FAIL \(KILL\)" && D3K=1
[ $D3K = 1 ] && V="$V -- BUT D3 KILL: a newly lost class sign; NOT A LANDING TOKEN until the cell is owned (R434)"
say "LIGHT VERDICT: $V | joint ${JB:0:12} | $(lap)"
{ cat $OUT
  echo "BATTERY KEY $(python3 auspac/aux/battery_key.py --write-manifest $S) ($(python3 auspac/aux/battery_key.py --count) files; auspac/aux/battery_key.py; manifest auspac/ledger/$S.keyfiles)"
  echo "BATTERY TIER light"
  echo "NOT RUN (R418): the PF gates (W3e, LEG C, W1-W3), the LR probe (D0), the sensitivity leg, the examples, the comparator, the guard sweep"; } > auspac/ledger/$S.done
[ $CONV = 1 ] && [ $D3K = 0 ]
