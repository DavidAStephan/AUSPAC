% run_rb3a_probe — the R-B3(a) financial/FX MCE-extension probe (rule pre-registered in
% research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/DECISION_RULE.md). Judge by the report token.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_rb3a_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    rb3a_termcond_probe;
catch ME
    fprintf('RB3A TERMCOND: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
