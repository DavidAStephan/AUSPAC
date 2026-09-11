% run_w32b_uip_probe — runner for probes/w32b_uip_probe.m (ladder row 3.2b), run_w32g_uip_probe.m's shape.
% Meant to run INSIDE `clause3_dryrun.sh --probe`, which supplies C3DRY_OUT and restores the tree.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0, 'DefaultFigureVisible', 'off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    w32b_uip_probe;
catch ME
    fprintf('W32B PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
