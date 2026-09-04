% run_pf_hosts_loo_probe — runner for pf_hosts_loo_probe (ladder row 4b-M9, S4), the PF
% battery's own path/CWD idiom (run_pf_battery.m / run_price_host_rate_probe.m). Judge by the
% report token, never the exit code (§1.-66: MATLAB segfaults at teardown after PF runs).
%
% To run a subset (S4 pays ~14 PF chains; §5 of the spec permits splitting by opts.only),
% set `pf_hosts_loo_opts.only` in the base workspace before invoking this runner, e.g.
%   pf_hosts_loo_opts = struct('only', {{'NONE-11','PAIR','res_AU_N'}});
%   run('dd_twin/probes/run_pf_hosts_loo_probe.m')
% `ALL` is always included regardless of `only`.
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_pf_hosts_loo_probe.m')"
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
    pf_hosts_loo_probe;
catch ME
    fprintf('PF HOSTS LOO PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
