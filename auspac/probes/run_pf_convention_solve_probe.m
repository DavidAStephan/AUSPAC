% run_pf_convention_solve_probe — PASS 16's kill, measured (rule DECISION_RULE_P16.md).
% Judge by the report token, never the exit code (§1.-66: MATLAB segfaults at teardown).
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_convention_solve_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    pf_convention_solve_probe;
catch ME
    fprintf('PF CONVENTION-SOLVE PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
