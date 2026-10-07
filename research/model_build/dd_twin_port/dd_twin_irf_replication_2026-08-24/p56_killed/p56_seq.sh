#!/bin/zsh
M=/Applications/MATLAB_R2026a.app/bin/matlab
cd /Users/davidstephan/Documents/AUSPAC
$M -batch "run('auspac/probes/run_rb3a_probe.m')"        > auspac/p56_rb3a.log 2>&1
$M -batch "run('auspac/parity/run_shock_battery.m')"     > auspac/p56_sb.log 2>&1
$M -batch "run('auspac/parity/run_phase_attribution.m')" > auspac/p56_pa.log 2>&1
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > auspac/p56_export_obj.log 2>&1
$M -batch "run('auspac/parity/run_equivalence_battery.m')" > auspac/p56_equiv.log 2>&1
echo SEQ_DONE > auspac/p56_seq.done
