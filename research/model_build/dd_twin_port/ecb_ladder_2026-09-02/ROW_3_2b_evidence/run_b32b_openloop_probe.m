% run_b32b_openloop_probe -- runner for b32b_openloop_probe.m (ROW 3.2b pre-registration measurement).
%   matlab -sd research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_3_2b_evidence -batch "run_b32b_openloop_probe"
% Compiles the TRACKED joint model (the landed B1b state) and runs the probe with CWD = dd_twin/model.
% Writes only its CSV under ROW_3_2b_evidence; the Dynare build dir it rebuilds is gitignored.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0, 'DefaultFigureVisible', 'off');
here = pwd; repo = fileparts(fileparts(fileparts(fileparts(fileparts(here))))); root = fullfile(repo, 'dd_twin');
addpath(here); addpath(root); addpath(fullfile(root, 'parity'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    b32b_openloop_probe;
catch ME
    fprintf('B2 OPEN-LOOP PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(here);
