% run_p38_auspac_ugap_probe -- runner for p38_auspac_ugap_probe (ladder row 3.8, MEASUREMENT-first,
% tag 3.8A, ARM T). SESSION SHAPE IDENTICAL TO run_m5_auspac_cpi_perm_probe.m's ARM 'S' path: the
% REAL repo's OWN auspac/model/consumption_joint.mod compiled in place, NO EDIT, NO scratch, NO
% ARM dispatch (T-L6's sensitivity arms run WITHIN this same compiled session).
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('auspac/probes/run_p38_auspac_ugap_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0, 'DefaultFigureVisible', 'off');
root = fileparts(fileparts(mfilename('fullpath')));   % auspac/ (self-resolved, real repo only)
entryDir = pwd;
addpath(root);                                   % pval.m, pnames.m
addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    p38_auspac_ugap_probe;   % SCRIPT, CWD = auspac/model
catch ME
    fprintf('P38 AUSPAC UGAP PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
