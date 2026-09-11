% run_w32g_uip_probe — runner for probes/w32g_uip_probe.m (ladder row M11). Recompiles consumption_joint
% exactly as run_w12_fxq1_probe.m does, then calls the probe BY NAME with CWD = dd_twin/model.
% Meant to run INSIDE `clause3_dryrun.sh --probe`, which supplies C3DRY_OUT and restores the tree.
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_w32g_uip_probe.m')"
% Judge by the report's final line, never the exit code.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0, 'DefaultFigureVisible', 'off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    w32g_uip_probe;
catch ME
    fprintf('M11 PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
