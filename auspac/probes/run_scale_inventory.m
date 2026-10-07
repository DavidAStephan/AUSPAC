% run_scale_inventory — driver for probes/scale_inventory.m (S1 of the scale-hygiene
% pass). Recompiles consumption_joint to get M_, then runs the probe with CWD = model.
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('auspac/probes/run_scale_inventory.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);                                   % pval.m
addpath(fullfile(root, 'probes'));
addpath(fullfile(root, 'parity'));               % auspac_baseline
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    scale_inventory;
catch ME
    fprintf('SCALE INVENTORY: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
