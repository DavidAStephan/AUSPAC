#!/bin/zsh
source "$(cd "$(dirname "$0")" && pwd)/./aux/auspac_env.sh"   # the one config file (AUSPAC_MATLAB, ...), as run_mini.sh / run_step_fast.sh
# run_screen.sh <label> -- THE ROW SCREEN, tier S (ROW LS1, R284, register §1.-921; research/model_build/programmes/simulation_properties_2026-10-13/
# DESIGN_LEAN_ROW_SCREEN.md). Run from the repo root of a CLONE whose row has been applied (and whose own C1/P1 checks the row's script ran). In order,
# stopping at the first failure:
#   S1 pilot + pilot gate (WALL 1 incl.)       S3 recalibration + Check RC          S4 R0 critical-response panel (class table R0 + class_table_diff.py)
#   S5 R0 LR mini (9 arms)                     S6 export + pf_gates_auspac ALONE (W1-W3, W3E-R with the per-host witness, the controls) + Check MF;
#                                              W3e read as D5 reads it (R417, auspac/aux/screen_w3e_read.py)
# NOT RUN (and the token says so): the MCE/HY class table, the MCE monetary and HY exhibits, pf_phase0/phase2 (LEG C, the seed ramp), LR in MCE/HY, the
# examples. NEVER writes a .done; a screen is never a landing. One MATLAB at a time; judge by the token, never the exit code.
#   SCREEN_SKIP_PILOT=1  skip S1 (the row's own clone script already ran the pilot and its gate)
#   SCREEN_SKIP_RECAL=1  skip S3's recalibration RUN (the clone chain already ran it on this tree); Check RC is still run and still stops (R349, §1.-1038)
set -u
L=${1:?label}; M=$AUSPAC_MATLAB
OUT=auspac/ledger/logs/SCREEN_${L}_$(date +%Y%m%d_%H%M%S).log; mkdir -p auspac/ledger/logs; : > $OUT
say() { echo "$*" | tee -a $OUT; }
stop() { say "ROW SCREEN ${L}: STOP at $1 -- $(date +%H:%M:%S)"; exit 1; }
t0=$(date +%s); lap() { echo "$(( ($(date +%s) - t0) / 60 ))m"; }
say "ROW SCREEN ${L} START $(date '+%m-%d %H:%M:%S') | joint $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12) | swap $(sysctl -n vm.swapusage | cut -c1-60)"
if [ "${SCREEN_SKIP_PILOT:-0}" != 1 ]; then
  $M -batch "run('auspac/run_pilot.m')" > ${OUT%.log}_pilot.log 2>&1
  grep -q "PILOT: ABORTED" ${OUT%.log}_pilot.log && stop "S1 pilot ABORTED"
  grep -h "^PILOT GATE" auspac/gates/pilot_gate_report.txt | tee -a $OUT; grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "S1 pilot gate"
  say "S1 pilot: PASS ($(lap))"
fi
[ "${SCREEN_SKIP_RECAL:-0}" = 1 ] && say "S3: recalibration run SKIPPED (SCREEN_SKIP_RECAL=1, the chain ran it); Check RC still judged" || zsh auspac/run_unconditional.sh 200 > ${OUT%.log}_recal.log 2>&1
python3 auspac/aux/check_rebase_calibration.py 2>&1 | tail -1 | cut -c1-200 | tee -a $OUT; python3 auspac/aux/check_rebase_calibration.py > /dev/null 2>&1 || stop "S3 Check RC"
say "S3 recalibration: PASS ($(lap))"
CT_REGIMES=R0 $M -batch "run('auspac/probes/run_class_table_probe.m')" > ${OUT%.log}_ct.log 2>&1
grep -q "CLASS TABLE R0 SCREEN: DONE" auspac/probes/class_table_r0_screen.txt || stop "S4 the R0 class table did not finish"
# 2026-10-24 (register §1.-991): the panel's 'record' column is auspac/probes/class_table_report.txt AS THIS TREE HOLDS IT -- in a clone that is the
# clone's last committed report, which can be older than the live record (the SP.H2aR4 / H2aR5 screens showed stale 'sign' flags). A clone chain
# passes the live record's report as SCREEN_RECORD_CT; the baseline used is printed.
say "S4 panel baseline: ${SCREEN_RECORD_CT:-auspac/probes/class_table_report.txt (this tree)}"
python3 auspac/aux/class_table_diff.py ${SCREEN_RECORD_CT:+--record $SCREEN_RECORD_CT} | tee -a $OUT
say "S4 R0 critical-response panel: DONE -- a report, read above ($(lap))"
MINI_REGIMES=R0 MINI_ARMS=${SCREEN_ARMS:-eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm,eps_pibar_au,eps_tot_perm,eps_g,eps_i,eps_pQ_nm} zsh auspac/run_mini.sh SCR_${L} > ${OUT%.log}_lr.log 2>&1
grep -h "LR NEUTRALITY PROBE" ${OUT%.log}_lr.log | tail -1 | cut -c1-160 | tee -a $OUT; grep -hE "FAIL" ${OUT%.log}_lr.log | grep "Q(T)" | sort -u | cut -c1-160 | tee -a $OUT
say "S5 R0 LR mini: DONE -- compare the FAIL rows with auspac/aux/lr_pin.txt's R0 rows ($(lap))"
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > ${OUT%.log}_export.log 2>&1
env PF_SETUP_CACHE=1 $M -batch "run('auspac/probes/run_pf_gates_only.m')" > ${OUT%.log}_pfg.log 2>&1
grep -q "PF GATES: ABORTED" ${OUT%.log}_pfg.log && stop "S6 pf_gates ABORTED"
grep -h "witness AU_\|W3E-R WITNESS\|WALL W3e\|^PF GATES" auspac/gates/pf_gates_auspac_report.txt | cut -c1-200 | tee -a $OUT
python3 auspac/aux/check_mce_form.py 2>&1 | tail -1 | cut -c1-160 | tee -a $OUT
# ⚖ R417 (register §1.-1145): S6 reads W3e as D5 does -- the record's own pinned miss is OPEN-KNOWN, not a stop -- and is STRICTER than D5: every
#   other wall true, the W3E-R machinery healthy, no host failing that does not fail on the record, the failing hosts' rho1 printed against the
#   record's. The record's report is this clone's committed copy (HEAD, the live record at clone time) or SCREEN_RECORD_PFG.
#   [superseded 2026-11-07, R417] stop unless ALL WALLS PASS (six rows in a row stopped on the standing row, each read by hand).
PFG_REC=${SCREEN_RECORD_PFG:-${OUT%.log}_pfg_record.txt}; [ -n "${SCREEN_RECORD_PFG:-}" ] || git show HEAD:auspac/gates/pf_gates_auspac_report.txt > $PFG_REC 2>/dev/null
W3R=$(python3 auspac/aux/screen_w3e_read.py auspac/gates/pf_gates_auspac_report.txt $PFG_REC auspac/aux/three_regime_pin.txt); say "$W3R"
echo "$W3R" | grep -qE "^S6 W3e: (PASS|OPEN-KNOWN)" || stop "S6 PF gates (${W3R#S6 W3e: })"
python3 auspac/aux/check_mce_form.py > /dev/null 2>&1 || stop "S6 Check MF"
say "S6 PF gates alone: PASS -- ${W3R#S6 W3e: } ($(lap))"
say "ROW SCREEN ${L}: PASS ($(lap)) | NOT RUN: MCE/HY class table, MCE monetary + HY exhibits, PF phase 0/2 (LEG C; the gate's phase-2 precondition read the RECORD's report), LR in MCE/HY, examples -- the batch landing battery runs them"
