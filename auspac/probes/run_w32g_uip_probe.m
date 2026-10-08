% run_w32g_uip_probe — runner for probes/w32g_uip_probe.m (ladder row M11). Recompiles consumption_joint
% exactly as run_w12_fxq1_probe.m does, then calls the probe BY NAME with CWD = auspac/model.
% Meant to run INSIDE `clause3_dryrun.sh --probe`, which supplies C3DRY_OUT and restores the tree.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_w32g_uip_probe.m')"
% Judge by the report's final line, never the exit code.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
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
