% run_m6_auspac_target_split_probe -- runner for m6_auspac_target_split_probe (ladder row M6, a
% MEASUREMENT, no model change). SESSION SHAPE IDENTICAL TO run_m5_auspac_cpi_perm_probe.m's ARM
% S branch. ONE ARM ONLY: the REAL repo's shipped auspac/model/consumption_joint.mod, compiled
% in place, NO EDIT and NO SCRATCH (STAGE_SPEC_M6_TARGET_SPLIT.md Sec1.1's L35B decision).
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('auspac/probes/run_m6_auspac_target_split_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0, 'DefaultFigureVisible', 'off');
root = fileparts(fileparts(mfilename('fullpath')));   % REAL_REPO/auspac (self-resolved)
entryDir = pwd;
addpath(root);                                   % pval.m, pnames.m
addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    m6_auspac_target_split_probe;   % SCRIPT, CWD = REAL_REPO/auspac/model
catch ME
    fprintf('M6 AUSPAC TARGET SPLIT PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
