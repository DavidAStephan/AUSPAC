% run_h4_terminal_rule_probe — runner for wagepv_probe (ladder row 4b-M6,
% research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_4B_M6_PV_U_MCE.md). Judge by the report token,
% never the exit code -- MATLAB may segfault at teardown after PF runs (§1.-66). SESSION SHAPE
% per rb3a's own runner (run_rb3a_probe.m) / row 4c-H1's (run_hybrid_exhibit_probe.m): set
% paths, cd to auspac/model/, call the probe BY NAME.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_h4_terminal_rule_probe.m')"
%
% To exercise the flag-ON path from the OUTSIDE instead (e.g. inside the L39A battery via
% run_step.sh, which does not need editing -- AUSPAC_WAGEPV is inherited from the shell that
% launches MATLAB):
%   AUSPAC_WAGEPV=1 zsh auspac/run_step.sh L39A
% wagepv_probe itself sets/clears the variable internally and needs no such prefix.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    h4_terminal_rule_probe;
catch ME
    fprintf('H4 TERMINAL RULE PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
