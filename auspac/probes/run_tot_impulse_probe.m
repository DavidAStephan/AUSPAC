% run_tot_impulse_probe — runner for tot_impulse_probe (register §1.-268).
% Invoke:
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_tot_impulse_probe.m')"
% ⚠ Judge by probes/tot_impulse_probe_report.txt's final token, never the exit code (§1.-66).
% ⚠ READ-ONLY: it compiles the joint model and simulates it twice from one baseline. It writes
% no dbase and runs no block, so it carries NO trap-63 exposure.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);
addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'aux'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    run(fullfile(root, 'probes', 'tot_impulse_probe.m'));
catch ME
    fprintf('ToT IMPULSE PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
