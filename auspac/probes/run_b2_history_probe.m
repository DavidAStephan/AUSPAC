% run_b2_history_probe — runner for probes/b2_history_probe.m (ladder row B2). Recompiles consumption_joint as
% run_w32g_uip_probe.m does, then calls the probe BY NAME with CWD = auspac/model. Meant to run INSIDE
% `clause3_dryrun.sh --probe`, which supplies C3DRY_OUT and restores the tree. Judge by the report's last line.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0, 'DefaultFigureVisible', 'off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;   % §1.-305's lesson
    b2_history_probe;
catch ME
    fprintf('B2 HISTORY PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
