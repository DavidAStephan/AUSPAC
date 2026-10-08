% run_price_host_rate_probe — runner for pf_price_host_rate_probe (ladder row 4b-M5 part (a)),
% the PF battery's own path/CWD idiom (run_pf_battery.m). Judge by the report token, never the
% exit code (§1.-66: MATLAB segfaults at teardown after PF runs).
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_price_host_rate_probe.m')"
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
    pf_price_host_rate_probe;
catch ME
    fprintf('PRICE-HOST RATE PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
