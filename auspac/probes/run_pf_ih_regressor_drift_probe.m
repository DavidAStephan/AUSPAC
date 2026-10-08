% run_pf_ih_regressor_drift_probe — runner for pf_ih_regressor_drift_probe (ladder row 4b-M8,
% S3), the PF battery's own path/CWD idiom (run_pf_battery.m / run_price_host_rate_probe.m).
% Judge by the report token, never the exit code (§1.-66: MATLAB segfaults at teardown after
% PF runs).
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_ih_regressor_drift_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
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
