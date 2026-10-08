% run_phase_attribution — STAGE 1b: the measured attribution for the legs shock_battery left
% UNATTRIBUTED. Rule research/paper_rdp/dd_twin_rdp_2026-08-23/DECISION_RULE_P41.md.
%
% ⛔ Runs no battery item and writes no sealed report. Judge by
% parity/phase_attribution_report.txt's final token, never the exit code (§1.-66).
%
%   $AUSPAC_MATLAB -batch "run('auspac/parity/run_phase_attribution.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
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
