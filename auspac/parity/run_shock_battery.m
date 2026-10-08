% run_shock_battery — STAGE 1 of the RDP driver: the six remaining certified shocks plus the
% eps_ibar_us null-port verdict. Recompiles consumption_joint (fast) to get M_, exactly as
% run_parity.m does, then calls the exercise BY NAME with CWD = auspac/model.
%
% ⛔ THIS RUNS NO BATTERY ITEM AND WRITES NO SEALED REPORT. The parity record is SEALED
% (auspac/parity/frozen_parity_record/MANIFEST.txt) and Check W FAILS on any drift between a
% live battery report and its frozen copy. shock_battery.m writes shock_battery_report.txt,
% which is not in the record.
%
%   $AUSPAC_MATLAB -batch "run('auspac/parity/run_shock_battery.m')"
%
% Judge by parity/shock_battery_report.txt's final token, never the exit code (§1.-66), and
% only after the run has settled — a mid-write read shows a truncated, tokenless file.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);                                   % pval.m / pval_block.m / pe_eval_names.m
addpath(fullfile(root, 'parity'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    shock_battery;
catch ME
    fprintf('SHOCK BATTERY: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
