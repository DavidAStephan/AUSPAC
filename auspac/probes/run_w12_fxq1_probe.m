% run_w12_fxq1_probe — runner for probes/w12_fxq1_probe.m (completion workflow row W1.2).
% Recompiles consumption_joint exactly as run_shock_battery.m does, then calls the probe BY NAME with
% CWD = auspac/model. A MEASUREMENT: writes only probes/w12_fxq1_probe_report_<W12_TAG>.txt.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_w12_fxq1_probe.m')"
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
    w12_fxq1_probe;
catch ME
    fprintf('W1.2 FX-Q1 PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
