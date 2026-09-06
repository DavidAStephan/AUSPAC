% run_mce_native_xcheck_probe — runner for mce_native_xcheck_probe (ladder row 4b-M7, tag M7A),
% the PF battery's own path/CWD idiom (run_pf_gn_wedge_probe.m). Judge by the report token, never
% the exit code (§1.-66: MATLAB segfaults at teardown after PF runs).
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_mce_native_xcheck_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));   % dd_twin/
addpath(root);                                        % pval.m
addpath(fullfile(root, 'probes'));
addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'gates'));
addpath(fullfile(root, 'model'));
addpath(fullfile(root, 'blocks'));
try
    % E1/E2 compile from dd_twin/blocks/ (the scratch dwelling copy's own @#include lines are
    % relative to that directory); E4/E5 need CWD = dd_twin/model/ (pf_exhibit_setup's own
    % contract). The probe itself cd()s between the two as each leg needs it and returns to
    % dd_twin/model/ before it exits.
    cd(fullfile(root, 'model'));
    mce_native_xcheck_probe;
catch ME
    fprintf('MCE NATIVE XCHECK PROBE (M7A): ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
