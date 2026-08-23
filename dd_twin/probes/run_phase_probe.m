% run_phase_probe — driver for phase_probe (PASS 31, driver STAGE 1).
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_phase_probe.m')"
% Recompiles consumption_joint (fast) to get M_, exactly as run_parity.m does, so the probe
% reads the SAME compiled object the parity walls are computed from.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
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
