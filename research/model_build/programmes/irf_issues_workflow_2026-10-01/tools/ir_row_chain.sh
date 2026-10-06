#!/bin/zsh
# ir_row_chain.sh <TAG> <apply-command> -- IR programme copy of research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/tools/dh_row_chain.sh for a
# FORECASTING-MODE row (PREREG_IR6_2.md): C-Q1 is REPORTED, NOT A STOP (pre-registered), and P3 also asserts the joint blob is unchanged
# (IR_JOINT_BLOB). IR_CQ1_STOP=1 restores the DH chain's C-Q1 STOP (PREREG_IR8_2). Every other step, tool and STOP is the DH chain's. Evidence -> $EV_ROOT/<tag>/.
# 0 pre snapshots | 1 apply + pilot (P1) | 2 Check H (P2) + Check T | 3 C-PV (P3) | 4 C-Q1 held (P5) | 5 recalibration + Check RC (P4)
# | 6 mini (P6) | 7 pf_phase2 + gates-only (P7) | 8 C-PV on every joint. Evidence -> research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/evidence/<tag>/
# (or $EV_ROOT/<tag>/ when EV_ROOT is set: the DP programme, WORKFLOW_DEPLOYMENT_DECISIONS.md, keeps its evidence in its own folder)
set -u; caffeinate -i -w $$ &
cd /Users/davidstephan/Documents/AUSPAC
TAG=$1; APPLY=$2; M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
EV=${EV_ROOT:-research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/evidence}/${TAG:l}; mkdir -p $EV; NL=$PWD/research/model_build/programmes/nonlinear_scope_2026-09-26
TOOLS=research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/tools   # the DH tools (dh_cpv.py), read-only
FROM=${FROM:-0}
stop() { echo "STOP: $1"; echo "CHAIN STOPPED"; exit 1; }
if (( FROM <= 0 )); then
echo "== 0 pre"
python3 $TOOLS/dh_cpv.py save $EV/pre || stop pre
NL_SNAP=save NL_TAG=${TAG}pre $M -batch "addpath('$DYN'); dynare_config; cd dd_twin/model; addpath('$NL'); nl_baseline_snap" > $EV/snap_pre.log 2>&1
grep -q "snap saved" $EV/snap_pre.log || stop "pre snapshot"
fi
if (( FROM <= 1 )); then
echo "== 1 apply + pilot"
eval "$APPLY" > $EV/apply.log 2>&1 || { cat $EV/apply.log; stop "apply (P0)"; }
cat $EV/apply.log
$M -batch "run('dd_twin/run_pilot.m')" > $EV/pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/pilot.log && stop "P1 pilot ABORTED"
grep -h "PILOT GATE" dd_twin/gates/pilot_gate_report.txt | head -1; grep -q "PILOT GATE: ALL PASS" dd_twin/gates/pilot_gate_report.txt || stop "P1 pilot gate"
echo "blob $(git hash-object dd_twin/model/consumption_joint.mod | cut -c1-12)"
fi
if (( FROM <= 2 )); then
echo "== 2 Check H / Check T"
python3 dd_twin/aux/check_identity_histories.py | tail -1; python3 dd_twin/aux/check_identity_histories.py >/dev/null || stop "P2 Check H"
python3 dd_twin/aux/check_twin_claims.py | tail -1
fi
if (( FROM <= 3 )); then
echo "== 3 C-PV (base joint)"
python3 $TOOLS/dh_cpv.py compare $EV/pre ${=CPV_ALLOW:-} || stop "P3 C-PV"
b=$(git hash-object dd_twin/model/consumption_joint.mod); [[ -z "${IR_JOINT_BLOB:-}" || "$b" == ${IR_JOINT_BLOB}* ]] || stop "P3 joint blob $b != $IR_JOINT_BLOB"; echo "P3 joint blob $b"
fi
cq1() {
echo "== 4 C-Q1 (calibration held: the row's own no-shock effect)"
NL_SNAP=compare NL_TAG=$TAG NL_REF=${TAG}pre $M -batch "addpath('$DYN'); dynare_config; cd dd_twin/model; addpath('$NL'); nl_baseline_snap" > $EV/cq1.log 2>&1
cp $NL/nl_snap_${TAG}_vs_${TAG}pre.txt $EV/ 2>/dev/null; cat $EV/nl_snap_${TAG}_vs_${TAG}pre.txt
q1=$(awk '/AU_YER /{print $4}' $EV/nl_snap_${TAG}_vs_${TAG}pre.txt)
if [[ "${IR_CQ1_STOP:-0}" == 1 ]]; then   # the DH chain's STOP (PREREG_IR8_2 gate 4: held order, |dYER Q1| <= 0.005 %)
  python3 -c "import sys; sys.exit(0 if abs(float('$q1'))<=0.005 else 1)" || stop "P5 C-Q1 |dYER Q1| = $q1 %"; echo "C-Q1 PASS (STOP armed): |dYER Q1| = $q1 %"
else
  echo "C-Q1 REPORTED (not a STOP; PREREG_IR6_2 gate 4): |dYER Q1| = $q1 %"
fi
}
recal() {
echo "== 5 recalibration + Check RC"
zsh dd_twin/run_unconditional.sh 200 > $EV/unconditional.log 2>&1; grep -E "TWIN_REBASE_YUP|LRBASE \| R0  \| AU_(Y|U)_GAP" $EV/unconditional.log
python3 dd_twin/aux/check_rebase_calibration.py | tail -1; python3 dd_twin/aux/check_rebase_calibration.py >/dev/null || stop "P4 Check RC"
}
# ⚖ R147 (register §1.-693): CQ1_AFTER_RECAL=1 scores C-Q1 on the RECALIBRATED no-shock path (step 5 before step 4), bar unchanged;
# for a row whose purpose is an income-LEVEL concept change. Default order unchanged.
if [[ "${CQ1_AFTER_RECAL:-0}" == 1 ]]; then
  if (( FROM <= 5 )); then recal; fi
  if (( FROM <= 5 )); then echo '   (R147: C-Q1 read AFTER the recalibration)'; cq1; fi
else
  if (( FROM <= 4 )); then cq1; fi
  if (( FROM <= 5 )); then recal; fi
fi
if (( FROM <= 6 )); then
echo "== 6 mini"
zsh dd_twin/run_mini.sh ${TAG} > $EV/mini_driver.log 2>&1; cp dd_twin/probes/lr_neutrality_report.txt $EV/mini_lr_report.txt
(cd dd_twin && python3 $NL/mini_score.py ../$EV/mini_lr_report.txt) > $EV/mini_score.txt 2>&1; tail -3 $EV/mini_score.txt
grep -q "MINI SCORE: 0 new kill-class row(s)" $EV/mini_score.txt && grep -q "arms not SOLVED: \[\]" $EV/mini_score.txt || stop "P6 mini"
fi
if (( FROM <= 7 )); then
echo "== 7 pf_phase2 + gates-only"
PF2_TIER=landing $M -batch "addpath('$DYN'); dynare_config; r=fullfile(pwd,'dd_twin'); addpath(r); addpath([r '/probes']); addpath([r '/parity']); addpath([r '/gates']); addpath([r '/model']); cd([r '/model']); pf_phase2_probe" > $EV/phase2.log 2>&1
grep -h "PF PHASE-2 PROBE" dd_twin/probes/pf_phase2_report.txt | head -1; grep -q "PF PHASE-2 PROBE: PASS" dd_twin/probes/pf_phase2_report.txt || stop "P7 pf_phase2"
$M -batch "run('dd_twin/probes/run_pf_gates_only.m')" > $EV/gates.log 2>&1
grep -hE "W3E-R|^\s+AU_[A-Z_]+ +ec " dd_twin/gates/pf_gates_twin_report.txt | head -9; grep -h "PF GATES" dd_twin/gates/pf_gates_twin_report.txt | tail -1
grep -q "PF GATES (twin, §6.5 PF half): ALL WALLS PASS" dd_twin/gates/pf_gates_twin_report.txt || stop "P7 gates-only"
fi
if (( FROM <= 8 )); then
echo "== 8 C-PV (every joint)"
python3 $TOOLS/dh_cpv.py compare $EV/pre ${=CPV_ALLOW:-} || stop "P3 C-PV (all joints)"
fi
echo "CHAIN DONE"
