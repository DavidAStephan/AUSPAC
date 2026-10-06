% run_rb3a_probe — the R-B3(a) financial/FX MCE-extension probe (rule pre-registered in
% research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/DECISION_RULE.md). Judge by the report token.
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_rb3a_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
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
