% run_w11_armc_probe — runner for probes/w11_armc_probe.m (completion workflow rows W1.1 + W1.3).
% Recompiles consumption_joint exactly as run_shock_battery.m does, then calls the probe BY NAME with
% CWD = dd_twin/model. A MEASUREMENT: writes only probes/w11_armc_probe_report_<W11_TAG>.txt.
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_w11_armc_probe.m')"
% Judge by the report's final line, never the exit code.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0, 'DefaultFigureVisible', 'off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    w11_armc_probe;
catch ME
    fprintf('W1.1 ARM C PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
