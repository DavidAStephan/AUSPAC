% run_pf_pereq2_probe — PASS 16's kill, measured (rule DECISION_RULE_P20.md).
% Judge by the report token, never the exit code (§1.-66: MATLAB segfaults at teardown).
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_pf_pereq2_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    pf_pereq2_probe;
catch ME
    fprintf('PF PER-EQ PROBE 2: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
