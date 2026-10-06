% run_h4_terminal_rule_probe — runner for wagepv_probe (ladder row 4b-M6,
% research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_4B_M6_PV_U_MCE.md). Judge by the report token,
% never the exit code -- MATLAB may segfault at teardown after PF runs (§1.-66). SESSION SHAPE
% per rb3a's own runner (run_rb3a_probe.m) / row 4c-H1's (run_hybrid_exhibit_probe.m): set
% paths, cd to dd_twin/model/, call the probe BY NAME.
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_h4_terminal_rule_probe.m')"
%
% To exercise the flag-ON path from the OUTSIDE instead (e.g. inside the L39A battery via
% run_step.sh, which does not need editing -- DD_TWIN_WAGEPV is inherited from the shell that
% launches MATLAB):
%   DD_TWIN_WAGEPV=1 zsh dd_twin/run_step.sh L39A
% wagepv_probe itself sets/clears the variable internally and needs no such prefix.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));   % dd_twin/
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    h4_terminal_rule_probe;
catch ME
    fprintf('H4 TERMINAL RULE PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
