#!/bin/zsh
M=/Applications/MATLAB_R2026a.app/bin/matlab
cd /Users/davidstephan/Documents/AUSPAC
$M -batch "run('dd_twin/probes/run_rb3a_probe.m')"        > dd_twin/p56_rb3a.log 2>&1
$M -batch "run('dd_twin/parity/run_shock_battery.m')"     > dd_twin/p56_sb.log 2>&1
$M -batch "run('dd_twin/parity/run_phase_attribution.m')" > dd_twin/p56_pa.log 2>&1
$M -batch "addpath('dd_twin/aux'); export_twin_model_object" > dd_twin/p56_export_obj.log 2>&1
$M -batch "run('dd_twin/parity/run_equivalence_battery.m')" > dd_twin/p56_equiv.log 2>&1
echo SEQ_DONE > dd_twin/p56_seq.done
