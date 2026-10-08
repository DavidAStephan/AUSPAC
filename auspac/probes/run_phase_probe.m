% run_phase_probe — driver for phase_probe (PASS 31, driver STAGE 1).
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_phase_probe.m')"
% Recompiles consumption_joint (fast) to get M_, exactly as run_parity.m does, so the probe
% reads the SAME compiled object the parity walls are computed from.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);                                   % pval.m
addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates'));   addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    phase_probe;
catch ME
    fprintf('PHASE PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
