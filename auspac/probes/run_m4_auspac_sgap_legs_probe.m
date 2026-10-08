% run_m4_auspac_sgap_legs_probe -- runner for m4_auspac_sgap_legs_probe (ladder row M4, PARKED-PHASE
% MEASUREMENT, PART (b)). SESSION SHAPE IDENTICAL TO run_cq16_sgap_legs_probe.m -- path order and
% all. MUST be run inside a SCRATCH clone rebuilt to the L35B model (see
% research/model_build/dd_twin_port/ecb_ladder_2026-09-02/m4_scratch_build.sh); this runner compiles
% $SCR/auspac/model/consumption_joint.mod (dynare() resets options_ on every compile, hence the
% probe's own re-assert of the canonical solver triple).
%
%   $AUSPAC_MATLAB -batch "run('$SCR/auspac/probes/run_m4_auspac_sgap_legs_probe.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0, 'DefaultFigureVisible', 'off');
root = fileparts(fileparts(mfilename('fullpath')));   % $SCR/auspac (self-resolved)
entryDir = pwd;
addpath(root);                                   % pval.m
addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    m4_auspac_sgap_legs_probe;   % SCRIPT, CWD = $SCR/auspac/model (shock_battery.m's own contract)
catch ME
    fprintf('M4 AUSPAC SGAP LEGS PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
