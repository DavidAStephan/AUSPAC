% run_mce_native_xcheck_probe — runner for mce_native_xcheck_probe (ladder row 4b-M7, tag M7A),
% the PF battery's own path/CWD idiom (run_pf_gn_wedge_probe.m). Judge by the report token, never
% the exit code (§1.-66: MATLAB segfaults at teardown after PF runs).
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_mce_native_xcheck_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
addpath(root);                                        % pval.m
addpath(fullfile(root, 'probes'));
addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'gates'));
addpath(fullfile(root, 'model'));
addpath(fullfile(root, 'blocks'));
try
    % E1/E2 compile from auspac/blocks/ (the scratch dwelling copy's own @#include lines are
    % relative to that directory); E4/E5 need CWD = auspac/model/ (pf_exhibit_setup's own
    % contract). The probe itself cd()s between the two as each leg needs it and returns to
    % auspac/model/ before it exits.
    cd(fullfile(root, 'model'));
    mce_native_xcheck_probe;
catch ME
    fprintf('MCE NATIVE XCHECK PROBE (M7A): ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
