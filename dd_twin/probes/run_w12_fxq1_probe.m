% run_w12_fxq1_probe — runner for probes/w12_fxq1_probe.m (completion workflow row W1.2).
% Recompiles consumption_joint exactly as run_shock_battery.m does, then calls the probe BY NAME with
% CWD = dd_twin/model. A MEASUREMENT: writes only probes/w12_fxq1_probe_report_<W12_TAG>.txt.
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_w12_fxq1_probe.m')"
% Judge by the report's final line, never the exit code.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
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
