% run_epsc_ramp_seed_probe — runner for epsc_ramp_seed_probe (ROW 17, ledger 5.6i,
% research/model_build/dd_twin_port/lean/ROW_5.6i.md, tag L49A). Judge by the report token, never the exit code --
% MATLAB may segfault at teardown after a PF/HY run (§1.-66). SESSION SHAPE per
% run_epsc_path_regime_probe.m's own precedent: set paths, cd to dd_twin/model/, call the
% probe BY NAME.
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_epsc_ramp_seed_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));   % dd_twin/
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    epsc_ramp_seed_probe;
catch ME
    fprintf('EPS_C RAMP-SEED PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
