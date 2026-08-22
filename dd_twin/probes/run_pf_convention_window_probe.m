% run_pf_convention_window_probe — PASS 16's kill, measured (rule DECISION_RULE_P17.md).
% Judge by the report token, never the exit code (§1.-66: MATLAB segfaults at teardown).
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_pf_convention_window_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    pf_convention_window_probe;
catch ME
    fprintf('PF CONVENTION-WINDOW PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
