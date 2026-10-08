% run_pf_pereq2_probe — PASS 16's kill, measured (rule DECISION_RULE_P20.md).
% Judge by the report token, never the exit code (§1.-66: MATLAB segfaults at teardown).
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_pereq2_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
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
