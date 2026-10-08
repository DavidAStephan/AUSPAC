% run_m3_exports_decomp_probe_b -- runner for m3_exports_decomp_probe_b (ladder row M3 PART
% (b)/(c)/(d)/(e), the AUSPAC half). SESSION SHAPE MADE IDENTICAL TO
% auspac/parity/run_shock_battery.m -- path order and all -- kept even though the same-session
% hypothesis for AUSPAC's Newton failure is FALSIFIED (see m3_exports_decomp_probe.m's
% header: the real cause was a mis-templated +1.0 trial, now fixed in PART (b) itself). Run
% PART (a)
% (run_m3_exports_decomp_probe.m) FIRST, in its OWN separate MATLAB invocation -- this runner
% loads its stage file (auspac/probes/m3_prod_stage.mat) and fails a control if it is missing
% or stale.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_m3_exports_decomp_probe_b.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0, 'DefaultFigureVisible', 'off');
root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
entryDir = pwd;
addpath(root);                                   % pval.m
addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'probes'));               % m3_propagate_filter.m
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    m3_exports_decomp_probe_b;   % SCRIPT, CWD = auspac/model (shock_battery.m's own contract)
catch ME
    fprintf('M3 EXPORTS DECOMP PROBE (PART b): ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
