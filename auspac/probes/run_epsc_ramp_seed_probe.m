% run_epsc_ramp_seed_probe — runner for epsc_ramp_seed_probe (ROW 17, ledger 5.6i,
% research/model_build/dd_twin_port/lean/ROW_5.6i.md, tag L49A). Judge by the report token, never the exit code --
% MATLAB may segfault at teardown after a PF/HY run (§1.-66). SESSION SHAPE per
% run_epsc_path_regime_probe.m's own precedent: set paths, cd to auspac/model/, call the
% probe BY NAME.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_epsc_ramp_seed_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    epsc_ramp_seed_probe;
catch ME
    fprintf('EPS_C RAMP-SEED PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
