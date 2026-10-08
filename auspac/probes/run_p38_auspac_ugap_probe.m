% run_p38_auspac_ugap_probe -- runner for p38_auspac_ugap_probe (ladder row 3.8, MEASUREMENT-first,
% tag 3.8A, ARM T). SESSION SHAPE IDENTICAL TO run_m5_auspac_cpi_perm_probe.m's ARM 'S' path: the
% REAL repo's OWN auspac/model/consumption_joint.mod compiled in place, NO EDIT, NO scratch, NO
% ARM dispatch (T-L6's sensitivity arms run WITHIN this same compiled session).
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_p38_auspac_ugap_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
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
