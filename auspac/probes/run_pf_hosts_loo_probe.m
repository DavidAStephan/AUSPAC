% run_pf_hosts_loo_probe — runner for pf_hosts_loo_probe (ladder row 4b-M9, S4), the PF
% battery's own path/CWD idiom (run_pf_battery.m / run_price_host_rate_probe.m). Judge by the
% report token, never the exit code (§1.-66: MATLAB segfaults at teardown after PF runs).
%
% To run a subset (S4 pays ~14 PF chains; §5 of the spec permits splitting by opts.only),
% set `pf_hosts_loo_opts.only` in the base workspace before invoking this runner, e.g.
%   pf_hosts_loo_opts = struct('only', {{'NONE-11','PAIR','res_AU_N'}});
%   run('auspac/probes/run_pf_hosts_loo_probe.m')
% `ALL` is always included regardless of `only`.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_hosts_loo_probe.m')"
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
    pf_hosts_loo_probe;
catch ME
    fprintf('PF HOSTS LOO PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
