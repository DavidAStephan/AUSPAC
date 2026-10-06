% run_epsc_path_regime_probe — runner for epsc_path_regime_probe (ROW 13, ledger 5.6e,
% research/model_build/dd_twin_port/lean/ROW_5.6e.md). Judge by the report token, never the exit code — MATLAB
% may segfault at teardown after a PF/HY run (§1.-66). SESSION SHAPE per rb3a's own
% runner (run_rb3a_probe.m) / row 4c-H1's (run_hybrid_exhibit_probe.m): set paths, cd to
% dd_twin/model/, call the probe BY NAME.
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_epsc_path_regime_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));   % dd_twin/
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    epsc_path_regime_probe;
catch ME
    fprintf('EPS_C PATH-REGIME PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
