% run_epsc_path_regime_probe — runner for epsc_path_regime_probe (ROW 13, ledger 5.6e,
% research/model_build/dd_twin_port/lean/ROW_5.6e.md). Judge by the report token, never the exit code — MATLAB
% may segfault at teardown after a PF/HY run (§1.-66). SESSION SHAPE per rb3a's own
% runner (run_rb3a_probe.m) / row 4c-H1's (run_hybrid_exhibit_probe.m): set paths, cd to
% auspac/model/, call the probe BY NAME.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_epsc_path_regime_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    epsc_path_regime_probe;
catch ME
    fprintf('EPS_C PATH-REGIME PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
