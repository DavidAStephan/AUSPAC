% run_pf_ih_regressor_drift_probe — runner for pf_ih_regressor_drift_probe (ladder row 4b-M8,
% S3), the PF battery's own path/CWD idiom (run_pf_battery.m / run_price_host_rate_probe.m).
% Judge by the report token, never the exit code (§1.-66: MATLAB segfaults at teardown after
% PF runs).
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_pf_ih_regressor_drift_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);                                   % pval.m
addpath(fullfile(root, 'probes'));
addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'gates'));
addpath(fullfile(root, 'model'));
try
    cd(fullfile(root, 'model'));
    pf_ih_regressor_drift_probe;
catch ME
    fprintf('PF IH REGRESSOR DRIFT PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
