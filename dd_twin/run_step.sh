#!/bin/zsh
# run_step.sh <Pnn> — the full non-sealed step sequence under REORDER_RULE_R3:
#   chain (run_pilot) -> PF battery -> RB3A -> shock battery -> phase attribution ->
#   twin-object export -> equivalence battery. One MATLAB at a time. Logs in dd_twin/<Pnn>_*.log;
#   a done-token in dd_twin/<Pnn>.done; tokens summarised at the end. Judge by report tokens.
S=$1
M=/Applications/MATLAB_R2026a.app/bin/matlab
# T1 (§1.-233): derive the repo root from THIS script's location — the previous hardcoded
# `cd /Users/davidstephan/Documents/AUSPAC` made a clean-checkout battery silently run
# against the MAIN tree, which is exactly the defect the clean-checkout leg exists to catch.
cd "$(dirname "$0")/.."
rm -f dd_twin/$S.done
$M -batch "run('dd_twin/run_pilot.m')"                    > dd_twin/${S}_pilot.log 2>&1
$M -batch "run('dd_twin/probes/run_pf_battery.m')"        > dd_twin/${S}_pf.log 2>&1
$M -batch "run('dd_twin/probes/run_rb3a_probe.m')"        > dd_twin/${S}_rb3a.log 2>&1
$M -batch "run('dd_twin/parity/run_shock_battery.m')"     > dd_twin/${S}_sb.log 2>&1
$M -batch "run('dd_twin/parity/run_phase_attribution.m')" > dd_twin/${S}_pa.log 2>&1
$M -batch "addpath('dd_twin/aux'); export_twin_model_object" > dd_twin/${S}_export.log 2>&1
$M -batch "run('dd_twin/parity/run_equivalence_battery.m')" > dd_twin/${S}_equiv.log 2>&1
{
echo "== $S TOKENS =="
for f in blocks/consumption_block_report.txt blocks/prices_block_report.txt blocks/wages_block_report.txt blocks/policy_block_report.txt blocks/employment_block_report.txt blocks/dwelling_block_report.txt blocks/business_inv_block_report.txt blocks/mining_block_report.txt blocks/exports_block_report.txt blocks/imports_block_report.txt blocks/fiscal_block_report.txt blocks/financial_block_report.txt gates/pilot_gate_report.txt parity/monetary_irf_report.txt parity/tot_parking_report.txt parity/govt_shock_report.txt parity/cutover_package_report.txt probes/pac_host_probe_report.txt blocks/step5_belief_layer_report.txt probes/pf_phase0_report.txt probes/pf_phase2_report.txt parity/pf_monetary_irf_report.txt parity/pf_e2_e3_report.txt gates/pf_gates_twin_report.txt probes/rb3a_probe_report.txt parity/shock_battery_report.txt parity/phase_attribution_report.txt parity/equivalence_report.txt; do
  printf "%-40s %s\n" "$f" "$(tail -1 dd_twin/$f | cut -c1-300)"
done
grep -h "ABORTED\|UNREGENERATED" dd_twin/${S}_*.log | head -5
grep -h "terminal-condition fixed point" dd_twin/probes/pf_phase2_report.txt | head -1
grep -h "endo " dd_twin/${S}_export.log | head -1
} > dd_twin/$S.done
