% run_phase_attribution — STAGE 1b: the measured attribution for the legs shock_battery left
% UNATTRIBUTED. Rule research/paper_rdp/dd_twin_rdp_2026-08-23/DECISION_RULE_P41.md.
%
% ⛔ Runs no battery item and writes no sealed report. Judge by
% parity/phase_attribution_report.txt's final token, never the exit code (§1.-66).
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/parity/run_phase_attribution.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);                                   % pval.m / pe_eval_names.m
addpath(fullfile(root, 'parity'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    phase_attribution;
catch ME
    fprintf('PHASE ATTRIBUTION: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
